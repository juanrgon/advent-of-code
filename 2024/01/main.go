package main

import (
	"slices"

	"github.com/juanrgon/advent-of-code/go/aoc"
)

func columns(in aoc.Input) (left, right []int) {
	for _, line := range in.Lines() {
		n := aoc.Ints(line)
		left, right = append(left, n[0]), append(right, n[1])
	}
	return
}

func part1(in aoc.Input) int {
	left, right := columns(in)
	slices.Sort(left)
	slices.Sort(right)
	total := 0
	for i := range left {
		total += aoc.Abs(left[i] - right[i])
	}
	return total
}

func part2(in aoc.Input) int {
	left, right := columns(in)
	counts := aoc.Counter(right)
	total := 0
	for _, l := range left {
		total += l * counts[l]
	}
	return total
}

func main() {
	aoc.Run(part1, part2)
}
