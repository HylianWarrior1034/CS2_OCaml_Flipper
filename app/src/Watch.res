// The items on the Watcher page.
type threshold = AtLeast | Below

type t = {
  id: int,
  itemHash: string,
  threshold: threshold,
  target: float,
}

let nextId = (items: array<t>) => items->Array.reduce(0, (highest, item) => max(highest, item.id)) + 1

let isAlert = (item: t, price: float) =>
  switch item.threshold {
  | AtLeast => price >= item.target
  | Below => price < item.target
  }

let thresholdLabel = threshold =>
  switch threshold {
  | AtLeast => "at or above"
  | Below => "below"
  }
