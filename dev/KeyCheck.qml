import QtQuick
import QtTest

// Presses keys and turns the wheel as a user does, through Qt's own events, and
// checks what the board made of them. One step per tick of the preview, so
// that what the board defers has happened by the time it is looked at.
TestCase {
  id: check
  // Driven by the preview, not by a test runner.
  when: false
  visible: false

  required property var board
  required property var storage
  // The preview's own: the settings, and how often the board asked to close.
  required property var preview

  property int at: 0
  property string failed: ""
  property var seen: ({})
  property bool busy: false
  readonly property bool done: !busy && (failed !== "" || at >= steps.length * 2)

  function prefix() { keyClick(Qt.Key_Space, Qt.ControlModifier) }
  function type(text) { for (var i = 0; i < text.length; i++) keyClick(text.charAt(i)) }
  function note() { return storage.get(seen.id) }
  function card() { return board.cardFor(seen.id) }
  function typing() { return board.editingId === seen.id && card().editor.activeFocus }

  // The first item under `item` that passes.
  function find(item, passes) {
    if (!item) return null
    if (passes(item)) return item
    for (var i = 0; i < item.children.length; i++) {
      var found = find(item.children[i], passes)
      if (found) return found
    }
    return null
  }

  function sheetSlider() {
    return find(board, function(item) { return item.label !== undefined && item.slider !== undefined && item.maximum === 24 })
  }

  function page(item) {
    while (item && !(item instanceof Flickable)) item = item.parent
    return item
  }

  // The ids in the board's order, and the first note that is not pinned.
  function order() {
    var ids = []
    for (var i = 0; i < storage.notes.count; i++) ids.push(storage.notes.get(i).noteId)
    return ids.join(" ")
  }
  function firstLoose() {
    for (var i = 0; i < storage.notes.count; i++) if (!storage.notes.get(i).pinned) return i
    return -1
  }
  // Notes slide to their places, so what follows waits for them to arrive.
  function move(key) {
    keyClick(key, Qt.AltModifier | Qt.ShiftModifier)
    wait(250)
  }

  // Hovers the note, takes its handle and carries it `columns` to the right.
  // The button is still held after.
  function drag(columns) {
    var held = card()
    mouseMove(held, held.width / 2, held.height / 2)
    var grip = find(held, function(item) { return item.objectName === "grip" })
    var from = grip.mapToItem(board, grip.width / 2, grip.height / 2)
    seen.to = Qt.point(from.x + columns * (board.columnWidth + board.gap), from.y)
    mouseMove(grip, grip.width / 2, grip.height / 2)
    mousePress(grip, grip.width / 2, grip.height / 2)
    mouseMove(board, from.x + 20, from.y, -1, Qt.LeftButton)
    mouseMove(board, seen.to.x, seen.to.y, -1, Qt.LeftButton)
  }
  function drop() { mouseRelease(board, seen.to.x, seen.to.y) }

  // [name, what is done, what must then be true]
  readonly property var steps: [
    ["arrow selects a note", function() { keyClick(Qt.Key_Down) },
      function() { return board.cursorIndex >= 0 }],
    ["prefix waits, and its space opens nothing", function() { prefix() },
      function() { return board.prefixPending && board.editingId === "" }],
    ["escape cancels the prefix only", function() { keyClick(Qt.Key_Escape) },
      function() { return !board.prefixPending && preview.closes === 0 }],
    ["prefix twice cancels", function() { prefix(); prefix() },
      function() { return !board.prefixPending }],
    ["prefix c makes a note", function() { seen.count = storage.notes.count; prefix(); keyClick(Qt.Key_C) },
      function() { seen.id = board.editingId; return storage.notes.count === seen.count + 1 && seen.id !== "" }],
    ["typing goes into it", function() { type("hello") },
      function() { return note().body === "hello" }],
    ["prefix while writing keeps the note open", function() { prefix() },
      function() { return board.prefixPending && board.editingId === seen.id }],
    ["prefix 3 colors it and writing goes on", function() { keyClick(Qt.Key_3) },
      function() { return note().color === "blue" && typing() }],
    ["the cursor is back in the note", function() { type("x") },
      function() { return note().body === "hellox" }],
    ["prefix p pins while writing", function() { prefix(); keyClick(Qt.Key_P) },
      function() { return note().pinned && typing() }],
    ["typing after the pin", function() { type("y") },
      function() { return note().body === "helloxy" }],
    ["prefix z widens", function() { prefix(); keyClick(Qt.Key_Z) },
      function() { return note().size === "wide" && typing() }],
    ["an unknown key does nothing and is not typed", function() { prefix(); keyClick(Qt.Key_W) },
      function() { return !board.prefixPending && note().body === "helloxy" && typing() }],
    ["prefix ? opens the cheatsheet", function() { prefix(); keyClick(Qt.Key_Question, Qt.ShiftModifier) },
      function() { return board.helpOpen && board.editingId === "" }],
    ["the board does not move under it", function() { seen.cursor = board.cursorIndex; keyClick(Qt.Key_Down); keyClick(Qt.Key_Return) },
      function() { return board.cursorIndex === seen.cursor && board.editingId === "" }],
    ["escape closes it", function() { keyClick(Qt.Key_Escape) },
      function() { return !board.helpOpen && preview.closes === 0 }],
    ["? alone opens it too", function() { keyClick(Qt.Key_Question, Qt.ShiftModifier) },
      function() { return board.helpOpen }],
    ["? alone closes it", function() { keyClick(Qt.Key_Question, Qt.ShiftModifier) },
      function() { return !board.helpOpen }],
    ["prefix e opens the note", function() { prefix(); keyClick(Qt.Key_E) },
      function() { return typing() }],
    ["prefix x only asks", function() { prefix(); keyClick(Qt.Key_X) },
      function() { return card() !== null && card().armed && board.editingId === "" }],
    ["a second x deletes", function() { keyClick(Qt.Key_X) },
      function() { return note() === null && storage.notes.count === seen.count }],
    ["prefix / searches", function() { prefix(); keyClick(Qt.Key_Slash) },
      function() { return board.keysClaimed }],
    ["typing goes into the search", function() { type("zzz") },
      function() { return board.query === "zzz" }],
    ["a note key with no note in view says so", function() { prefix(); keyClick(Qt.Key_P) },
      function() { return board.query === "zzz" && board.found === 0 }],
    ["prefix s opens the settings", function() { board.query = ""; prefix(); keyClick(Qt.Key_S) },
      function() { return board.view === "style" }],
    ["the wheel over a slider scrolls and changes nothing", function() {
        var row = sheetSlider()
        seen.value = preview.cfg.cornerRadius
        seen.scrolled = page(row).contentY
        mouseWheel(row.slider, row.slider.width / 2, row.slider.height / 2, 0, -120)
      },
      function() {
        var row = sheetSlider()
        return preview.cfg.cornerRadius === seen.value && row.slider.liveValue === seen.value
          && page(row).contentY > seen.scrolled
      }],
    ["a click still sets the slider", function() {
        var row = sheetSlider()
        mouseClick(row.slider, 2, row.slider.height / 2)
      },
      function() { return preview.cfg.cornerRadius < seen.value }],
    ["prefix s goes back", function() { prefix(); keyClick(Qt.Key_S) },
      function() { return board.view === "notes" }],
    ["Alt+Shift+Left moves the note left", function() {
        var at = firstLoose()
        seen.id = storage.notes.get(at).noteId
        seen.order = order()
        board.cursorIndex = at
        board.relayout()
        wait(250)
        seen.x = card().x
        move(Qt.Key_Left)
      },
      function() { return order() !== seen.order && card().x < seen.x && board.cursorIndex === storage.indexOf(seen.id) }],
    ["Alt+Shift+L moves it back to its column", function() { move(Qt.Key_L) },
      function() { return card().x === seen.x }],
    ["it moves while being written, and writing goes on", function() {
        seen.order = order()
        seen.body = note().body
        card().begin(-1)
        Qt.callLater(function() { move(Qt.Key_Left) })
      },
      function() { return order() !== seen.order && typing() && note().body === seen.body }],
    ["unpinned notes stay under the pinned ones", function() {
        board.focusKeys()
        board.cursorIndex = storage.indexOf(seen.id)
        for (var i = 0; i < 6; i++) { move(Qt.Key_Left); move(Qt.Key_Up) }
      },
      function() { return !note().pinned && storage.indexOf(seen.id) >= firstLoose() }],
    ["a search keeps the notes where they are", function() {
        seen.order = order()
        board.query = "e"
        board.cursorIndex = board.shownNotes()[0]
        move(Qt.Key_Right)
        board.query = ""
      },
      function() { return order() === seen.order }],
    ["dragging the handle shows where the note would land", function() {
        // The one furthest right, so that there is room to carry it left.
        seen.id = storage.notes.get(firstLoose()).noteId
        for (var i = firstLoose(); i < storage.notes.count; i++) {
          var id = storage.notes.get(i).noteId
          if (board.cardFor(id).x > card().x) seen.id = id
        }
        seen.order = order()
        seen.updated = note().updated
        board.relayout()
        wait(250)
        drag(-2)
      },
      function() { return board.dragId === seen.id && board.dragTo !== board.dragFrom && order() === seen.order }],
    ["escape puts it back", function() { keyClick(Qt.Key_Escape); drop() },
      function() { return board.dragId === "" && order() === seen.order && preview.closes === 0 }],
    ["dropping it moves it, without editing it", function() { drag(-2); drop() },
      function() { return board.dragId === "" && order() !== seen.order && note().updated === seen.updated && !note().pinned }],
    ["the new order is saved", function() { wait(500) },
      function() { return JSON.parse(storage.fileText).notes.map(function(n) { return n.id }).join(" ") === order() }],
    ["holding a note at the bottom edge scrolls the list", function() {
        board.relayout()
        wait(250)
        seen.scrolled = page(card()).contentY
        drag(0)
        seen.to = Qt.point(seen.to.x, board.height - 4)
        mouseMove(board, seen.to.x, seen.to.y, -1, Qt.LeftButton)
        wait(250)
      },
      function() { return page(card()).contentY > seen.scrolled }],
    ["and escape leaves the order as it was saved", function() { seen.order = order(); keyClick(Qt.Key_Escape); drop() },
      function() { return board.dragId === "" && order() === seen.order && preview.closes === 0 }],
    ["another prefix from the settings", function() {
        preview.change("prefix", "ctrl+b")
        keyClick(Qt.Key_B, Qt.ControlModifier)
      },
      function() { return board.prefixPending }],
    ["prefix q closes", function() { keyClick(Qt.Key_Q) },
      function() { return preview.closes === 1 }]
  ]

  // One tick acts, the next looks. Sending an event runs the event loop, which
  // brings the preview's next tick while this one is still at work.
  function advance() {
    if (busy || done) return
    busy = true
    var step = steps[Math.floor(at / 2)]
    try {
      if (at % 2 === 0) step[1]()
      else if (!step[2]()) failed = step[0]
    } catch (error) {
      failed = step[0] + " (" + error.message + ")"
    }
    at++
    busy = false
  }

  function verdict() {
    return failed === "" ? "keys ok" : "keys FAILED at: " + failed
  }
}
