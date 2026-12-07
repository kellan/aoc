-- # Day 2: Fulminating Farmland
import AoC.Util

namespace Day02

def wheel := "roygbvroygbv".toList

-- find the first occurrence of c after cur
def nextPos (cur : Nat) (c : Char) : Nat :=
  let start := cur + 1
  ((wheel.drop start).idxOf c) + start

def distance (cur : Nat) (c : Char) : Nat :=
  (nextPos cur c) - cur

#guard distance 0 'o' == 1
#guard distance 1 'b' == 3
#guard distance 4 'b' == 6
#guard distance 10 'v' == 1
#guard distance 5 'b' == 5

def distances (program : String) : List Nat := Id.run do
  let mut curPos := 0
  let mut dists := []
  for c in program.toList do
    dists := dists ++ [distance curPos c]
    curPos := (nextPos curPos c) % 6
  return dists

#eval distances "obbvb"

def part1 (input : String) : Nat :=
  (distances input).sum


#guard part1 (include_trimmed "../02/sample.txt") == 16
#guard part1 "roygbv" == 11
#guard part1 "vbgyor" == 30
#guard part1 "vvvvvv" == 35

#eval part1 (include_trimmed "../02/input.txt")


end Day02
