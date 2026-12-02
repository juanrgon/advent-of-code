/**
 * Helpers for Advent of Code solutions in TypeScript, run with Bun. Mirrors the Go and
 * Gleam helpers.
 *
 * A solution reads the puzzle input on stdin and is called with the part ("1" or "2")
 * as its only argument. The answer is printed as the last line of stdout, so debug
 * prints are fine. `aoc run -l typescript` handles all of that.
 *
 *   import { run, sum, type Input } from "aoc";
 *   const part1 = (input: Input) => sum(input.ints());
 *   const part2 = (input: Input) => input.lines().length;
 *   await run(part1, part2);
 */

export type Answer = number | bigint | string;

/** The puzzle input, with leading blank lines and trailing whitespace removed. */
export class Input {
  readonly raw: string;

  constructor(text: string) {
    this.raw = clean(text);
  }

  /** Every line of the input. */
  lines(): string[] {
    return this.raw.split("\n");
  }

  /** Every integer in the input, including negatives. */
  ints(): number[] {
    return ints(this.raw);
  }

  /** Blank-line-separated blocks, each split into lines. */
  paragraphs(): string[][] {
    return this.raw.split("\n\n").map((p) => p.split("\n"));
  }

  /** The input as a grid of characters. */
  grid(): Grid<string> {
    return Grid.parse(this.raw, (ch) => ch);
  }

  /** The input as a grid of digits. */
  digitGrid(): Grid<number> {
    return Grid.parse(this.raw, Number);
  }
}

/**
 * The entry point for a solution.
 *
 * `bun main.ts 1 < input` prints part 1, `bun main.ts 2 < input` prints part 2, and
 * `bun main.ts < input` prints both with labels and timings.
 */
export async function run(
  part1: (input: Input) => Answer,
  part2: (input: Input) => Answer,
): Promise<void> {
  const input = new Input(await Bun.stdin.text());
  const part = process.argv[2] ?? "";

  switch (part) {
    case "1":
      console.log(String(part1(input)));
      break;
    case "2":
      console.log(String(part2(input)));
      break;
    case "":
      for (const [n, fn] of [[1, part1], [2, part2]] as const) {
        const start = performance.now();
        const answer = fn(input);
        const ms = (performance.now() - start).toFixed(1);
        console.log(`Part ${n}: ${answer} (${ms}ms)`);
      }
      break;
    default:
      throw new Error(`unknown part ${JSON.stringify(part)}, expected 1 or 2`);
  }
}

/** Every integer in `s`, including negatives. */
export function ints(s: string): number[] {
  return (s.match(/-?\d+/g) ?? []).map(Number);
}

function clean(text: string): string {
  // Drop leading blank lines, but keep indentation on the first real line.
  return text.replace(/^(?:[ \t\r]*\n)+/, "").trimEnd();
}

// ---- Array helpers ----

export const sum = (xs: readonly number[]): number => xs.reduce((a, b) => a + b, 0);

export const product = (xs: readonly number[]): number => xs.reduce((a, b) => a * b, 1);

/** Counts occurrences of each element, like Python's collections.Counter. */
export function counter<T>(xs: Iterable<T>): Map<T, number> {
  const counts = new Map<T, number>();
  for (const x of xs) counts.set(x, (counts.get(x) ?? 0) + 1);
  return counts;
}

/** Integers from `start` up to, but not including, `end`. */
export function range(start: number, end: number, step = 1): number[] {
  const out: number[] = [];
  for (let i = start; step > 0 ? i < end : i > end; i += step) out.push(i);
  return out;
}

// ---- Grids ----

/** A [row, col] position. It doubles as a direction. */
export type Point = readonly [r: number, c: number];

export const add = (p: Point, q: Point): Point => [p[0] + q[0], p[1] + q[1]];

/** Rotates a direction 90° clockwise. */
export const turnRight = ([r, c]: Point): Point => [c, -r];

/** Rotates a direction 90° counter-clockwise. */
export const turnLeft = ([r, c]: Point): Point => [-c, r];

/** A string key for a Point, for use in a Set or Map (arrays compare by reference). */
export const key = ([r, c]: Point): string => `${r},${c}`;

export const UP: Point = [-1, 0];
export const RIGHT: Point = [0, 1];
export const DOWN: Point = [1, 0];
export const LEFT: Point = [0, -1];

/** Up, right, down, left (clockwise). */
export const DIRS4: readonly Point[] = [UP, RIGHT, DOWN, LEFT];

/** All eight neighbors, clockwise from up. */
export const DIRS8: readonly Point[] = [UP, [-1, 1], RIGHT, [1, 1], DOWN, [1, -1], LEFT, [-1, -1]];

/** A dense, rectangular grid indexed by Point. */
export class Grid<T> {
  constructor(readonly cells: T[][]) {}

  static parse<T>(s: string, f: (ch: string) => T): Grid<T> {
    return new Grid(s.split("\n").map((line) => [...line].map(f)));
  }

  static filled<T>(height: number, width: number, fill: T): Grid<T> {
    return new Grid(Array.from({ length: height }, () => Array<T>(width).fill(fill)));
  }

  get height(): number {
    return this.cells.length;
  }

  get width(): number {
    return this.cells[0]?.length ?? 0;
  }

  inBounds([r, c]: Point): boolean {
    return r >= 0 && r < this.height && c >= 0 && c < this.width;
  }

  /** The value at `p`, or undefined when it's off the grid. */
  get([r, c]: Point): T | undefined {
    return this.cells[r]?.[c];
  }

  /** The value at `p`. Throws when it's off the grid. */
  at(p: Point): T {
    const v = this.get(p);
    if (v === undefined) throw new Error(`${key(p)} is off the grid`);
    return v;
  }

  set([r, c]: Point, v: T): void {
    const row = this.cells[r];
    if (!row || c < 0 || c >= row.length) throw new Error(`${r},${c} is off the grid`);
    row[c] = v;
  }

  /** Every [point, value] pair, row by row. */
  *entries(): Generator<[Point, T]> {
    for (const [r, row] of this.cells.entries()) {
      for (const [c, v] of row.entries()) yield [[r, c], v];
    }
  }

  find(match: (v: T) => boolean): Point | undefined {
    for (const [p, v] of this.entries()) if (match(v)) return p;
    return undefined;
  }

  neighbors4(p: Point): Point[] {
    return DIRS4.map((d) => add(p, d)).filter((q) => this.inBounds(q));
  }

  neighbors8(p: Point): Point[] {
    return DIRS8.map((d) => add(p, d)).filter((q) => this.inBounds(q));
  }

  clone(): Grid<T> {
    return new Grid(this.cells.map((row) => [...row]));
  }

  toString(): string {
    return this.cells.map((row) => row.join("")).join("\n");
  }
}
