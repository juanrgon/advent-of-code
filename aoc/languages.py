"""
Languages that solutions can be written in.

Every day's folder (YYYY/DD) is shared: one `input`, one `readme.md`, one `tests.toml`,
and one solution file per language. Compiled languages follow a tiny protocol so the
Python runner can drive them:

    <solution binary> <part> < input   ->   answer on the last line of stdout

The per-language helper libraries (rust/aoc, go/aoc, gleam/src/aoc.gleam) implement that.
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
    Gleam modules have to live in a project's src/, so the day's main.gleam is symlinked
    into gleam/src/ as a module named after the day, built, and run on the BEAM.

    Open the day through the symlink (gleam/src/y2024d06.gleam) to get the language
    server, since it only understands files inside a project.
    """

    name = "gleam"
    filename = "main.gleam"
    aliases = ("gl",)

    def build(self, day_dir: Path) -> list[str]:
        project = TOP / "gleam"
        module = self._link(day_dir)
        _check(["gleam", "build", "--no-print-progress"], cwd=project)

        # A panic still prints its message; just don't leave erl_crash.dump around.
        cmd = ["erl", "-noshell", "-env", "ERL_CRASH_DUMP_SECONDS", "0"]
        for ebin in sorted((project / "build" / "dev" / "erlang").glob("*/ebin")):
            cmd += ["-pa", str(ebin)]
        # The runner appends the part, which lands after -extra.
        return cmd + ["-eval", f"{module}:main(), halt().", "-extra"]

    def scaffold(self, day_dir: Path) -> None:
        self._link(day_dir)

    def _link(self, day_dir: Path) -> str:
        """Symlink the day's main.gleam into gleam/src/ and return the module name."""
        src = TOP / "gleam" / "src"
        module = _slug(day_dir)
        # Only link this day, so a half-finished other day can't break the build.
        for old in src.glob("y*d*.gleam"):
            old.unlink()
        target = os.path.relpath(self.solution_file(day_dir), src)
        (src / f"{module}.gleam").symlink_to(target)
        return module


LANGUAGES: list[Language] = [Python(), Rust(), Go(), Gleam()]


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
