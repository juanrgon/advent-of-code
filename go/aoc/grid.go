package aoc

import (
	"fmt"
	"iter"
	"strings"
)

// Point is a (row, col) position. It doubles as a direction.
type Point struct{ R, C int }

func (p Point) Add(q Point) Point { return Point{p.R + q.R, p.C + q.C} }

// TurnRight rotates a direction 90° clockwise.
func (p Point) TurnRight() Point { return Point{p.C, -p.R} }

// TurnLeft rotates a direction 90° counter-clockwise.
func (p Point) TurnLeft() Point { return Point{-p.C, p.R} }

var (
	Up    = Point{-1, 0}
	Right = Point{0, 1}
	Down  = Point{1, 0}
	Left  = Point{0, -1}

	// Dirs4 is up, right, down, left (clockwise).
	Dirs4 = []Point{Up, Right, Down, Left}
	// Dirs8 is all eight neighbors, clockwise from up.
	Dirs8 = []Point{Up, {-1, 1}, Right, {1, 1}, Down, {1, -1}, Left, {-1, -1}}
)

// Grid is a dense, rectangular grid indexed by Point.
type Grid[T any] struct {
	Cells         [][]T
	Height, Width int
}

func ParseGrid[T any](s string, f func(byte) T) Grid[T] {
	lines := strings.Split(s, "\n")
	cells := make([][]T, len(lines))
	for r, line := range lines {
		cells[r] = make([]T, len(line))
		for c := range len(line) {
			cells[r][c] = f(line[c])
		}
	}
	return Grid[T]{Cells: cells, Height: len(lines), Width: len(lines[0])}
}

func NewGrid[T any](height, width int, fill T) Grid[T] {
	cells := make([][]T, height)
	for r := range cells {
		cells[r] = make([]T, width)
		for c := range cells[r] {
			cells[r][c] = fill
		}
	}
	return Grid[T]{Cells: cells, Height: height, Width: width}
}

func (g Grid[T]) InBounds(p Point) bool {
	return p.R >= 0 && p.C >= 0 && p.R < g.Height && p.C < g.Width
}

// At returns the value at p. It panics if p is out of bounds.
func (g Grid[T]) At(p Point) T { return g.Cells[p.R][p.C] }

// Get returns the value at p and whether p is in bounds.
func (g Grid[T]) Get(p Point) (T, bool) {
	if !g.InBounds(p) {
		var zero T
		return zero, false
	}
	return g.Cells[p.R][p.C], true
}

func (g Grid[T]) Set(p Point, v T) { g.Cells[p.R][p.C] = v }

// All iterates over every (point, value), row by row.
func (g Grid[T]) All() iter.Seq2[Point, T] {
	return func(yield func(Point, T) bool) {
		for r, row := range g.Cells {
			for c, v := range row {
				if !yield(Point{r, c}, v) {
					return
				}
			}
		}
	}
}

// Find returns the first point whose value matches.
func (g Grid[T]) Find(match func(T) bool) (Point, bool) {
	for p, v := range g.All() {
		if match(v) {
			return p, true
		}
	}
	return Point{}, false
}

// Neighbors4 returns the in-bounds up/right/down/left neighbors of p.
func (g Grid[T]) Neighbors4(p Point) []Point { return g.neighbors(p, Dirs4) }

// Neighbors8 returns the in-bounds neighbors of p, including diagonals.
func (g Grid[T]) Neighbors8(p Point) []Point { return g.neighbors(p, Dirs8) }

func (g Grid[T]) neighbors(p Point, dirs []Point) []Point {
	var out []Point
	for _, d := range dirs {
		if q := p.Add(d); g.InBounds(q) {
			out = append(out, q)
		}
	}
	return out
}

// Clone returns a deep copy.
func (g Grid[T]) Clone() Grid[T] {
	cells := make([][]T, len(g.Cells))
	for r, row := range g.Cells {
		cells[r] = append([]T(nil), row...)
	}
	return Grid[T]{Cells: cells, Height: g.Height, Width: g.Width}
}

func (g Grid[T]) String() string {
	var b strings.Builder
	for _, row := range g.Cells {
		for _, v := range row {
			if c, ok := any(v).(byte); ok {
				b.WriteByte(c)
			} else {
				fmt.Fprint(&b, v)
			}
		}
		b.WriteByte('\n')
	}
	return b.String()
}
