"""
Languages that solutions can be written in.

Every day's folder (YYYY/DD) is shared: one `input`, one `readme.md`, one `tests.toml`,
and one solution file per language. Compiled languages follow a tiny protocol so the
Python runner can drive them:

    <solution binary> <part> < input   ->   answer on the last line of stdout

The per-language helper libraries (rust/aoc, go/aoc, gleam/src/aoc.gleam, ts/aoc.ts)
implement that.
"""

from __future__ import annotations

import os
import subprocess
from pathlib import Path

import click

import aoc.paths

TOP = aoc.paths.TOP_LEVEL
BUILD_DIR = TOP / ".build"


class Language:
    name: str
    filename: str
    aliases: tuple[str, ...] = ()

    def build(self, day_dir: Path) -> list[str]:
        """Compile the solution and return the command that runs it."""
        raise NotImplementedError

    def scaffold(self, day_dir: Path) -> None:
        """Hook for build-system bookkeeping after `aoc new` creates the file."""

    def solution_file(self, day_dir: Path) -> Path:
        return day_dir / self.filename


class Python(Language):
    name = "python"
    filename = "main.py"
    aliases = ("py",)

    def build(self, day_dir: Path) -> list[str]:
        raise NotImplementedError("python solutions run through @aoc.solution")


class Rust(Language):
    name = "rust"
    filename = "main.rs"
    aliases = ("rs",)

    def build(self, day_dir: Path) -> list[str]:
        self.scaffold(day_dir)  # in case main.rs was created by hand
        bin_name = _slug(day_dir)
        _check(["cargo", "build", "--release", "--quiet", "--bin", bin_name])
        return [str(TOP / "target" / "release" / bin_name)]

    def scaffold(self, day_dir: Path) -> None:
        cargo_toml = TOP / "Cargo.toml"
        bin_name = _slug(day_dir)
        text = cargo_toml.read_text()
        if f'name = "{bin_name}"' in text:
            return
        rel = self.solution_file(day_dir).relative_to(TOP).as_posix()
        cargo_toml.write_text(
            text.rstrip("\n") + f'\n\n[[bin]]\nname = "{bin_name}"\npath = "{rel}"\n'
        )


class Go(Language):
    name = "go"
    filename = "main.go"
    aliases = ("golang",)

    def build(self, day_dir: Path) -> list[str]:
        out = BUILD_DIR / "go" / _slug(day_dir)
        pkg = "./" + day_dir.relative_to(TOP).as_posix()
        _check(["go", "build", "-o", str(out), pkg])
        return [str(out)]


class Gleam(Language):
    """
    Each Gleam day is its own small Gleam project: YYYY/DD/gleam.toml, with the
    solution in YYYY/DD/src/main.gleam. The helpers in gleam/ are a path dependency.

    The language server only works on files that really sit in a project's src/
    (it doesn't follow symlinks), which is why the file isn't at YYYY/DD/main.gleam.
    """

    name = "gleam"
    filename = "main.gleam"
    aliases = ("gl",)

    def solution_file(self, day_dir: Path) -> Path:
        return day_dir / "src" / self.filename

    def build(self, day_dir: Path) -> list[str]:
        self.scaffold(day_dir)  # in case main.gleam was created by hand
        _check(["gleam", "build", "--no-print-progress"], cwd=day_dir)

        # A panic still prints its message; just don't leave erl_crash.dump around.
        cmd = ["erl", "-noshell", "-env", "ERL_CRASH_DUMP_SECONDS", "0"]
        for ebin in sorted((day_dir / "build" / "dev" / "erlang").glob("*/ebin")):
            cmd += ["-pa", str(ebin)]
        # The runner appends the part, which lands after -extra.
        return cmd + ["-eval", "main:main(), halt().", "-extra"]

    def scaffold(self, day_dir: Path) -> None:
        gleam_toml = day_dir / "gleam.toml"
        if gleam_toml.exists():
            return
        helpers = os.path.relpath(TOP / "gleam", day_dir)
        gleam_toml.write_text(
            f'name = "{_slug(day_dir)}"\n'
            'version = "1.0.0"\n'
            'target = "erlang"\n'
            "\n"
            "[dependencies]\n"
            'gleam_stdlib = ">= 0.44.0 and < 2.0.0"\n'
            f'aoc = {{ path = "{helpers}" }}\n'
        )


class TypeScript(Language):
    """
    Bun runs main.ts directly, with no build step. The root tsconfig.json maps
    `import ... from "aoc"` to ts/aoc.ts, and Bun follows the same mapping.
    """

    name = "typescript"
    filename = "main.ts"
    aliases = ("ts", "bun")

    def build(self, day_dir: Path) -> list[str]:
        return ["bun", str(self.solution_file(day_dir))]


LANGUAGES: list[Language] = [Python(), Rust(), Go(), Gleam(), TypeScript()]


def get(name: str | None) -> Language:
    name = (name or os.environ.get("AOC_LANG") or "python").lower()
    for lang in LANGUAGES:
        if name == lang.name or name in lang.aliases:
            return lang
    names = ", ".join(lang.name for lang in LANGUAGES)
    raise click.BadParameter(f"Unknown language {name!r}. Choose from: {names}")


def _slug(day_dir: Path) -> str:
    return f"y{day_dir.parent.name}d{day_dir.name.zfill(2)}"


def _check(cmd: list[str], cwd: Path = TOP) -> None:
    # Compiler output streams straight to the terminal.
    if subprocess.run(cmd, cwd=cwd).returncode != 0:
        raise click.ClickException(f"Build failed: {' '.join(cmd)}")
