# Advent of Code Solutions

## ⚠️ BTW, ALL OF THIS CODE IS HACKY AND NOT HOW I CODE PROFESSIONALLY ⚠️

https://adventofcode.com/

Advent of Code is an Advent calendar of small programming puzzles for a variety of skill sets and skill levels that can be solved in any programming language you like. People use them as a speed contest, interview prep, company training, university coursework, practice problems, or to challenge each other.

You don't need a computer science background to participate - just a little programming knowledge and some problem solving skills will get you pretty far. Nor do you need a fancy computer; every problem has a solution that completes in at most 15 seconds on ten-year-old hardware.

This repo holds my solutions.

## Languages

Solutions can be written in Python, Rust, Go, Gleam, or TypeScript. Every day's folder is shared,
so the input, the prompt, and the examples in `tests.toml` are reused by every language:

```
2024/06/
├── input        # downloaded once
├── readme.md    # the prompt
├── tests.toml   # examples, checked before the real input
├── main.py
├── main.rs
├── main.go
├── main.ts
├── gleam.toml   # each Gleam day is its own small Gleam project
└── src/
    └── main.gleam
```

```sh
uv tool install -e .
bun install                          # TypeScript types (@types/bun) and tsc

aoc new -l rust                      # scaffold the next day (or the next un-ported day)
aoc run -l rust                      # build, run tests.toml, run the input, submit
aoc run -y 2024 -d 6 -l gleam -p 2 --no-submit
export AOC_LANG=go                   # default language for new/run
```

Settings can also go in a `.env` file at the top of the repo (gitignored). Variables
already set in your shell win over the file.

```sh
# .env
ADVENT_OF_CODE_COOKIE=<session cookie from adventofcode.com>
AOC_LANG=gleam
AOC_YEAR=2026
```

`aoc run` works out the year/day from the folder you're in, or uses the latest day that
has a solution in that language. If a puzzle is already solved (say you're porting
an old Python solution to Rust), it checks your answer against the one adventofcode.com
accepted instead of submitting.

| Language | Helpers | Toolchain |
| --- | --- | --- |
| Python | `aoc/` | `@aoc.solution` decorators (unchanged) |
| Rust | `rust/aoc` | cargo. Each day is a `[[bin]]` in the root `Cargo.toml` (added by `aoc new`) |
| Go | `go/aoc` | `go build` against the root `go.mod` |
| Gleam | `gleam/src/aoc.gleam` | `brew install gleam` (pulls in Erlang). Each day is its own Gleam project (`gleam.toml` next to `src/main.gleam`, made by `aoc new`) with `gleam/` as a path dependency, run on the BEAM. The file lives in `src/` because the Gleam language server only works on files in a project's `src/`. Only `gleam_stdlib` |
| TypeScript | `ts/aoc.ts` | `brew install oven-sh/bun/bun`, then `bun install`. Bun runs `main.ts` directly, with no build step. The root `tsconfig.json` (from the [Total TypeScript cheat sheet](https://www.totaltypescript.com/tsconfig-cheat-sheet)) maps `import ... from "aoc"` to `ts/aoc.ts`. Type check with `./node_modules/.bin/tsc` |

Compiled solutions follow one rule: `solution <part> < input` prints the answer on the
last line of stdout. Anything printed before that shows up as dimmed debug output.
Run a solution with no part argument to print both parts.
