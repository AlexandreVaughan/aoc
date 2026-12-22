import Aoc2026

def orientedCoordinates (graph : Aoc2026.Day06.Graph)
    (anchors : List (Nat × (Int × Int))) (target : Nat) : Except String (Int × Int) := do
  let some corner := graph.findFirstCorner | throw "No corner found."
  let positions ← graph.coordinatesFrom corner
  let transformation ← Aoc2026.Day06.findTransformation positions anchors
  let some point := positions.get? target | throw s!"Light {target} has no coordinates."
  pure (transformation.apply point)

#guard match Aoc2026.Day06.parseGraph "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3" with
  | .error _ => false
  | .ok graph =>
    match orientedCoordinates graph [(1, (11, 20)), (2, (10, 22)), (3, (12, 20))] 7 with
    | .ok coordinates => coordinates == (12, 22)
    | .error _ => false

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
      let day2Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day2.txt"
      let day2Input ← IO.FS.readFile day2Path
      match Aoc2026.Day02.parseProgram day2Input with
      | .error message =>
        IO.eprintln s!"Day 2: {message}"
        return 1
      | .ok program =>
        IO.println s!"Day 2 distance: {Aoc2026.Day02.totalDistance program}"
        IO.println s!"Day 2 rearranged distance: {Aoc2026.Day02.totalDistance (Aoc2026.Day02.rearrange program)}"
        let day3Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day3.txt"
        let day3Input ← IO.FS.readFile day3Path
        match Aoc2026.Day03.parseGrid day3Input with
        | .error message =>
          IO.eprintln s!"Day 3: {message}"
          return 1
        | .ok grid =>
          IO.println s!"Day 3 squares: {Aoc2026.Day03.countSquares grid}"
          IO.println s!"Day 3 rotated squares: {Aoc2026.Day03.countRotatedSquares grid}"
          let day4Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day4.txt"
          let day4Input ← IO.FS.readFile day4Path
          match Aoc2026.Day04.parseBarcodes day4Input with
          | .error message =>
            IO.eprintln s!"Day 4: {message}"
            return 1
          | .ok barcodes =>
            match Aoc2026.Day04.totalInstructions barcodes with
            | some total =>
              IO.println s!"Day 4 instructions: {total}"
              match Aoc2026.Day04.parseCombinedBarcode day4Input with
              | .error message =>
                IO.eprintln s!"Day 4 combined barcode: {message}"
                return 1
              | .ok barcode =>
                match Aoc2026.Day04.findShortestSequence barcode with
                | some sequence =>
                  IO.println s!"Day 4 combined barcode instructions: {sequence.size}"
                  let day5Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day5.txt"
                  let day5Input ← IO.FS.readFile day5Path
                  match Aoc2026.Day05.parseOperations day5Input with
                  | .error message =>
                    IO.eprintln s!"Day 5: {message}"
                    return 1
                  | .ok buttons =>
                    match Aoc2026.Day05.sumReachable buttons with
                    | .error message =>
                      IO.eprintln s!"Day 5: {message}"
                      return 1
                    | .ok total =>
                      IO.println s!"Day 5 reachable sum: {total}"
                      match Aoc2026.Day05.sumAllReachable buttons with
                      | .error message =>
                        IO.eprintln s!"Day 5 part 2: {message}"
                        return 1
                      | .ok limitedTotal =>
                        IO.println s!"Day 5 four-digit reachable sum: {limitedTotal}"
                        let day6Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day6.txt"
                        let day6Input ← IO.FS.readFile day6Path
                        match Aoc2026.Day06.parseGraph day6Input with
                        | .error message =>
                          IO.eprintln s!"Day 6: {message}"
                          return 1
                        | .ok graph =>
                          match graph.findCenter with
                          | .error message =>
                            IO.eprintln s!"Day 6: {message}"
                            return 1
                          | .ok none =>
                            IO.eprintln "Day 6: The graph has no lights."
                            return 1
                          | .ok (some center) =>
                            IO.println s!"Day 6 center: {center}"
                            match orientedCoordinates graph
                                [(1, (47, 30)), (2, (29, 59)), (3, (56, 35))] 2026 with
                            | .error message =>
                              IO.eprintln s!"Day 6 part 2: {message}"
                              return 1
                            | .ok (x, y) =>
                              IO.println s!"Day 6 light 2026 coordinates: {x},{y}"
                              let day7Path : System.FilePath := System.FilePath.mk "Aoc2026" / "day7.txt"
                              let day7Input ← IO.FS.readFile day7Path
                              match Aoc2026.Day07.parseInstructions day7Input with
                              | .error message =>
                                IO.eprintln s!"Day 7: {message}"
                                return 1
                              | .ok instructions =>
                                match Aoc2026.Day07.resolveInstructions instructions with
                                | .error message =>
                                  IO.eprintln s!"Day 7: {message}"
                                  return 1
                                | .ok (locations, unresolved) =>
                                  if !unresolved.isEmpty then
                                    IO.eprintln s!"Day 7: {unresolved.length} instruction(s) unresolved by direct inference."
                                  match locations.get? "SHOVEL" with
                                  | none =>
                                    IO.eprintln "Day 7: SHOVEL could not be resolved."
                                    return 1
                                  | some point =>
                                    IO.println s!"Day 7 shovel: {point.x},{point.y}"
                                    match Aoc2026.Day07.solveLocation instructions "X" with
                                    | .error message =>
                                      IO.eprintln s!"Day 7 part 2: {message}"
                                      return 1
                                    | .ok target =>
                                      IO.println s!"Day 7 X: {target.x},{target.y}"
                                      match Aoc2026.Day08.getPassword "tgvndjps" 1404 16 with
                                      | .error message =>
                                        IO.eprintln s!"Day 8: {message}"
                                        return 1
                                      | .ok password =>
                                        IO.println s!"Day 8 password: {password}"
                                        match Aoc2026.Day08.getPassword "tgvndjps" (100000000000000 + 1404) 16 with
                                        | .error message =>
                                          IO.eprintln s!"Day 8 part 2: {message}"
                                          return 1
                                        | .ok actualPassword =>
                                          IO.println s!"Day 8 part 2 password: {actualPassword}"
                                          return 0
                | none =>
                  IO.eprintln "Day 4: Could not find a sequence for the combined barcode."
                  return 1
            | none =>
              IO.eprintln "Day 4: Could not find a sequence for a barcode."
              return 1
    | _ =>
      IO.eprintln "Day 1 requires at least three distinct IDs."
      return 1
