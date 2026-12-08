import test from "node:test"
import assert from "node:assert/strict"
import { put, range, slots, nearest, toward } from "../lib/Layout.mjs"

const narrow = (height) => ({ span: 1, height })
const wide = (height) => ({ span: 2, height })
const all = (items) => ({ first: 0, last: items.length - 1 })

test("a note goes under the shortest column there is room in", () => {
  const bottom = [0, 0, 0]
  assert.deepEqual(put(bottom, 1, 100, 10), { column: 0, top: 0 })
  assert.deepEqual(put(bottom, 1, 50, 10), { column: 1, top: 0 })
  assert.deepEqual(put(bottom, 2, 20, 10), { column: 1, top: 60 })
  assert.deepEqual(bottom, [110, 90, 90])
})

test("a note moves only among those pinned as it is", () => {
  const pinned = [true, true, false, false, false]
  assert.deepEqual(range(pinned, 1), { first: 0, last: 1 })
  assert.deepEqual(range(pinned, 2), { first: 2, last: 4 })
  assert.deepEqual(range([false], 0), { first: 0, last: 0 })
})

test("each turn a note may take has the place the layout gives it", () => {
  const items = [narrow(100), narrow(50), narrow(80), narrow(60)]
  const places = slots(items, 3, all(items), 2, 10)
  assert.deepEqual(places.map((place) => [place.to, place.column, place.top]), [
    [0, 0, 0], [1, 1, 0], [2, 1, 60], [3, 0, 110]
  ])
  assert.deepEqual(slots(items, 3, { first: 2, last: 3 }, 2, 10).map((place) => place.to), [2, 3])
  // The places are those of the order the move would leave.
  for (const place of places) {
    const order = items.slice(0, 3)
    order.splice(place.to, 0, items[3])
    const bottom = [0, 0]
    const laid = order.map((item) => put(bottom, item.span, item.height, 10))
    assert.deepEqual(laid[place.to], { column: place.column, top: place.top })
  }
})

test("a dragged note takes the turn that shows it nearest to the hand", () => {
  const items = [narrow(100), narrow(100), narrow(100), narrow(100)]
  const places = slots(items, 0, all(items), 2, 10)
  assert.equal(nearest(places, 0, 5, 5, 210), 0)
  assert.equal(nearest(places, 0, 200, 10, 210), 1)
  assert.equal(nearest(places, 0, 10, 120, 210), 2)
  assert.equal(nearest(places, 0, 900, 900, 210), 3)
})

test("of turns that look alike, the nearest to the note's own is taken", () => {
  const items = [wide(100), wide(100), narrow(40)]
  const places = [{ to: 0, column: 0, span: 1, top: 0 }, { to: 2, column: 0, span: 1, top: 0 }]
  assert.equal(nearest(places, 2, 0, 0, 210), 2)
  assert.equal(nearest([], 1, 0, 0, 210), 1)
  assert.equal(slots(items, 2, all(items), 2, 10).length, 3)
})

test("the keys move a note one place the way they point", () => {
  const items = [narrow(100), narrow(100), narrow(100), narrow(100)]
  const from = (at) => slots(items, at, all(items), 2, 10)
  assert.equal(toward(from(0), 0, 1, 0), 1)
  assert.equal(toward(from(0), 0, 0, 1), 2)
  assert.equal(toward(from(3), 3, -1, 0), 2)
  assert.equal(toward(from(3), 3, 0, -1), 1)
  assert.equal(toward(from(0), 0, -1, 0), -1)
  assert.equal(toward(from(0), 0, 0, -1), -1)
})

test("on a board of one column, up and down step through the order", () => {
  const items = [narrow(100), narrow(60), narrow(80)]
  const places = slots(items, 1, all(items), 1, 10)
  assert.equal(toward(places, 1, 0, -1), 0)
  assert.equal(toward(places, 1, 0, 1), 2)
  assert.equal(toward(places, 1, 1, 0), -1)
})
