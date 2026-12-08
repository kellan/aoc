-- shared helpers for all days

import Std.Data.HashSet

-- like include_str, but trims leading/trailing whitespace from the file contents
macro "include_trimmed " path:str : term =>
  `((include_str $path).trimAscii.toString)

def String.repeat (s : String) (n : Nat) : String :=
  String.join (List.replicate n s)

-- a point on a grid
structure Point where
  x : Int
  y : Int
  deriving BEq, Hashable, Repr

instance : Add Point where add p q := { x := p.x + q.x, y := p.y + q.y }
instance : Sub Point where sub p q := { x := p.x - q.x, y := p.y - q.y }
def Point.rotate (p : Point) : Point := { x := -p.y, y := p.x }

def parsePoints (input : String) (c : Char := '#') : Std.HashSet Point := Id.run do
  let mut points := {}
  for (line, y) in (input.splitOn "\n").zipIdx do
    for (ch, x) in line.toList.zipIdx do
      if ch == c then
        points := points.insert { x, y }
  return points

#guard ({ x := 1, y := 2 } : Point) + { x := 3, y := -1 } == { x := 4, y := 1 }
#guard (⟨1, 2⟩ : Point) + ⟨3, 1⟩ == ⟨4, 3⟩ -- weird angle bracket syntax
-- #guard ({1, 2} : Point) + ({3, 1} : Point) == {4, 3}
#guard ({ x := 2, y := 1 } : Point).rotate == { x := -1, y := 2 }
#guard (parsePoints ".#.\n#..").size == 2
#guard (parsePoints ".#.\n#..").contains { x := 1, y := 0 }
#guard (parsePoints ".#.\n#..").contains { x := 0, y := 1 }
#guard !(parsePoints ".#.\n#..").contains { x := 0, y := 0 }
