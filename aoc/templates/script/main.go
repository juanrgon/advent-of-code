package main

import "github.com/juanrgon/advent-of-code/go/aoc"

func part1(in aoc.Input) int {
	return len(in.Lines())
}

func part2(in aoc.Input) int {
	return len(in.Ints())
}

func main() {
	aoc.Run(part1, part2)
}
