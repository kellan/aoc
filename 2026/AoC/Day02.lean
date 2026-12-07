-- # Day 2: Fulminating Farmland
import AoC.Util

namespace Day02

def wheel := "roygbv".toList
def doubled_wheel := wheel ++ wheel

-- find the first occurrence of c after cur
def nextPos (wheel : List Char) (cur : Nat) (c : Char) : Nat :=
  let start := cur + 1
  ((wheel.drop start).idxOf c) + start

def distances (program : String) : List Nat := Id.run do
  let mut curPos := 0
  let mut dists := []
  for c in program.toList do
    let np := nextPos doubled_wheel curPos c
    dists := dists ++ [np-curPos]
    curPos := np % wheel.length
  return dists

-- #eval distances "obbvb"

def part1 (input : String) : Nat :=
  (distances input).sum

#guard part1 (include_trimmed "../02/sample.txt") == 16
#guard part1 "roygbv" == 11
#guard part1 "vbgyor" == 30
#guard part1 "vvvvvv" == 35

-- #eval part1 (include_trimmed "../02/input.txt")
#guard part1 (include_trimmed "../02/input.txt") == 3564

-- #eval "rvbgyo".toList.flatMap fun c => "rybryb".toList.filter (· == c)

def sortByWheel (wheel : List Char) (program : String) : String :=
  String.ofList (wheel.flatMap fun c => program.toList.filter (· == c))

#guard sortByWheel "rvbgyo".toList "rybryb" == "rrbbyy"
#guard sortByWheel "rvbgyo".toList "vrvbvg" == "rvvvbg"

#guard (distances (sortByWheel "rvbgyo".toList "vrvbvg")).sum == 33
#guard (distances (sortByWheel "rvbgyo".toList "groovyyoyo")).sum == 55
#guard (distances (sortByWheel "rvbgyo".toList "roygbvroygbvroygbv")).sum == 103

def part2 (input : String) : Nat :=
  (distances (sortByWheel "rvbgyo".toList input)).sum

-- #eval part2 (include_trimmed "../02/input.txt")
#guard part2 (include_trimmed "../02/input.txt") == 5713

end Day02
