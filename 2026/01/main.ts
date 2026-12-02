import { run, type Input } from "aoc";

function part1(input: Input) {
  // create a number -> counts hash
  // create a [(count, number)] counts list
  // sort, get the first 3, and multiply the numbers
    input.ints().reduce((i, n2c) => {
        n2c[0]
     }, {});

  return input.lines().length;
}

function part2(input: Input) {
  return input.ints().length;
}

await run(part1, part2);
