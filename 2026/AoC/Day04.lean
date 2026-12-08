-- # Day 4: Perilous Pier

import AoC.Util
open Std

namespace Day04

#guard "rgb".repeat 3 == "rgbrgbrgb"
#guard "rgb".repeat 0 == ""

def sufficient (s : String) (l : Nat) : Bool := Id.run do
  let mut positions : HashMap Nat Char := {}
  for (c, i) in s.toList.zipIdx do
    let idx := i % l
    if c == '?' then
      continue
    match positions[idx]? with
    | some p => if p != c then return false
    | none => positions := positions.insert idx c
  return true

#guard sufficient "rgbrgbrgbr" 3
#guard !sufficient "rgbrgbrgbr" 2
#guard sufficient "?rv" 2
#guard sufficient "o??v???y" 5
#guard sufficient "??bg?v??" 4
#guard sufficient "??b?????" 1
#guard sufficient "???" 1

def shortestMatch (s : String) : String := Id.run do
  for n in [1:s.length] do
    if sufficient s n then
      return (s.take n).toString
  return s

#guard shortestMatch "rgbrgbrgb" == "rgb"


def part1 (input : String) : Nat :=
   ((input.splitOn "\n").map fun line => (shortestMatch line).length).sum

def part2 (input : String) : Nat :=
  (shortestMatch (input.replace "\n" "")).length


#guard part1 (include_trimmed "../04/sample.txt") == 16
#eval part1 (include_trimmed "../04/input.txt")
#eval part2 (include_trimmed "../04/input.txt")


-- def shortestMatch (s : String) : String := Id.run do
--   for i in [1:s.length] do
--     let substr := (s.take i).toString
--     let repeated := substr.repeat (s.length/i+1)
--     if (repeated.take s.length) == s then
--       return substr
--   return s

end Day04
