// Sample notes for the development preview, so the board can be looked at
// with something on it. Development only: the shell never loads this file.

// The notes a scene starts with, as the store's addNote takes them.
function notesFor(scene) {
  if (scene === "empty") return []
  // The longest note there can be, in one unbroken word: the slowest to lay out.
  // The longest a note can be, as one word and as thousands of list items.
  if (scene === "huge") return [{ body: "a".repeat(20000), color: "yellow" }, { body: "- [ ] a\n".repeat(2500), color: "blue" }]
  // The picture of the plugin in its README and listing (preview.png).
  if (scene === "showcase") {
    return [
      { body: "# Today\n\n- [x] Review the **release notes**\n- [ ] Reply to *Sam*\n- [ ] Book the train\n\nDocs are at [omarchy.org](https://omarchy.org).", color: "yellow", pinned: true },
      { body: "## Deploy\n\n```bash\ngit pull --rebase\nmake test\nmake release\n```\n\nRoll back with `make undo`.", color: "charcoal", pinned: true },
      { body: "## From a terminal\n\n`omarchy-pribadi-notes list`", color: "pink" },
      { body: "## Ports\n\n| Service | Port |\n| --- | --- |\n| web | 3000 |\n| api | 8080 |", color: "blue" },
      { body: "Ideas\n\n1. Plant herbs on the balcony\n2. Learn to make ramen\n3. Call the *old* team\n\n> Done is better than perfect.", color: "green" },
      { body: "## Groceries\n\n- [x] Coffee\n- [x] Rice\n- [ ] Limes\n- [ ] Eggs\n- [ ] Olive oil", color: "orange" },
      { body: "**Wi-Fi for guests** is on the card by the door.\n\nWater the plants on *Friday*.", color: "purple" },
      { body: "## Reading list\n\n- The Pragmatic Programmer\n- A Philosophy of Software Design\n- Dune, again", color: "gray" }
    ]
  }
  if (scene === "write") {
    return [
      { body: "Ship the build\n\n- [x] Write the plugin\n- [ ] Post it\n- Review *the notes*", color: "yellow", pinned: true },
      { body: "# Today\n\nA heading, then a paragraph long enough to wrap over two or three lines when the note is narrow, the way most notes are.\n\n> Quote something worth keeping.", color: "blue", pinned: false },
      { body: "```bash\nomarchy-pribadi-notes list\nomarchy-pribadi-notes add \"Milk\"\n```\n\nThen `omarchy-pribadi-notes show <id>`.", color: "charcoal", pinned: false }
    ]
  }
  return [
    { body: "# Release day\n\nShip **the build**, review *the notes*, and ~~skip lunch~~.\n\n- [x] Write the plugin\n- [ ] Post it to the marketplace\n- Tell [Omarchy](https://omarchy.org) about it", color: "yellow", pinned: true },
    { body: "## Commands\n\n```bash\nomarchy-pribadi-notes list\nomarchy-pribadi-notes add \"Milk\"\nomarchy-pribadi-notes show <id>\n```\n\nEverything the panel does, from any terminal.", color: "charcoal", pinned: true },
    { body: "A plain note: a phone number, a door code, the name of a song. Nothing to render, and that is fine.", color: "pink", pinned: false, size: "wide" },
    { body: "## Palette\n\n| Slot | Paper | Ink |\n| --- | --- | --- |\n| yellow | #fff176 | #262626 |\n| blue | #a5d8ff | #262626 |\n| charcoal | #3b3b3b | #f2f2f2 |\n\nText colors are chosen by contrast.", color: "blue", pinned: false },
    { body: "Ideas\n\n1. A timer on a note\n2. Drag a note to another spot\n3. `Ctrl+K` to jump\n   - maybe\n4. Sync? No.", color: "green", pinned: false },
    { body: "- [ ] Dentist\n- [x] Renew the passport\n- [ ] Fix the bike\n- [ ] Call mum\n- [ ] Read *Dune* again\n- [ ] Water the plants\n- [ ] Book the train\n- [x] Backup the laptop", color: "orange", pinned: false },
    { body: "A link that is not one: [x](javascript:alert(1)), an image that never loads: ![img](file:///etc/passwd), and raw <b>tags</b> that stay as typed.", color: "purple", pinned: false },
    { body: "Bought\n\n- coffee\n- bread\n- *two* limes\n\nNeed\n\n- courage\n\nSomeday\n\n- a longer note, to see what the board does with one", color: "gray", pinned: false }
  ]
}

export function seed(store, scene) {
  var added = []
  var notes = notesFor(scene)
  for (var i = notes.length - 1; i >= 0; i--) {
    added.unshift(store.addNote({
      body: notes[i].body,
      color: notes[i].color,
      pin: notes[i].pinned === true,
      size: notes[i].size || "narrow",
      focus: false
    }))
  }
  return added
}
