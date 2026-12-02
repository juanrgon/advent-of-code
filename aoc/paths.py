from __future__ import annotations

from pathlib import Path

_this = Path(__file__)

AOC_PKG = _this.parent

TOP_LEVEL = AOC_PKG.parent


def day_dir_of(path: Path) -> Path | None:
    """
    The YYYY/DD folder that holds `path`, or None.

    Solution files can sit below the day folder (2024/06/src/main.gleam), so this walks
    up instead of assuming the file's parent is the day.
    """
    for p in [path, *path.parents]:
        if p.name.isdigit() and len(p.parent.name) == 4 and p.parent.name.isdigit():
            return p
    return None

