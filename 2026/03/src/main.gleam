import aoc
import gleam/dict
import gleam/int
import gleam/list
import gleam/result

pub fn main() {
  aoc.run(part1, part2)
}

fn part1(input: String) -> Int {
  // for each # at (x, y), check if there is a square of size 1, 2, ... W (width of the grid).
  // for a width of z a square if (x, y), (x, y + z), (x + z, y), (x + z, y + z) are #
  let grid = input |> aoc.parse_grid

  let width =
    {
      grid
      |> dict.keys
      |> list.map(fn(x) { x.1 })
      |> list.reduce(int.max)
      |> result.unwrap(0)
    }
    + 1

  grid
  |> dict.filter(fn(_, v) { v == "#" })
  |> dict.map_values(fn(k, _) {
    aoc.range(1, width - 1)
    |> list.map(fn(i) {
      [#(0, 0), #(1, 0), #(0, 1), #(1, 1)]
      |> list.map(fn(t) { #(t.0 * i, t.1 * i) })
      |> list.map(fn(t) { #(k.0 + t.0, k.1 + t.1) })
      |> list.map(fn(t) { grid |> dict.get(#(t.0, t.1)) |> result.unwrap(".") })
      |> list.all(fn(v) { v == "#" })
      |> fn(b) {
        case b {
          True -> 1
          False -> 0
        }
      }
    })
    |> int.sum
  })
  |> dict.values
  |> int.sum
}

type SquarePath {
  SquarePath(start: #(Int, Int), delta0: Int, delta1: Int)
}

// return the three corners of the square
fn corners(sp: SquarePath) -> List(#(Int, Int)) {
  // Move along the current side, then turn 90 degrees: (d0, d1) -> (-d1, d0)
  let step = fn(p: SquarePath) {
    SquarePath(
      #(p.start.0 + p.delta0, p.start.1 + p.delta1),
      -p.delta1,
      p.delta0,
    )
  }

  let sp1 = step(sp)
  let sp2 = step(sp1)
  let sp3 = step(sp2)

  [sp1.start, sp2.start, sp3.start]
}

fn part2(input: String) -> Int {
  let grid = input |> aoc.parse_grid

  grid
  |> dict.filter(fn(_, v) { v == "#" })
  |> dict.keys
  |> list.combination_pairs
  // corners() always turns the same way, so a side only finds the square on
  // one side of it. Try each pair in both directions.
  |> list.flat_map(fn(pair) { [pair, #(pair.1, pair.0)] })
  |> list.map(fn(pair) {
    SquarePath(
      start: pair.0,
      delta0: pair.1.0 - pair.0.0,
      delta1: pair.1.1 - pair.0.1,
    )
  })
  |> list.map(corners)
  |> list.count(fn(cs) { list.all(cs, fn(c) { dict.get(grid, c) == Ok("#") }) })
  // Each square is found once from each of its 4 sides
  |> fn(x) { x / 4 }
}
