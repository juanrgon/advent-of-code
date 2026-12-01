// Package aoc has helpers for Advent of Code solutions in Go. It mirrors the Python
// aoc package.
//
// A solution is a main package that reads the puzzle input on stdin and is called
// with the part ("1" or "2") as its only argument. The answer is printed as the last
// line of stdout, so debug prints are fine. `aoc run -l go` handles all of that.
//
//	func part1(in aoc.Input) any { return aoc.Sum(in.Ints()) }
//	func part2(in aoc.Input) any { return len(in.Lines()) }
//	func main() { aoc.Run(part1, part2) }
package aoc

import (
	"cmp"
	"fmt"
	"io"
	"os"
	"regexp"
	"strconv"
	"strings"
	"time"
)

// Input is the puzzle input, with leading blank lines and trailing whitespace removed.
type Input struct {
	Raw string
}

func NewInput(text string) Input {
	return Input{Raw: clean(text)}
}

// Lines returns every line of the input.
func (in Input) Lines() []string {
	return strings.Split(in.Raw, "\n")
}

// Ints returns every integer in the input, including negatives.
func (in Input) Ints() []int {
	return Ints(in.Raw)
}

// Paragraphs returns blank-line-separated blocks, each split into lines.
func (in Input) Paragraphs() [][]string {
	var out [][]string
	for _, p := range strings.Split(in.Raw, "\n\n") {
		out = append(out, strings.Split(p, "\n"))
	}
	return out
}

// Grid returns the input as a grid of bytes.
func (in Input) Grid() Grid[byte] {
	return ParseGrid(in.Raw, func(b byte) byte { return b })
}

// DigitGrid returns the input as a grid of digits.
func (in Input) DigitGrid() Grid[int] {
	return ParseGrid(in.Raw, func(b byte) int { return int(b - '0') })
}

var intRe = regexp.MustCompile(`-?\d+`)

// Ints returns every integer in s, including negatives.
func Ints(s string) []int {
	matches := intRe.FindAllString(s, -1)
	out := make([]int, len(matches))
	for i, m := range matches {
		out[i] = Atoi(m)
	}
	return out
}

// Atoi is strconv.Atoi that panics instead of returning an error.
func Atoi(s string) int {
	n, err := strconv.Atoi(strings.TrimSpace(s))
	if err != nil {
		panic(err)
	}
	return n
}

func clean(text string) string {
	// Drop leading blank lines, but keep indentation on the first real line.
	for {
		i := strings.IndexByte(text, '\n')
		if i < 0 || strings.TrimSpace(text[:i]) != "" {
			break
		}
		text = text[i+1:]
	}
	return strings.TrimRight(text, " \t\r\n")
}

// Run is the entry point for a solution.
//
// `solution 1 < input` prints part 1, `solution 2 < input` prints part 2, and
// `solution < input` prints both with labels and timings.
func Run[A, B any](part1 func(Input) A, part2 func(Input) B) {
	text, err := io.ReadAll(os.Stdin)
	if err != nil {
		panic(err)
	}
	in := NewInput(string(text))

	part := ""
	if len(os.Args) > 1 {
		part = os.Args[1]
	}

	switch part {
	case "1":
		fmt.Println(part1(in))
	case "2":
		fmt.Println(part2(in))
	case "":
		t := time.Now()
		fmt.Printf("Part 1: %v (%v)\n", part1(in), time.Since(t))
		t = time.Now()
		fmt.Printf("Part 2: %v (%v)\n", part2(in), time.Since(t))
	default:
		panic(fmt.Sprintf("unknown part %q, expected 1 or 2", part))
	}
}

// ---- Slice helpers (like Python's aoc.Integers) ----

type Number interface {
	~int | ~int8 | ~int16 | ~int32 | ~int64 | ~uint | ~uint8 | ~uint16 | ~uint32 | ~uint64 | ~float32 | ~float64
}

func Sum[T Number](xs []T) T {
	var s T
	for _, x := range xs {
		s += x
	}
	return s
}

func Product[T Number](xs []T) T {
	p := T(1)
	for _, x := range xs {
		p *= x
	}
	return p
}

func Max[T cmp.Ordered](xs []T) T {
	m := xs[0]
	for _, x := range xs[1:] {
		m = max(m, x)
	}
	return m
}

func Min[T cmp.Ordered](xs []T) T {
	m := xs[0]
	for _, x := range xs[1:] {
		m = min(m, x)
	}
	return m
}

func Abs[T Number](x T) T {
	if x < 0 {
		return -x
	}
	return x
}

func Map[T, U any](xs []T, f func(T) U) []U {
	out := make([]U, len(xs))
	for i, x := range xs {
		out[i] = f(x)
	}
	return out
}

func Filter[T any](xs []T, keep func(T) bool) []T {
	var out []T
	for _, x := range xs {
		if keep(x) {
			out = append(out, x)
		}
	}
	return out
}

// Counter counts occurrences of each element, like Python's collections.Counter.
func Counter[T comparable](xs []T) map[T]int {
	c := make(map[T]int, len(xs))
	for _, x := range xs {
		c[x]++
	}
	return c
}
