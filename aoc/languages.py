"""
Languages that solutions can be written in.

Every day's folder (YYYY/DD) is shared: one `input`, one `readme.md`, one `tests.toml`,
and one solution file per language. Compiled languages follow a tiny protocol so the
Python runner can drive them:

    <solution binary> <part> < input   ->   answer on the last line of stdout

The per-language helper libraries (rust/aoc, go/aoc, haskell/AOC.hs) implement that.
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


class Haskell(Language):
    name = "haskell"
    filename = "Main.hs"
    aliases = ("hs",)

    def build(self, day_dir: Path) -> list[str]:
        out_dir = BUILD_DIR / "haskell" / _slug(day_dir)
        out_dir.mkdir(parents=True, exist_ok=True)
        exe = out_dir / "main"
        _check(
            [
                "ghc",
                "-O2",
                "-v0",
                f"-i{TOP / 'haskell'}",
                "-outputdir",
                str(out_dir),
                "-o",
                str(exe),
                str(self.solution_file(day_dir)),
            ]
        )
        return [str(exe)]


LANGUAGES: list[Language] = [Python(), Rust(), Go(), Haskell()]


def get(name: str | None) -> Language:
    name = (name or os.environ.get("AOC_LANG") or "python").lower()
    for lang in LANGUAGES:
        if name == lang.name or name in lang.aliases:
            return lang
    names = ", ".join(lang.name for lang in LANGUAGES)
    raise click.BadParameter(f"Unknown language {name!r}. Choose from: {names}")


def _slug(day_dir: Path) -> str:
    return f"y{day_dir.parent.name}d{day_dir.name.zfill(2)}"


def _check(cmd: list[str]) -> None:
    # Compiler output streams straight to the terminal.
    if subprocess.run(cmd, cwd=TOP).returncode != 0:
        raise click.ClickException(f"Build failed: {' '.join(cmd)}")
