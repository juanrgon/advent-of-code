import aoc
import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn main() {
  aoc.run(part1, part2)
}

fn part1(input: String) -> Int {
  input
  |> aoc.lines
  |> list.map(shortest_pattern)
  |> int.sum
}

fn part2(input: String) -> Int {
  input
  |> string.replace(each: "\n", with: "")
  |> shortest_pattern
}

fn shortest_pattern(barcode: String) -> Int {
  let letters = barcode |> string.to_graphemes
  let n = letters |> list.length

  // list.find stops at the first length that works
  aoc.range(1, n)
  |> list.find(fn(k) { is_repeated_prefix(letters, list.take(letters, k)) })
  |> result.unwrap(n)
}

fn is_repeated_prefix(b: List(String), prefix: List(String)) -> Bool {
  use <- bool.guard(when: b == [], return: True)

  let #(chunk, rest) = list.split(b, list.length(prefix))

  case check_match(chunk, prefix) {
    PrefixMatch(True, resolved) -> is_repeated_prefix(rest, resolved)
    _ -> False
  }
}

type PrefixMatch {
  PrefixMatch(status: Bool, resolved: List(String))
}

fn check_match(x: List(String), y: List(String)) -> PrefixMatch {
  let eval =
    list.zip(x, y)
    |> list.map(fn(pair) {
      case pair {
        #("?", b) -> Ok(b)
        #(a, "?") -> Ok(a)
        #(a, b) if a == b -> Ok(a)
        _ -> Error(Nil)
      }
    })

  case list.all(eval, result.is_ok) {
    True -> PrefixMatch(True, resolved: eval |> result.values)
    False -> PrefixMatch(False, resolved: [])
  }
}
