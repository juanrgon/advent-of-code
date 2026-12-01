"""
Accepted answers, so re-solving a finished puzzle (e.g. porting it to another language)
can be checked against what adventofcode.com already accepted.

Answers are read off the puzzle page ("Your puzzle answer was ...") and cached in
.answers.yaml at the top of the repo.
"""

from __future__ import annotations

import html
import re
from functools import cache
from pathlib import Path

import yaml

import aoc.api
import aoc.paths

Answers = dict[int, dict[int, dict[int, str]]]


def known(year: int, day: int, part: int) -> str | None:
    """Return the accepted answer for a puzzle, fetching it from the site if needed."""
    answers = _load()
    if part not in answers.get(year, {}).get(day, {}):
        try:
            page = aoc.api.get(f"https://adventofcode.com/{year}/day/{day}").text
        except Exception:
            return None
        found = re.findall(r"Your puzzle answer was <code>(.*?)</code>", page)
        for i, answer in enumerate(found, start=1):
            answers.setdefault(year, {}).setdefault(day, {})[i] = html.unescape(answer)
        _save(answers)
    return answers.get(year, {}).get(day, {}).get(part)


def record(year: int, day: int, part: int, answer) -> None:
    answers = _load()
    answers.setdefault(year, {}).setdefault(day, {})[part] = str(answer)
    _save(answers)


def _load() -> Answers:
    if not _file().exists():
        return {}
    return yaml.safe_load(_file().read_text()) or {}


def _save(answers: Answers) -> None:
    _file().write_text(yaml.safe_dump(answers, default_flow_style=False))


@cache
def _file() -> Path:
    return aoc.paths.TOP_LEVEL / ".answers.yaml"
