-- # Day 3: Foggy Forest

import AoC.Util

namespace Day03

-- parse into 2-dim array
def parseInput (input : String) : Array (Array Char) :=
  ((input.splitOn "\n").map fun line => line.toList.toArray).toArray

def isTree (grid : Array (Array Char)) (x y : Nat) : Bool :=
  (grid.getD y #[]).getD x '.' == '#'

def squares (grid : Array (Array Char)) : Nat := Id.run do
  let mut count := 0
  for x in [0:grid.size] do
    for y in [0:grid.size] do
      if (isTree grid x y) then
        for n in [1:grid.size] do
          if (isTree grid (x+n) y) &&
              (isTree grid x (y+n)) &&
              (isTree grid (x+n) (y+n)) then
            count := count + 1
  return count


def part1 (input : String) : Nat :=
  squares (parseInput input)


#guard part1 (include_trimmed "../03/input.txt") == 288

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
