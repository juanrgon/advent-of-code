import functools
import sys
from collections.abc import Iterable
from typing import (
    Any,
    Callable,
    Iterable,
    ParamSpec,
    TypeVar,
)

import attr

P = ParamSpec("P")
T = TypeVar("T")

F = Callable[P, T]


def tests(cases: Iterable[tuple[str, int]], part: int | None = None) -> F:
    def decorator(fn: F) -> F:
        @functools.wraps(fn)
        def fn_override(*args: P.args, **kwargs: P.kwargs):

            try:
                _test_function(
                    fn=fn,
                    test_cases=[
                        TestCase(args=[i], kwargs=None, expected=e) for i, e in cases
                    ],
                )
            except TestFailure as failure:
                # A failed example is an expected outcome, not a crash, so skip the
                # traceback through the aoc decorators.
                label = f"Part {part}, example" if part else "Example"
                print(f"{label} {failure.number} failed", file=sys.stderr)
                print(f"  expected: {failure.expected}", file=sys.stderr)
                print(f"  got:      {failure.got}", file=sys.stderr)
                sys.exit(1)

            return fn(*args, **kwargs)

        return fn_override

    return decorator


@attr.define
class TestCase:
    args: list[Any] | None = None
    kwargs: dict[str, Any] | None = None
    expected: str | int | None = None


class TestFailure(Exception):
    def __init__(self, number: int, expected: Any, got: Any):
        super().__init__(f"Example {number} failed: expected {expected!r}, got {got!r}")
        self.number = number
        self.expected = expected
        self.got = got


def _test_function(fn, test_cases: list[TestCase]):
    for i, test_case in enumerate(test_cases, start=1):
        solution = fn(*(test_case.args or []), **(test_case.kwargs or {}))

        expected = test_case.expected

        # Check `is not None`, not truthiness, so an expected answer of 0 is tested.
        if expected is not None and solution != expected:
            raise TestFailure(number=i, expected=expected, got=solution)
