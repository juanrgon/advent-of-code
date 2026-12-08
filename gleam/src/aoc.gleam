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

// --- Pretty printing -------------------------------------------------------

/// Like `echo`, but splits long values across lines. Prints to stderr, so the
/// answer on stdout is left alone, and returns the value so it fits in a pipe:
///
/// ```gleam
/// buttons |> aoc.pprint |> list.length
/// ```
pub fn pprint(value: a) -> a {
  io.println_error(pretty(value))
  value
}

/// The text `echo` would print for `value`, split across lines so each line
/// fits in 80 columns where it can.
pub fn pretty(value: a) -> String {
  let #(items, _, _) =
    parse_inspected(string.to_graphemes(string.inspect(value)), "", [], [])
  items
  |> list.map(render_item(_, 0))
  |> string.join(", ")
}

const pretty_width = 80

// string.inspect output, split into brackets and the comma-separated items in
// them. A group's `open` keeps any text in front of the bracket, like
// "Button(" or "#(".
type Doc {
  Text(String)
  Group(open: String, items: List(List(Doc)), close: String)
}

// Reads items until a closing bracket or the end. Returns the items, the
// closing bracket ("" at the end), and the text after it.
fn parse_inspected(
  chars: List(String),
  text: String,
  item: List(Doc),
  items: List(List(Doc)),
) -> #(List(List(Doc)), String, List(String)) {
  case chars {
    [] -> #(finish_items(text, item, items), "", [])
    ["\"", ..rest] -> {
      let #(s, rest) = read_string_literal(rest, "\"")
      parse_inspected(rest, text <> s, item, items)
    }
    [c, ..rest] if c == "(" || c == "[" || c == "{" -> {
      let #(inner, close, rest) = parse_inspected(rest, "", [], [])
      parse_inspected(rest, "", [Group(text <> c, inner, close), ..item], items)
    }
    [c, ..rest] if c == ")" || c == "]" || c == "}" -> #(
      finish_items(text, item, items),
      c,
      rest,
    )
    [",", ..rest] -> {
      let items = [finish_item(text, item), ..items]
      parse_inspected(list.drop_while(rest, fn(c) { c == " " }), "", [], items)
    }
    [c, ..rest] -> parse_inspected(rest, text <> c, item, items)
  }
}

// Copies a string literal as is, so brackets and commas inside it are ignored
fn read_string_literal(
  chars: List(String),
  acc: String,
) -> #(String, List(String)) {
  case chars {
    [] -> #(acc, [])
    ["\\", c, ..rest] -> read_string_literal(rest, acc <> "\\" <> c)
    ["\"", ..rest] -> #(acc <> "\"", rest)
    [c, ..rest] -> read_string_literal(rest, acc <> c)
  }
}

fn finish_item(text: String, item: List(Doc)) -> List(Doc) {
  case text {
    "" -> list.reverse(item)
    _ -> list.reverse([Text(text), ..item])
  }
}

fn finish_items(
  text: String,
  item: List(Doc),
  items: List(List(Doc)),
) -> List(List(Doc)) {
  [finish_item(text, item), ..items]
  |> list.reverse
  |> list.filter(fn(i) { i != [] })
}

fn flat_doc(doc: Doc) -> String {
  case doc {
    Text(s) -> s
    Group(open, items, close) ->
      open <> string.join(list.map(items, flat_item), ", ") <> close
  }
}

fn flat_item(item: List(Doc)) -> String {
  item |> list.map(flat_doc) |> string.concat
}

fn fits(s: String, indent: Int) -> Bool {
  indent + string.length(s) <= pretty_width
}

fn render_item(item: List(Doc), indent: Int) -> String {
  let flat = flat_item(item)
  case fits(flat, indent) {
    True -> flat
    False -> item |> list.map(render_doc(_, indent)) |> string.concat
  }
}

// A group that doesn't fit puts each item on its own line, one level deeper
fn render_doc(doc: Doc, indent: Int) -> String {
  let flat = flat_doc(doc)
  case doc, fits(flat, indent) {
    Text(s), _ -> s
    _, True -> flat
    Group(open, [], close), False -> open <> close
    Group(open, items, close), False -> {
      let pad = string.repeat(" ", indent + 2)
      let lines =
        items
        |> list.map(fn(i) { pad <> render_item(i, indent + 2) <> ",\n" })
        |> string.concat
      open <> "\n" <> lines <> string.repeat(" ", indent) <> close
    }
  }
}
