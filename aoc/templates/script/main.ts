import { run, type Input } from "aoc";

function part1(input: Input) {
  return input.lines().length;
}

function part2(input: Input) {
  return input.ints().length;
}

await run(part1, part2);
