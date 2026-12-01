namespace Aoc2026.Example

def total (numbers : List Nat) : Nat :=
  numbers.foldl (· + ·) 0

#guard total [1, 2, 3] == 6
#guard total [] == 0

theorem total_empty : total [] = 0 := by
  rfl

end Aoc2026.Example
