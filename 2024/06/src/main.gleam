import aoc.{type Grid, type Point}
import gleam/dict
import gleam/list
import gleam/set.{type Set}

pub fn main() {
  aoc.run(part1, part2)
}

/// The visited cells, or Error if the guard loops.
fn walk(g: Grid(String), start: Point) -> Result(Set(Point), Nil) {
  let up = #(-1, 0)
  go(g, start, up, set.from_list([#(start, up)]))
}

fn go(g, pos, dir, seen: Set(#(Point, Point))) -> Result(Set(Point), Nil) {
  let next = aoc.add(pos, dir)
  case dict.get(g, next) {
    Error(Nil) -> Ok(set.map(seen, fn(state) { state.0 }))
    Ok("#") -> step(g, pos, aoc.turn_right(dir), seen)
    Ok(_) -> step(g, next, dir, seen)
  }
}

fn step(g, pos, dir, seen) {
  case set.contains(seen, #(pos, dir)) {
    True -> Error(Nil)
    False -> go(g, pos, dir, set.insert(seen, #(pos, dir)))
  }
}

fn part1(input: String) -> Int {
  let g = aoc.parse_grid(input)
  let assert Ok(start) = aoc.find_point(g, fn(c) { c == "^" })
  let assert Ok(path) = walk(g, start)
  set.size(path)
}

fn part2(input: String) -> Int {
  let g = aoc.parse_grid(input)
  let assert Ok(start) = aoc.find_point(g, fn(c) { c == "^" })
  let assert Ok(path) = walk(g, start)
  path
  |> set.delete(start)
  |> set.to_list
  |> list.count(fn(p) { walk(dict.insert(g, p, "#"), start) == Error(Nil) })
}
