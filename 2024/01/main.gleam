import aoc
import gleam/dict
import gleam/int
import gleam/list
import gleam/result

pub fn main() {
  aoc.run(part1, part2)
}

fn columns(input: String) -> #(List(Int), List(Int)) {
  let assert [left, right] =
    input |> aoc.lines |> list.map(aoc.ints) |> list.transpose
  #(left, right)
}

fn part1(input: String) -> Int {
  let #(left, right) = columns(input)
  list.map2(
    list.sort(left, int.compare),
    list.sort(right, int.compare),
    fn(a, b) { int.absolute_value(a - b) },
  )
  |> int.sum
}

fn part2(input: String) -> Int {
  let #(left, right) = columns(input)
  let counts = aoc.counter(right)
  left
  |> list.map(fn(x) { x * result.unwrap(dict.get(counts, x), 0) })
  |> int.sum
}
