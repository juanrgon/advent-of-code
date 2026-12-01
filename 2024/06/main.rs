use aoc::*;
use std::collections::HashSet;

/// Walk the guard. Returns the visited cells, or None if the guard loops.
fn walk(grid: &Grid<char>, start: Point) -> Option<HashSet<Point>> {
    let (mut pos, mut d) = (start, 0);
    let mut seen = HashSet::from([(pos, d)]);
    loop {
        let next = step(pos, DIRS4[d]);
        match grid.get(next) {
            None => return Some(seen.into_iter().map(|(p, _)| p).collect()),
            Some('#') => d = (d + 1) % 4,
            Some(_) => pos = next,
        }
        if !seen.insert((pos, d)) {
            return None;
        }
    }
}

fn part1(input: &Input) -> usize {
    let grid = input.grid();
    let start = grid.find(|&c| c == '^').unwrap();
    let visited = walk(&grid, start).unwrap();

    if grid.height <= 10 {
        // Debug output only shows up for the example (and the runner dims it)
        let mut shown = grid.clone();
        for &p in &visited {
            shown[p] = 'X';
        }
        print!("{shown}");
    }

    visited.len()
}

fn part2(input: &Input) -> usize {
    let mut grid = input.grid();
    let start = grid.find(|&c| c == '^').unwrap();

    // Only cells on the original path can change it
    let candidates = walk(&grid, start).unwrap();
    candidates
        .into_iter()
        .filter(|&p| p != start)
        .filter(|&p| {
            grid[p] = '#';
            let loops = walk(&grid, start).is_none();
            grid[p] = '.';
            loops
        })
        .count()
}

fn main() {
    aoc::run(part1, part2);
}
