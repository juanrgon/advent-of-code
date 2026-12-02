package main

import (
	"cmp"
	"slices"

	"github.com/juanrgon/advent-of-code/go/aoc"
)

type NumCount struct {
	number int
	count  int
}

func part1(in aoc.Input) int {
	// create a number -> counts hash
	// create a [(count, number)] counts list
	// sort, get the first 3, and multiply the numbers
	n2c := make(map[int]int)
	ints := in.Ints()
	for i := range ints {
		n2c[ints[i]] += 1
	}

	var countsList []NumCount
	for number, count := range n2c {
		countsList = append(countsList, NumCount{number, count})
	}

	slices.SortFunc(countsList, func(a, b NumCount) int {
		return cmp.Compare(b.count, a.count)
	})

	prod := 1
	for i := range 3 {
		prod *= countsList[i].number
	}

	return prod
}

func part2(in aoc.Input) int {
	// create a number -> counts hash
	// create a [(count, number)] counts list
	// sort, get the first 3, and multiply the numbers
	n2c := make(map[int]int)
	ints := in.Ints()
	for i := range ints {
		n2c[ints[i]] += 1
	}

	var countsList []NumCount
	for number, count := range n2c {
		countsList = append(countsList, NumCount{number, count})
	}

	slices.SortFunc(countsList, func(a, b NumCount) int {
		return cmp.Compare(a.count, b.count)
	})

	prod := 1
	for i := range 3 {
		prod *= countsList[i].number
	}

	return prod
}

func main() {
	aoc.Run(part1, part2)
}
