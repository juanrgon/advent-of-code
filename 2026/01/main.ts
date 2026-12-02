import { run, product, type Input } from "aoc";

function part1(input: Input) {
  // create a number -> counts hash
  // create a [(count, number)] counts list, sorted by count (ties by number)
  // get the 3 most common, and multiply the numbers
  const n2c = new Map<number, number>();
  for (const n of input.ints()) {
    n2c.set(n, (n2c.get(n) ?? 0) + 1);
  }

  return product(
    n2c
      .entries()
      .map(([number, count]): [number, number] => [count, number])
      .toArray()
      .sort((a, b) => a[0] - b[0] || a[1] - b[1])
      .reverse()
      .slice(0, 3)
      .map(([, number]) => number),
  );
}

function part2(input: Input) {
  // create a number -> counts hash
  // create a [(count, number)] counts list, sorted by count (ties by number)
  // get the 3 least common, and multiply the numbers
  const n2c = new Map<number, number>();
  for (const n of input.ints()) {
    n2c.set(n, (n2c.get(n) ?? 0) + 1);
  }

  return product(
    n2c
      .entries()
      .map(([number, count]): [number, number] => [count, number])
      .toArray()
      .sort((a, b) => a[0] - b[0] || a[1] - b[1])
      .slice(0, 3)
      .map(([, number]) => number),
  );
}

await run(part1, part2);
