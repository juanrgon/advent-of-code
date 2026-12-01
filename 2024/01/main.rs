use aoc::*;
use std::collections::HashMap;

fn columns(input: &Input) -> (Vec<i64>, Vec<i64>) {
    input.lines().iter().map(|l| { let n = ints(l); (n[0], n[1]) }).unzip()
}

fn part1(input: &Input) -> i64 {
    let (mut left, mut right) = columns(input);
    left.sort();
    right.sort();
    left.iter().zip(&right).map(|(l, r)| (l - r).abs()).sum::<i64>()
}

fn part2(input: &Input) -> i64 {
    let (left, right) = columns(input);
    let mut counts = HashMap::new();
    for r in right {
        *counts.entry(r).or_insert(0) += 1;
    }
    left.iter().map(|l| l * counts.get(l).unwrap_or(&0)).sum::<i64>()
}

fn main() {
    aoc::run(part1, part2);
}
