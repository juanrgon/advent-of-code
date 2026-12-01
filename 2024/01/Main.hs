module Main where

import AOC
import Data.List (sort, transpose)
import qualified Data.Map.Strict as M

columns :: String -> ([Int], [Int])
columns input = let [l, r] = transpose (map ints (lines input)) in (l, r)

part1 :: String -> Int
part1 input = sum (zipWith (\a b -> abs (a - b)) (sort l) (sort r))
  where (l, r) = columns input

part2 :: String -> Int
part2 input = sum [x * M.findWithDefault 0 x counts | x <- l]
  where
    (l, r) = columns input
    counts = counter r

main :: IO ()
main = aoc part1 part2
