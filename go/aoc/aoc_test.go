package aoc

import (
	"reflect"
	"testing"
)

func TestInts(t *testing.T) {
	got := Ints("x=-3, y=14 a-b 7-2")
	want := []int{-3, 14, 7, -2}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("got %v, want %v", got, want)
	}
}

func TestClean(t *testing.T) {
	if got := NewInput("\n\n  a\nb\n\n").Raw; got != "  a\nb" {
		t.Fatalf("got %q", got)
	}
}

func TestGrid(t *testing.T) {
	g := NewInput("ABC\nDEF\nGHI").Grid()
	if g.At(Point{1, 1}) != 'E' {
		t.Fatal("bad index")
	}
	if n := g.Neighbors4(Point{0, 0}); len(n) != 2 {
		t.Fatalf("got %v", n)
	}
	if p, _ := g.Find(func(b byte) bool { return b == 'H' }); p != (Point{2, 1}) {
		t.Fatalf("got %v", p)
	}
	if g.String() != "ABC\nDEF\nGHI\n" {
		t.Fatalf("got %q", g.String())
	}
	if Up.TurnRight() != Right || Left.TurnRight() != Up || Up.TurnLeft() != Left {
		t.Fatal("bad turn")
	}
}
