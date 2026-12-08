-- # Day 3: Foggy Forest

import AoC.Util
open Std

namespace Day03

def isSquare (grid : HashSet Point) (p : Point) (n : Int): Bool :=
  let corners := [p, p + ⟨n, 0⟩, p + ⟨0, n⟩, p + ⟨n, n⟩]
  corners.all grid.contains

def g := parsePoints "#...#
.....
.....
.....
#...#"

#guard isSquare g ⟨0, 0⟩ 4
#guard !isSquare g ⟨0, 0⟩ 3
#guard !isSquare g ⟨1, 0⟩ 4

def isRotatedSquare(grid : HashSet Point)  (p : Point) (delta : Point): Bool :=
  let turn := delta.rotate
  let corners := [p, p + delta, p + delta + turn, p + turn]
  corners.all grid.contains

#guard isRotatedSquare (parsePoints ".#...
....#
.....
#....
...#.") ⟨1, 0⟩ ⟨3, 1⟩

def squares (grid : HashSet Point) : Nat := Id.run do
  let mut count := 0
  for p in grid do
    for q in grid do
      if q.y == p.y && q.x > p.x && isSquare grid p (q.x - p.x) then
        count := count + 1
  return count

#guard squares (parsePoints "#..#
.##.
.##.
#..#") == 2

-- grid aligned _and_ rotated squares

def rotatedSquares (grid : HashSet Point) : Nat := Id.run do
  let mut count := 0
  for p in grid do
    for q in grid do
      let side := q-p
      if side.x ≥ 1 && side.y ≥ 0 && isRotatedSquare grid p side then
        count := count+1
  return count

#guard rotatedSquares (parsePoints ".#...
....#
.....
#....
...#.") == 1

#guard rotatedSquares (parsePoints "#..#
.##.
.##.
#..#") == 2

#guard rotatedSquares (parsePoints "#######
#######
#######
#######
#######
#######
#######") == 196


def part1 (input : String) : Nat :=
  squares (parsePoints input)

def part2 (input : String) : Nat :=
  rotatedSquares (parsePoints input)

#guard part1 (include_trimmed "../03/input.txt") == 288
#guard part2 (include_trimmed "../03/input.txt") == 1164


#guard part1 (include_trimmed "../03/sample.txt") == 5
#guard part1 "#...#
.....
.....
.....
#...#" == 1

#guard part1 "#####
#####
#####
#####
#####" == 30

#guard part1 "#####
#####
#####
#####
#####" == 30

#guard part2 "#######
#######
#######
#######
#######
#######
#######" == 196



end Day03
