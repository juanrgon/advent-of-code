from __future__ import annotations

import os
import subprocess
import sys
import time
from pathlib import Path

import click
import terminology

import aoc.languages
import aoc.paths


@click.command()
@click.option("-y", "--year", type=str, help="Defaults to the current AOC year.")
@click.option("-d", "--day", type=str, help="Defaults to the latest day with a solution.")
@click.option(
    "-l", "--lang", type=str, help="python, rust, go, gleam or typescript. Defaults to $AOC_LANG."
)
@click.option("-p", "--part", type=click.Choice(["1", "2"]), help="Only run one part.")
@click.option("--no-submit", is_flag=True, help="Don't submit answers.")
@click.option("--tests-only", is_flag=True, help="Only run the tests in tests.toml.")
def run(year, day, lang, part, no_submit, tests_only):
    """Build and run a solution in any supported language.

    Runs the examples in tests.toml first, then the real input, then submits the
    answer (or, if the puzzle is already solved, checks it against the answer
    adventofcode.com accepted).
    """
    language = aoc.languages.get(lang)
    day_dir = _resolve_day_dir(year, day, language)
    solution_file = language.solution_file(day_dir)
    label = f"{day_dir.parent.name} day {int(day_dir.name)} ({language.name})"

    if not solution_file.exists():
        raise click.ClickException(
            f"No {language.name} solution at {solution_file.relative_to(aoc.paths.TOP_LEVEL)}. "
            f"Create one with: aoc new -y {day_dir.parent.name} -d {int(day_dir.name)} "
            f"-l {language.name}"
        )

    if language.name == "python":
        # Python solutions drive themselves through @aoc.solution.
        sys.exit(subprocess.run([sys.executable, str(solution_file)], cwd=day_dir).returncode)

    print(terminology.in_cyan(f"Building {label}..."))
    cmd = language.build(day_dir)

    from aoc.get_input import _get_input  # downloads prompt + input if needed
    from aoc.solution import load_tests

    puzzle_input = None if tests_only else _get_input(str(solution_file))

    for p in [int(part)] if part else [1, 2]:
        cases = []
        test_file = day_dir / "tests.toml"
        if test_file.exists():
            # Skip the untouched template placeholder.
            cases = [(i, e) for i, e in load_tests(test_file, p) if i.strip()]

        for n, (test_input, expected) in enumerate(cases):
            answer, _ = _execute(cmd, p, test_input)
            if answer == str(expected):
                print(terminology.in_green(f"Part {p} test {n} passed: {answer}"))
            else:
                print(terminology.in_red(f"Part {p} test {n} failed: expected {expected}, got {answer}"))
                sys.exit(1)

        if tests_only:
            continue

        answer, elapsed = _execute(cmd, p, puzzle_input)
        print(f"Part {p}: {terminology.in_yellow(answer)}  ({elapsed * 1000:.1f} ms)")

        if not no_submit:
            from aoc.submit import _submit

            _submit(script_filename=str(solution_file), part=p, solution=answer)


def _execute(cmd: list[str], part: int, text: str) -> tuple[str, float]:
    start = time.perf_counter()
    # stderr is inherited so panics/eprintln/Debug.Trace show up live.
    proc = subprocess.run(cmd + [str(part)], input=text, stdout=subprocess.PIPE, text=True)
    elapsed = time.perf_counter() - start

    lines = [line for line in proc.stdout.splitlines() if line.strip()]
    for line in lines[:-1]:  # debug output from the solution
        print(terminology.in_white(f"  │ {line}"))

    if proc.returncode != 0:
        raise click.ClickException(f"Solution exited with status {proc.returncode}")
    if not lines:
        raise click.ClickException("Solution printed nothing")
    return lines[-1].strip(), elapsed


def _resolve_day_dir(year: str | None, day: str | None, language) -> Path:
    top = aoc.paths.TOP_LEVEL

    # Inside a day folder (or below it, like a Gleam day's src/)? Use it.
    here = aoc.paths.day_dir_of(Path(os.getcwd()).resolve())
    if not year and not day and here and here.parent.parent == top.resolve():
        return here

    from aoc.cli.commands.new import _get_year

    year = year or str(_get_year())
    if day:
        return top / year / day.zfill(2)

    days = sorted(
        (p for p in (top / year).glob("*") if p.name.isdigit() and language.solution_file(p).exists()),
        key=lambda p: int(p.name),
    )
    if not days:
        raise click.ClickException(f"No {language.name} solutions for {year}. Pass --day.")
    return days[-1]
