import Aoc2026

def main : IO UInt32 := do
  let path : System.FilePath := System.FilePath.mk "Aoc2026" / "day1.txt"
  let input ← IO.FS.readFile path
  match Aoc2026.Day01.parseIds input with
  | .error message =>
    IO.eprintln message
    return 1
  | .ok ids =>
    match (Aoc2026.Day01.score ids, Aoc2026.Day01.reversed_score ids) with
    | (some result, some reversedResult) =>
      IO.println s!"Day 1 score: {result}"
      IO.println s!"Day 1 reversed score: {reversedResult}"
      return 0
    | _ =>
      IO.eprintln "Day 1 requires at least three distinct IDs."
      return 1
