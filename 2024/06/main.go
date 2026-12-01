package main

import (
	"fmt"

	"github.com/juanrgon/advent-of-code/go/aoc"
)

type state struct{ pos, dir aoc.Point }

// walk returns the visited cells, or nil if the guard loops.
func walk(g aoc.Grid[byte], start aoc.Point) map[aoc.Point]bool {
	pos, dir := start, aoc.Up
	seen := map[state]bool{{pos, dir}: true}
	for {
		next := pos.Add(dir)
		c, ok := g.Get(next)
		switch {
		case !ok:
			visited := map[aoc.Point]bool{}
			for s := range seen {
				visited[s.pos] = true
			}
			return visited
		case c == '#':
			dir = dir.TurnRight()
		default:
			pos = next
		}
		if seen[state{pos, dir}] {
			return nil
		}
		seen[state{pos, dir}] = true
	}
}

func part1(in aoc.Input) int {
	g := in.Grid()
	start, _ := g.Find(func(c byte) bool { return c == '^' })
	visited := walk(g, start)

	if g.Height <= 10 { // debug output for the example only
		shown := g.Clone()
		for p := range visited {
			shown.Set(p, 'X')
		}
		fmt.Print(shown)
	}

	return len(visited)
}

func part2(in aoc.Input) int {
	g := in.Grid()
	start, _ := g.Find(func(c byte) bool { return c == '^' })

	loops := 0
	for p := range walk(g, start) { // only cells on the original path matter
		if p == start {
			continue
		}
		g.Set(p, '#')
		if walk(g, start) == nil {
			loops++
		}
		g.Set(p, '.')
	}
	return loops
}

func main() {
	aoc.Run(part1, part2)
}
