module Main where

import AOC
import qualified Data.Map.Strict as M
import Data.Maybe (fromJust, isNothing)
import qualified Data.Set as S

-- | The visited cells, or Nothing if the guard loops.
walk :: Grid Char -> Point -> Maybe (S.Set Point)
walk g start = go start (-1, 0) (S.singleton (start, (-1, 0)))
  where
    go pos dir seen =
      let next = pos .+ dir
       in case M.lookup next g of
            Nothing -> Just (S.map fst seen)
            Just '#' -> continue pos (turnRight dir) seen
            Just _ -> continue next dir seen
    continue pos dir seen
      | (pos, dir) `S.member` seen = Nothing
      | otherwise = go pos dir (S.insert (pos, dir) seen)

part1 :: String -> Int
part1 input = S.size (fromJust (walk g start))
  where
    g = parseGrid input
    start = fromJust (findPoint (== '^') g)

part2 :: String -> Int
part2 input = count loops (S.toList (S.delete start path))
  where
    g = parseGrid input
    start = fromJust (findPoint (== '^') g)
    path = fromJust (walk g start)
    loops p = isNothing (walk (M.insert p '#' g) start)

main :: IO ()
main = aoc part1 part2
