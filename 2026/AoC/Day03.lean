-- # Day 3: Foggy Forest

import AoC.Util

namespace Day03

-- parse into 2-dim array
def parseInput (input : String) : Array (Array Char) :=
  ((input.splitOn "\n").map fun line => line.toList.toArray).toArray

def isTree (map : Array (Array Char)) (x y : Nat) : Bool :=
  (map.getD y #[]).getD x '.' == '#'

def squares (map : Array (Array Char)) : Nat := Id.run do
  let width := map.size
  let mut count := 0
  for x in [0:width] do
    for y in [0:width] do
      for n in [1:width] do
        if (isTree map x y) &&
          (isTree map (x+n) y) &&
          (isTree map x (y+n)) &&
          (isTree map (x+n) (y+n)) then
          count := count + 1
  return count


def part1 (input : String) : Nat :=
  squares (parseInput input)


#eval part1 (include_trimmed "../03/input.txt")

#guard part1 (include_trimmed "../03/sample.txt") == 5
#guard part1 "#...#
.....
.....
.....
#...#" == 1

#guard squares (parseInput "#..#
.##.
.##.
#..#") == 2

#guard part1 "#####
#####
#####
#####
#####" == 30

end Day03
