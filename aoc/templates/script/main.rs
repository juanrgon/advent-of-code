use aoc::*;

fn part1(input: &Input) -> usize {
    input.lines().len()
}

fn part2(input: &Input) -> usize {
    input.ints().len()
}

fn main() {
    aoc::run(part1, part2);
}
