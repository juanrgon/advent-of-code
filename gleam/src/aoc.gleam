//// Helpers for Advent of Code solutions in Gleam. Mirrors the Python aoc package.
////
//// A solution reads the puzzle input on stdin and is called with the part ("1" or
//// "2") as its only argument. The answer is printed as the last line of stdout.
//// `aoc run -l gleam` handles all of that.
////
//// ```gleam
//// import aoc
////
//// pub fn main() {
////   aoc.run(part1, part2)
//// }
//// ```

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

// --- Running ---------------------------------------------------------------

@external(erlang, "aoc_ffi", "read_stdin")
fn read_stdin() -> String

@external(erlang, "aoc_ffi", "args")
fn args() -> List(String)

/// Entry point for a solution whose answers are Ints.
///
/// `1` prints part 1, `2` prints part 2, and no argument prints both with labels.
pub fn run(part1: fn(String) -> Int, part2: fn(String) -> Int) -> Nil {
  run_strings(fn(s) { int.to_string(part1(s)) }, fn(s) {
    int.to_string(part2(s))
  })
}

/// Like `run`, for answers that aren't numbers. For one Int part and one String
/// part, wrap the Int one with `int.to_string`.
pub fn run_strings(
  part1: fn(String) -> String,
  part2: fn(String) -> String,
) -> Nil {
  let input = trim(read_stdin())
  case args() {
    ["1"] -> io.println(part1(input))
    ["2"] -> io.println(part2(input))
    [] -> {
      io.println("Part 1: " <> part1(input))
      io.println("Part 2: " <> part2(input))
    }
    other -> {
      let message = "expected 1 or 2, got " <> string.inspect(other)
      panic as message
    }
  }
}

// --- Parsing ---------------------------------------------------------------

/// Drop leading blank lines (keeping indentation on the first real line) and
/// trailing whitespace.
pub fn trim(s: String) -> String {
  s
  |> string.trim_end
  |> string.split("\n")
  |> list.drop_while(fn(line) { string.trim(line) == "" })
  |> string.join("\n")
}

pub fn lines(s: String) -> List(String) {
  string.split(s, "\n")
}

/// Blank-line-separated blocks, each split into lines.
pub fn paragraphs(s: String) -> List(List(String)) {
  s |> string.split("\n\n") |> list.map(lines)
}

/// Every integer in the string, including negatives.
pub fn ints(s: String) -> List(Int) {
  let #(found, current) =
    s
    |> string.to_graphemes
    |> list.fold(#([], ""), fn(acc, c) {
      let #(found, current) = acc
      case is_digit(c), c {
        True, _ -> #(found, current <> c)
        False, "-" -> #(flush(found, current), "-")
        False, _ -> #(flush(found, current), "")
      }
    })
  flush(found, current) |> list.reverse
}

fn flush(found: List(Int), current: String) -> List(Int) {
  case int.parse(current) {
    Ok(n) -> [n, ..found]
    Error(Nil) -> found
  }
}

fn is_digit(c: String) -> Bool {
  case c {
    "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" -> True
    _ -> False
  }
}

// --- Grids -----------------------------------------------------------------

/// #(row, col)
pub type Point =
  #(Int, Int)

pub type Grid(a) =
  Dict(Point, a)

pub fn parse_grid(s: String) -> Grid(String) {
  parse_grid_with(s, fn(c) { c })
}

pub fn parse_grid_with(s: String, f: fn(String) -> a) -> Grid(a) {
  s
  |> lines
  |> list.index_map(fn(line, r) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(ch, c) { #(#(r, c), f(ch)) })
  })
  |> list.flatten
  |> dict.from_list
}

/// Up, right, down, left (clockwise).
pub const dirs4: List(Point) = [#(-1, 0), #(0, 1), #(1, 0), #(0, -1)]

/// All eight neighbors, clockwise from up.
pub const dirs8: List(Point) = [
  #(-1, 0),
  #(-1, 1),
  #(0, 1),
  #(1, 1),
  #(1, 0),
  #(1, -1),
  #(0, -1),
  #(-1, -1),
]

pub fn add(a: Point, b: Point) -> Point {
  #(a.0 + b.0, a.1 + b.1)
}

pub fn turn_right(p: Point) -> Point {
  #(p.1, int.negate(p.0))
}

pub fn turn_left(p: Point) -> Point {
  #(int.negate(p.1), p.0)
}

/// In-bounds up/right/down/left neighbors with their values.
pub fn neighbors4(g: Grid(a), p: Point) -> List(#(Point, a)) {
  neighbors(g, p, dirs4)
}

/// In-bounds neighbors including diagonals, with their values.
pub fn neighbors8(g: Grid(a), p: Point) -> List(#(Point, a)) {
  neighbors(g, p, dirs8)
}

fn neighbors(g: Grid(a), p: Point, dirs: List(Point)) -> List(#(Point, a)) {
  list.filter_map(dirs, fn(d) {
    let q = add(p, d)
    dict.get(g, q) |> result.map(fn(v) { #(q, v) })
  })
}

pub fn find_point(g: Grid(a), f: fn(a) -> Bool) -> Result(Point, Nil) {
  g
  |> dict.to_list
  |> list.find(fn(entry) { f(entry.1) })
  |> result.map(fn(entry) { entry.0 })
}

pub fn show_grid(g: Grid(String)) -> String {
  let #(max_r, max_c) =
    dict.keys(g)
    |> list.fold(#(-1, -1), fn(acc, p) {
      #(int.max(acc.0, p.0), int.max(acc.1, p.1))
    })
  range(0, max_r)
  |> list.map(fn(r) {
    range(0, max_c)
    |> list.map(fn(c) { dict.get(g, #(r, c)) |> result.unwrap(" ") })
    |> string.concat
  })
  |> string.join("\n")
}

// --- Misc ------------------------------------------------------------------

/// The ints from `from` to `to`, both included. Empty when `from > to`.
/// (The stdlib's `list.range` is gone; `int.range` is a fold with `to` excluded.)
pub fn range(from: Int, to: Int) -> List(Int) {
  case from > to {
    True -> []
    False -> int.range(from: to, to: from - 1, with: [], run: list.prepend)
  }
}

/// Count occurrences of each element, like Python's collections.Counter.
pub fn counter(xs: List(a)) -> Dict(a, Int) {
  list.fold(xs, dict.new(), fn(counts, x) {
    dict.upsert(counts, x, fn(old) {
      case old {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
}
