import aoc
import gleam/dict
import gleam/int
import gleam/list

pub fn main() {
  aoc.run(part1, part2)
}

fn part1(input: String) -> Int {
  input
  |> aoc.ints
  |> aoc.counter
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  |> list.reverse
  |> list.map(fn(x) { x.0 })
  |> list.take(3)
  |> int.product
}

fn part2(input: String) -> Int {
  input
  |> aoc.ints
  |> aoc.counter
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  |> list.map(fn(x) { x.0 })
  |> list.take(3)
  |> int.product
}
