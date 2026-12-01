{-# LANGUAGE FlexibleInstances #-}

-- | Helpers for Advent of Code solutions in Haskell. Mirrors the Python aoc package.
--
-- A solution is a program that reads the puzzle input on stdin and is called with
-- the part ("1" or "2") as its only argument. The answer is printed as the last line
-- of stdout. @aoc run -l haskell@ handles all of that.
--
-- Only GHC boot packages are used (base, containers, parsec, text, mtl, ...), so no
-- cabal project is needed: solutions are compiled straight with ghc.
--
-- > import AOC
-- >
-- > part1 :: String -> Int
-- > part1 = sum . ints
-- >
-- > part2 :: String -> Int
-- > part2 = length . lines
-- >
-- > main :: IO ()
-- > main = aoc part1 part2
module AOC
  ( -- * Running
    aoc
  , Answer (..)
    -- * Parsing
  , ints
  , paragraphs
  , splitOn
  , trim
    -- * Grids
  , Point
  , Grid
  , parseGrid
  , parseGridWith
  , dirs4
  , dirs8
  , (.+)
  , turnRight
  , turnLeft
  , neighbors4
  , neighbors8
  , findPoint
  , showGrid
    -- * Misc
  , counter
  , count
  ) where

import Data.Char (isDigit, isSpace)
import Data.List (dropWhileEnd, find, intercalate, isPrefixOf)
import qualified Data.Map.Strict as M
import System.Environment (getArgs)

-- | Anything that can be printed as an answer. Strings print without quotes.
class Answer a where
  render :: a -> String

instance Answer Int where render = show
instance Answer Integer where render = show
instance Answer Double where render = show
instance Answer [Char] where render = id

-- | Entry point for a solution.
--
-- @solution 1 < input@ prints part 1, @solution 2 < input@ prints part 2, and
-- @solution < input@ prints both with labels.
aoc :: (Answer a, Answer b) => (String -> a) -> (String -> b) -> IO ()
aoc part1 part2 = do
  args <- getArgs
  input <- trim <$> getContents
  case args of
    ["1"] -> putStrLn (render (part1 input))
    ["2"] -> putStrLn (render (part2 input))
    [] -> do
      putStrLn ("Part 1: " ++ render (part1 input))
      putStrLn ("Part 2: " ++ render (part2 input))
    _ -> error ("expected 1 or 2, got " ++ show args)

-- | Drop leading blank lines (keeping indentation on the first real line) and
-- trailing whitespace.
trim :: String -> String
trim = intercalate "\n" . dropWhile (all isSpace) . lines . dropWhileEnd isSpace

-- | Every integer in the string, including negatives.
ints :: (Read a, Num a) => String -> [a]
ints [] = []
ints ('-' : c : rest)
  | isDigit c = let (ds, rest') = span isDigit (c : rest) in negate (read ds) : ints rest'
ints s@(c : rest)
  | isDigit c = let (ds, rest') = span isDigit s in read ds : ints rest'
  | otherwise = ints rest

-- | Blank-line-separated blocks, each split into lines.
paragraphs :: String -> [[String]]
paragraphs = map lines . splitOn "\n\n"

-- | Split a list on a separator, like Python's str.split(sep).
splitOn :: Eq a => [a] -> [a] -> [[a]]
splitOn sep = go []
  where
    go acc [] = [reverse acc]
    go acc s@(x : xs)
      | sep `isPrefixOf` s = reverse acc : go [] (drop (length sep) s)
      | otherwise = go (x : acc) xs

-- | (row, col)
type Point = (Int, Int)

type Grid a = M.Map Point a

parseGrid :: String -> Grid Char
parseGrid = parseGridWith id

parseGridWith :: (Char -> a) -> String -> Grid a
parseGridWith f s =
  M.fromList [((r, c), f ch) | (r, line) <- zip [0 ..] (lines s), (c, ch) <- zip [0 ..] line]

-- | Up, right, down, left (clockwise).
dirs4 :: [Point]
dirs4 = [(-1, 0), (0, 1), (1, 0), (0, -1)]

-- | All eight neighbors, clockwise from up.
dirs8 :: [Point]
dirs8 = [(-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1)]

(.+) :: Point -> Point -> Point
(a, b) .+ (c, d) = (a + c, b + d)
infixl 6 .+

turnRight, turnLeft :: Point -> Point
turnRight (r, c) = (c, -r)
turnLeft (r, c) = (-c, r)

-- | In-bounds up/right/down/left neighbors with their values.
neighbors4 :: Grid a -> Point -> [(Point, a)]
neighbors4 g p = [(q, v) | d <- dirs4, let q = p .+ d, Just v <- [M.lookup q g]]

-- | In-bounds neighbors including diagonals, with their values.
neighbors8 :: Grid a -> Point -> [(Point, a)]
neighbors8 g p = [(q, v) | d <- dirs8, let q = p .+ d, Just v <- [M.lookup q g]]

findPoint :: (a -> Bool) -> Grid a -> Maybe Point
findPoint f = fmap fst . find (f . snd) . M.toList

showGrid :: Grid Char -> String
showGrid g =
  unlines [[M.findWithDefault ' ' (r, c) g | c <- [0 .. maxC]] | r <- [0 .. maxR]]
  where
    (maxR, maxC) = if M.null g then (-1, -1) else fst (M.findMax g)

-- | Count occurrences of each element, like Python's collections.Counter.
counter :: Ord a => [a] -> M.Map a Int
counter xs = M.fromListWith (+) [(x, 1) | x <- xs]

count :: (a -> Bool) -> [a] -> Int
count f = length . filter f
