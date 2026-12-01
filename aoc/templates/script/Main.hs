module Main where

import AOC

part1 :: String -> Int
part1 = length . lines

part2 :: String -> Int
part2 input = length (ints input :: [Int])

main :: IO ()
main = aoc part1 part2
