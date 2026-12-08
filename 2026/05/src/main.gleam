import aoc
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub fn main() {
  aoc.run(part1, part2)
}

fn part1(input: String) -> Int {
  set.from_list({
    input
    |> parse_buttons
    |> supersequences(3)
    |> list.map(fn(buttons) { chain(0, buttons) })
  })
  |> set.to_list
  |> int.sum
}

fn part2(input: String) -> Int {
  press_random_buttons(
    seen: set.from_list([0]),
    new: set.from_list([0]),
    buttons: { input |> parse_buttons },
  )
  |> set.to_list
  |> int.sum
}

fn press_random_buttons(
  seen seen: set.Set(Int),
  new new: set.Set(Int),
  buttons buttons: List(Button),
) {
  case set.is_empty(new) {
    True -> seen
    False -> {
      let s =
        new
        |> set.to_list
        |> list.flat_map(fn(n) { buttons |> list.map(fn(b) { b.press(n) }) })
        |> list.filter(fn(n) { n < 10_000 })
        |> set.from_list
        |> set.difference(new)
        |> set.difference(seen)

      press_random_buttons(set.union(new, seen), s, buttons)
    }
  }
}

fn parse_buttons(input: String) -> List(Button) {
  input
  |> string.split(" ")
  |> list.map(fn(s) {
    s |> string.remove_prefix("[") |> string.remove_suffix("]")
  })
  |> list.map(parse_button)
}

fn supersequences(l: List(a), size: Int) -> List(List(a)) {
  aoc.range(0, size) |> list.flat_map(sequences(l, _))
}

fn sequences(l: List(a), size: Int) -> List(List(a)) {
  case size {
    0 -> [[]]
    _ -> {
      use el <- list.flat_map(l)
      use rest <- list.map(sequences(l, size - 1))
      [el, ..rest]
    }
  }
}

// The label is only there so `echo` shows something readable
type Button {
  Button(label: String, press: fn(Int) -> Int)
}

fn parse_button(text: String) -> Button {
  Button(text, parse_press(text))
}

fn parse_press(text: String) -> fn(Int) -> Int {
  case text {
    "oct" -> oct()
    "bksp" -> bksp()
    "*" <> a -> mult(to_int(a))
    "/" <> a -> div(to_int(a))
    _ ->
      case string.split_once(text, "->") {
        Ok(#(a, b)) -> replace_digits(to_int(a), to_int(b))
        Error(Nil) -> append(to_int(text))
      }
  }
}

fn to_int(s) {
  let assert Ok(n) = int.parse(s) as { "not a number: " <> s }
  n
}

fn append(digit) {
  fn(num: Int) { num * 10 + digit }
}

fn mult(with) {
  fn(num) { num * with }
}

fn div(with) {
  fn(num) { num / with }
}

fn replace_digits(from_digit, to_digit) {
  fn(num) {
    num
    |> int.to_string
    |> string.replace(from_digit |> int.to_string, to_digit |> int.to_string)
    |> int.parse
    |> result.unwrap(0)
  }
}

fn oct() {
  fn(num) {
    num
    |> int.to_base8
    |> int.parse
    |> result.unwrap(0)
  }
}

fn bksp() {
  fn(num) { num / 10 }
}

fn chain(num: Int, buttons: List(Button)) -> Int {
  list.fold(buttons, num, fn(acc, button) { button.press(acc) })
}
