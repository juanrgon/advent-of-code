import aoc
import gleam/list

pub fn main() {
  aoc.run(part1, part2)
}

fn part1(input: String) -> Int {
  input |> aoc.lines |> list.length
}

fn part2(input: String) -> Int {
  input |> aoc.ints |> list.length
}
