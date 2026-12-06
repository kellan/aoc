-- # Day 1: Dusty Shed

import Std.Data.HashMap

open Std
namespace Day01

def countIds (input : String) : HashMap Nat Nat := Id.run do
  let ids := (input.splitOn "\n").filterMap String.toNat?
  let mut counts : HashMap Nat Nat := {}
  for id in ids do
    counts := counts.insert id (counts.getD id 0 + 1)
  return counts

-- multiply 3 most common ids
def part1 (input : String) : Nat :=
  let sorted := (countIds input).toList.mergeSort (fun a b => a.2 ≥ b.2)
  let top3 := (sorted.take 3).map (·.1)
  top3.prod

-- multiply 3 least common ids
def part2 (input : String) : Nat :=
  let sorted := (countIds input).toList.mergeSort (fun a b => a.2 <= b.2)
  let bottom3 := (sorted.take 3).map (·.1)
  bottom3.prod


#guard part1 (include_str "../01/sample.txt") == 186276
#guard part2 (include_str "../01/sample.txt") == 193050

#eval part1 (include_str "../01/input.txt")
#eval part2 (include_str "../01/input.txt")

end Day01
