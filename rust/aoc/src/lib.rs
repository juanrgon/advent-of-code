//! Helpers for Advent of Code solutions in Rust. Mirrors the Python `aoc` package.
//!
//! A solution is a binary that reads the puzzle input on stdin and is called with the
//! part (`1` or `2`) as its only argument. The answer is printed as the last line of
//! stdout, so debug `println!`s are fine. `aoc run -l rust` handles all of that.
//!
//! ```ignore
//! use aoc::*;
//!
//! fn part1(input: &Input) -> i64 {
//!     input.ints().iter().sum()
//! }
//!
//! fn part2(input: &Input) -> String {
//!     input.lines()[0].to_uppercase()
//! }
//!
//! fn main() {
//!     aoc::run(part1, part2);
//! }
//! ```
//!
//! Return a concrete type (`i64`, `usize`, `String`, ...) from each part rather than
//! `impl Display`: in edition 2024 an `impl Trait` return captures the input's lifetime,
//! which can't be passed to `run`.

mod grid;

pub use grid::{DIRS4, DIRS8, Grid, Point, step};

use std::fmt::Display;
use std::io::Read;
use std::time::Instant;

/// The puzzle input, with leading blank lines and trailing whitespace removed.
pub struct Input {
    pub raw: String,
}

impl Input {
    pub fn new(text: &str) -> Self {
        Input { raw: clean(text) }
    }

    /// Every line of the input.
    pub fn lines(&self) -> Vec<&str> {
        self.raw.lines().collect()
    }

    /// Every integer in the input, including negatives (like Python's `aoc.ints`).
    pub fn ints(&self) -> Vec<i64> {
        ints(&self.raw)
    }

    /// Blank-line-separated blocks, each split into lines.
    pub fn paragraphs(&self) -> Vec<Vec<&str>> {
        self.raw
            .split("\n\n")
            .map(|p| p.lines().collect())
            .collect()
    }

    /// The input as a grid of characters.
    pub fn grid(&self) -> Grid<char> {
        Grid::parse(&self.raw, |c| c)
    }

    /// The input as a grid, converting each character with `f`.
    pub fn grid_with<T>(&self, f: impl FnMut(char) -> T) -> Grid<T> {
        Grid::parse(&self.raw, f)
    }

    /// The input as a grid of digits (like Python's `Grid.from_str` default).
    pub fn digit_grid(&self) -> Grid<u32> {
        Grid::parse(&self.raw, |c| c.to_digit(10).expect("not a digit"))
    }
}

/// Every integer in `s`, including negatives.
pub fn ints(s: &str) -> Vec<i64> {
    let bytes = s.as_bytes();
    let mut out = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        let neg = bytes[i] == b'-' && i + 1 < bytes.len() && bytes[i + 1].is_ascii_digit();
        if bytes[i].is_ascii_digit() || neg {
            let start = i;
            i += 1;
            while i < bytes.len() && bytes[i].is_ascii_digit() {
                i += 1;
            }
            out.push(s[start..i].parse().unwrap());
        } else {
            i += 1;
        }
    }
    out
}

/// Drop leading blank lines (but keep indentation on the first real line, which some
/// puzzles depend on) and trailing whitespace.
fn clean(text: &str) -> String {
    let mut rest = text;
    while let Some(i) = rest.find('\n') {
        if !rest[..i].trim().is_empty() {
            break;
        }
        rest = &rest[i + 1..];
    }
    rest.trim_end().to_string()
}

/// Entry point for a solution binary.
///
/// `solution 1 < input` prints part 1, `solution 2 < input` prints part 2, and
/// `solution < input` prints both with labels and timings.
pub fn run<A: Display, B: Display>(part1: impl Fn(&Input) -> A, part2: impl Fn(&Input) -> B) {
    let mut text = String::new();
    std::io::stdin()
        .read_to_string(&mut text)
        .expect("failed to read input from stdin");
    let input = Input::new(&text);

    match std::env::args().nth(1).as_deref() {
        Some("1") => println!("{}", part1(&input)),
        Some("2") => println!("{}", part2(&input)),
        None => {
            let t = Instant::now();
            println!("Part 1: {} ({:.2?})", part1(&input), t.elapsed());
            let t = Instant::now();
            println!("Part 2: {} ({:.2?})", part2(&input), t.elapsed());
        }
        Some(other) => panic!("unknown part {other:?}, expected 1 or 2"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_ints() {
        assert_eq!(ints("x=-3, y=14 a-b 7-2"), vec![-3, 14, 7, -2]);
    }

    #[test]
    fn cleans_input() {
        assert_eq!(Input::new("\n\n  a\nb\n\n").raw, "  a\nb");
    }

    #[test]
    fn paragraphs() {
        let input = Input::new("a\nb\n\nc\n");
        assert_eq!(input.paragraphs(), vec![vec!["a", "b"], vec!["c"]]);
    }
}
