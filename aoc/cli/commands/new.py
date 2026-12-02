import click
import pendulum
import subprocess
import os
from pathlib import Path
import aoc.languages
import aoc.paths


@click.command()
@click.option("-y", "--year", type=str)
@click.option("-d", "--day", type=str)
@click.option(
    "-l", "--lang", type=str, help="python, rust, go, gleam or typescript. Defaults to $AOC_LANG."
)
def new(year: str, day: str, lang: str):
    """Create new script for AOC"""

    language = aoc.languages.get(lang)

    if not year:
        year = click.prompt(f"Year", default=_get_year())

    if not day:
        day = click.prompt(f"Day", default=_get_day(year, language))

    # Create the script
    script_file = _new_script(year=year, day=day, language=language)
    day_dir = aoc.paths.TOP_LEVEL / str(year) / day.zfill(2)
    language.scaffold(day_dir)
    print(f"Created script {script_file}!")

    # Create the test file. It's shared by every language, so don't clobber it.
    test_file = day_dir / "tests.toml"
    if not test_file.exists():
        test_file.write_text(
            (aoc.paths.AOC_PKG / "templates" / "script" / test_file.name).read_text()
        )

    if "EDITOR" in os.environ:
        subprocess.Popen(
            f"$EDITOR {script_file}",
            shell=True,
        )


def _get_year() -> int:
    east = "US/Eastern"

    now = pendulum.now(tz=east)

    if now.month == 12:
        if now.hour == 23:
            # if it's right before 12AM in December, use tomorrow as the default date
            # because it's almost AOC time
            return pendulum.tomorrow(east).year
        elif now.hour == 0:
            # if it's after 12AM in December, use yestrday as the default date because
            # you probably want to do yesteray's date
            return pendulum.today(east).year

    return int(os.environ.get("AOC_YEAR", 0)) or now.year


def _get_day(year: str, language: aoc.languages.Language) -> str:
    """
    The first day this year without a solution in `language` (so porting a year to a
    new language walks through it in order), otherwise the day after the latest one.
    """
    year_dir = aoc.paths.TOP_LEVEL / str(year)

    days = sorted(int(p.name) for p in year_dir.glob("*") if p.name.isdigit())
    if not days:
        return "1"

    for d in days:
        if not language.solution_file(year_dir / str(d).zfill(2)).exists():
            return str(d)

    return str(days[-1] + 1)


def _new_script(
    year: str, day: str, language: aoc.languages.Language, overwrite: bool = False
) -> Path:
    day = day.zfill(2)

    script_dir = aoc.paths.TOP_LEVEL / str(year) / day
    script = language.solution_file(script_dir)

    if script.exists() and not overwrite:
        if pendulum.now() < pendulum.datetime(year=int(year), month=12, day=int(day)):
            print("Allow override of solution file, because script date in the future")
        else:
            raise RuntimeError(f"{language.name} script already exists for {year}-{day}!!!")

    script.parent.mkdir(parents=True, exist_ok=True)

    script.write_text(
        (aoc.paths.AOC_PKG / "templates" / "script" / script.name).read_text()
    )

    return script
