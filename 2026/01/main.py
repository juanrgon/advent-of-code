import aoc
from collections import defaultdict


@aoc.solution(1)
def part_1(
    raw: aoc.String,
    ints: aoc.Integers,
    strs: list[aoc.String],
    paragraphs: list[aoc.Paragraph],
):
    # create a number -> counts hash
    # create a [(count, number)] counts list
    # sort, get the first 3, and multiply the numbers

    n2c: defaultdict[int, int] = defaultdict(int)
    for i in ints:
        n2c[i] += 1

    counts_list = []
    for number, count in n2c.items():
        counts_list.append((count, number))

    counts_list.sort(reverse=True)

    prod = 1
    for _, number in counts_list[:3]:
        prod *= number

    return prod


@aoc.solution(2)
def part_2(
    raw: aoc.String,
    ints: aoc.Integers,
    strs: list[aoc.String],
    paragraphs: list[aoc.Paragraph],
):
    n2c: defaultdict[int, int] = defaultdict(int)
    for i in ints:
        n2c[i] += 1

    counts_list = []
    for number, count in n2c.items():
        counts_list.append((count, number))

    counts_list.sort()

    prod = 1
    for _, number in counts_list[:3]:
        prod *= number

    return prod


if __name__ == "__main__":
    print("Part 1:", part_1(__file__))
    print("Part 2:", part_2(__file__))
