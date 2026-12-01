use std::fmt::{self, Display};
use std::ops::{Index, IndexMut};

/// `(row, col)`. Signed so that `step(p, d)` can walk off the edge and be checked.
pub type Point = (i64, i64);

/// Up, right, down, left (clockwise, so turning right is `(d + 1) % 4`).
pub const DIRS4: [Point; 4] = [(-1, 0), (0, 1), (1, 0), (0, -1)];

/// All eight neighbors, clockwise from up.
pub const DIRS8: [Point; 8] = [
    (-1, 0),
    (-1, 1),
    (0, 1),
    (1, 1),
    (1, 0),
    (1, -1),
    (0, -1),
    (-1, -1),
];

pub fn step(p: Point, d: Point) -> Point {
    (p.0 + d.0, p.1 + d.1)
}

/// A dense, rectangular grid indexed by `(row, col)`.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct Grid<T> {
    pub cells: Vec<T>,
    pub width: usize,
    pub height: usize,
}

impl<T> Grid<T> {
    pub fn parse(s: &str, mut f: impl FnMut(char) -> T) -> Self {
        let mut cells = Vec::new();
        let mut width = 0;
        let mut height = 0;
        for line in s.lines() {
            let before = cells.len();
            cells.extend(line.chars().map(&mut f));
            width = cells.len() - before;
            height += 1;
        }
        Grid { cells, width, height }
    }

    pub fn new(width: usize, height: usize, fill: T) -> Self
    where
        T: Clone,
    {
        Grid { cells: vec![fill; width * height], width, height }
    }

    pub fn in_bounds(&self, p: Point) -> bool {
        p.0 >= 0 && p.1 >= 0 && (p.0 as usize) < self.height && (p.1 as usize) < self.width
    }

    pub fn get(&self, p: Point) -> Option<&T> {
        self.in_bounds(p).then(|| &self.cells[self.offset(p)])
    }

    pub fn get_mut(&mut self, p: Point) -> Option<&mut T> {
        if self.in_bounds(p) {
            let i = self.offset(p);
            Some(&mut self.cells[i])
        } else {
            None
        }
    }

    pub fn points(&self) -> impl Iterator<Item = Point> + use<T> {
        let (w, h) = (self.width as i64, self.height as i64);
        (0..h).flat_map(move |r| (0..w).map(move |c| (r, c)))
    }

    /// Every `(point, value)` pair, row by row.
    pub fn iter(&self) -> impl Iterator<Item = (Point, &T)> {
        self.points().zip(self.cells.iter())
    }

    pub fn find(&self, mut pred: impl FnMut(&T) -> bool) -> Option<Point> {
        self.iter().find(|(_, v)| pred(v)).map(|(p, _)| p)
    }

    pub fn neighbors4(&self, p: Point) -> impl Iterator<Item = (Point, &T)> {
        self.neighbors(p, &DIRS4)
    }

    pub fn neighbors8(&self, p: Point) -> impl Iterator<Item = (Point, &T)> {
        self.neighbors(p, &DIRS8)
    }

    fn neighbors<'a>(&'a self, p: Point, dirs: &'static [Point]) -> impl Iterator<Item = (Point, &'a T)> {
        dirs.iter().filter_map(move |&d| {
            let q = step(p, d);
            self.get(q).map(|v| (q, v))
        })
    }

    pub fn rows(&self) -> impl Iterator<Item = &[T]> {
        self.cells.chunks(self.width.max(1))
    }

    pub fn map<U>(&self, f: impl FnMut(&T) -> U) -> Grid<U> {
        Grid { cells: self.cells.iter().map(f).collect(), width: self.width, height: self.height }
    }

    fn offset(&self, p: Point) -> usize {
        p.0 as usize * self.width + p.1 as usize
    }
}

impl<T> Index<Point> for Grid<T> {
    type Output = T;
    fn index(&self, p: Point) -> &T {
        self.get(p).unwrap_or_else(|| panic!("{p:?} is outside the grid"))
    }
}

impl<T> IndexMut<Point> for Grid<T> {
    fn index_mut(&mut self, p: Point) -> &mut T {
        self.get_mut(p).unwrap_or_else(|| panic!("{p:?} is outside the grid"))
    }
}

impl<T: Display> Display for Grid<T> {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        for row in self.rows() {
            for cell in row {
                write!(f, "{cell}")?;
            }
            writeln!(f)?;
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn neighbors() {
        let g = Grid::parse("ABC\nDEF\nGHI", |c| c);
        assert_eq!(g[(1, 1)], 'E');
        let n: String = g.neighbors4((0, 0)).map(|(_, &c)| c).collect();
        assert_eq!(n, "BD");
        assert_eq!(g.neighbors8((1, 1)).count(), 8);
        assert_eq!(g.find(|&c| c == 'H'), Some((2, 1)));
        assert_eq!(g.to_string(), "ABC\nDEF\nGHI\n");
    }
}
