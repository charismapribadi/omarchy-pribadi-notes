// Where the notes go on the board, and where one of them could be moved to.
// Pure functions only, so they run under node --test as well as in the shell.
//
// Each note goes under the shortest column there is room in, a wide one under
// the shortest pair. So a note has no place of its own to be dragged to: only
// its turn in the order changes, and the places it can show up in are the ones
// those turns give.

// The column a note of `span` columns fits best in: the one whose lowest note
// is highest.
function lowest(bottom, span) {
  var best = 0
  var bestRoom = Infinity
  for (var c = 0; c + span <= bottom.length; c++) {
    var room = Math.max(bottom[c], bottom[c + span - 1])
    if (room < bestRoom) {
      best = c
      bestRoom = room
    }
  }
  return best
}

// Puts the next note on the board. `bottom` holds where each column is free
// from, and is moved down by this note.
export function put(bottom, span, height, gap) {
  var column = lowest(bottom, span)
  var top = Math.max(bottom[column], bottom[column + span - 1])
  for (var s = 0; s < span; s++) bottom[column + s] = top + height + gap
  return { column: column, top: top }
}

// The turns the note at `from` may take: the run of notes around it that are
// pinned, or not, as it is. Moving a note never pins or unpins it.
export function range(pinned, from) {
  var first = from
  var last = from
  while (first > 0 && pinned[first - 1] === pinned[from]) first--
  while (last < pinned.length - 1 && pinned[last + 1] === pinned[from]) last++
  return { first: first, last: last }
}

// Where the note at `from` would be for each turn in `turns`. `items` are the
// notes in order, as { span, height }; `to` is the index it would then have.
export function slots(items, from, turns, columns, gap) {
  var moved = items[from]
  var others = items.slice(0, from).concat(items.slice(from + 1))
  var bottom = []
  for (var c = 0; c < columns; c++) bottom.push(0)
  var out = []
  for (var to = 0; to <= turns.last; to++) {
    if (to >= turns.first) {
      var at = put(bottom.slice(), moved.span, moved.height, gap)
      out.push({ to: to, column: at.column, span: moved.span, top: at.top })
    }
    if (to < others.length) put(bottom, others[to].span, others[to].height, gap)
  }
  return out
}

// The first of `list` by the numbers `rank` gives it, compared in turn.
function best(list, rank) {
  var found = null
  var score = null
  list.forEach(function(item) {
    var next = rank(item)
    for (var i = 0; found && i < next.length; i++) {
      if (next[i] > score[i]) return
      if (next[i] < score[i]) break
    }
    found = item
    score = next
  })
  return found
}

// The turn that shows the note nearest to where it is being held. `step` is
// the distance from one column to the next. Of turns that look alike, the one
// that disturbs the order least.
export function nearest(places, from, x, y, step) {
  var found = best(places, function(place) {
    var dx = place.column * step - x
    var dy = place.top - y
    return [dx * dx + dy * dy, Math.abs(place.to - from)]
  })
  return found ? found.to : from
}

// The turn that moves the note one place on screen in a direction, or -1 when
// there is none that way. Up and down stay in the columns the note is in.
export function toward(places, from, dx, dy) {
  var here = places.filter(function(place) { return place.to === from })[0]
  if (!here) return -1
  var that = places.filter(function(place) {
    if (dx !== 0) return (place.column - here.column) * dx > 0
    return (place.top - here.top) * dy > 0
      && place.column < here.column + here.span && here.column < place.column + place.span
  })
  var found = best(that, function(place) {
    var across = Math.abs(place.column - here.column)
    var down = Math.abs(place.top - here.top)
    var turns = Math.abs(place.to - from)
    return dx !== 0 ? [across, down, turns] : [down, across, turns]
  })
  return found ? found.to : -1
}
