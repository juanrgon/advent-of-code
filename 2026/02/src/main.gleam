import aoc
import gleam/dict.{type Dict}
import gleam/list
import gleam/option
import gleam/result
import gleam/string

pub fn main() {
  aoc.run(part1, part2)
}

type State {
  State(char: String, traveled: Int)
}

fn part1(input: String) -> Int {
  let rainbow =
    dict.from_list([
      #("r", 0),
      #("o", 1),
      #("y", 2),
      #("g", 3),
      #("b", 4),
      #("v", 5),
    ])

  let final_state =
    input
    |> string.split("")
    |> list.fold(State("r", 0), fn(prev_state, next_char) {
      let i = {
        rainbow |> dict.get(prev_state.char) |> result.unwrap(-1)
      }
      let j = {
        rainbow |> dict.get(next_char) |> result.unwrap(-1)
      }

      State(next_char, {
        prev_state.traveled
        + {
          case j - i <= 0 {
            True -> j - i + 6
            False -> j - i
          }
        }
      })
    })

  final_state.traveled
}

fn part2(input: String) -> Int {
  let counts = input |> string.to_graphemes |> aoc.counter

  build_program("r", counts) |> part1
}

fn build_program(current: String, counts: Dict(String, Int)) -> String {
  let max_distances =
    dict.from_list([
      #("r", ["r", "v", "b", "g", "y", "o"]),
      #("o", ["o", "r", "v", "b", "g", "y"]),
      #("y", ["y", "o", "r", "v", "b", "g"]),
      #("g", ["g", "y", "o", "r", "v", "b"]),
      #("b", ["b", "g", "y", "o", "r", "v"]),
      #("v", ["v", "b", "g", "y", "o", "r"]),
    ])

  let furthest =
    max_distances
    |> dict.get(current)
    |> result.unwrap([])
    |> list.find(fn(color) { dict.has_key(counts, color) })

  case furthest {
    Error(Nil) -> ""
    Ok(next) -> {
      let new_counts =
        counts
        |> dict.upsert(next, fn(count) { option.unwrap(count, 1) - 1 })
        |> dict.filter(fn(_, count) { count > 0 })

      next <> build_program(next, new_counts)
    }
  }
}
