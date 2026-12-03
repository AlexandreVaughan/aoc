namespace Aoc2026.Day03

abbrev Grid := Array (Array Bool)

def parseGrid (input : String) : Except String Grid := do
  let input := input.trimAscii.toString
  if input.isEmpty then
    return #[]
  let rows ← (input.splitOn "\n").mapM fun line => do
    let cells ← line.trimAscii.toString.toList.mapM fun cell =>
      match cell with
      | '#' => .ok true
      | '.' => .ok false
      | _ => .error s!"Invalid grid character: '{cell}'"
    pure cells.toArray
  match rows with
  | [] => return #[]
  | first :: rest =>
    if rest.all (fun row => row.size == first.size) then
      return rows.toArray
    else
      throw "Grid rows must have the same width."

def maxSideLength (grid : Grid) (row col : Nat) : Nat :=
  match grid[row]? with
  | none => 0
  | some cells => min (grid.size - row - 1) (cells.size - col - 1)

/-- Positions outside the grid do not contain trees. -/
def hasTree (grid : Grid) (row col : Nat) : Bool :=
  match grid[row]? with
  | none => false
  | some cells => cells[col]? == some true

/-- The side length is the distance between corners, not the number of cells. -/
def hasSquare (grid : Grid) (row col side : Nat) : Bool :=
  side > 0 &&
    hasTree grid row col &&
    hasTree grid row (col + side) &&
    hasTree grid (row + side) col &&
    hasTree grid (row + side) (col + side)

def countSquaresAt (grid : Grid) (row col : Nat) : Nat :=
  (List.range (maxSideLength grid row col)).countP
    (fun offset => hasSquare grid row col (offset + 1))

def countSquares (grid : Grid) : Nat :=
  (grid.toList.mapIdx fun row cells =>
    ((List.range cells.size).map fun col => countSquaresAt grid row col).sum).sum

/-! ## Part 2: rotated squares

A square is described by a starting corner `P = (row, col)` and a side vector
`v` going `b` rows down and `a` columns right. Turning `v` by 90° gives
`w` = `a` rows down and `b` columns left. The four corners are then
`P`, `P + v`, `P + v + w` and `P + w`.

Every square has four sides, but exactly one of them has `a > 0` and `b ≥ 0`,
so requiring that makes each square count exactly once. With `b = 0` this is
the grid-aligned `hasSquare` from part 1.
-/

/-- Like `hasTree`, but accepts `Int` coordinates: anything negative is off the map. -/
def hasTreeInt (grid : Grid) (row col : Int) : Bool :=
  row ≥ 0 && col ≥ 0 && hasTree grid row.toNat col.toNat

def hasRotatedSquare (grid : Grid) (row col a b : Int) : Bool :=
  a > 0 && b ≥ 0 &&
    hasTreeInt grid row col &&
    hasTreeInt grid (row + b) (col + a) &&
    hasTreeInt grid (row + b + a) (col + a - b) &&
    hasTreeInt grid (row + a) (col - b)

/-- The positions of all trees, as `Int` coordinates for vector arithmetic. -/
def treePositions (grid : Grid) : List (Int × Int) :=
  (grid.toList.mapIdx fun row cells =>
    (List.range cells.size).filterMap fun (col : Nat) =>
      if cells[col]? == some true then some ((row : Int), (col : Int)) else none).flatten

/-- Count rotated squares by trying every tree `Q` as the end of the first side
`P → Q`. This is faster than trying every `(a, b)` because the map is sparse. -/
def countRotatedSquaresAt (grid : Grid) (trees : List (Int × Int)) (row col : Int) : Nat :=
  trees.countP fun (qRow, qCol) =>
    hasRotatedSquare grid row col (qCol - col) (qRow - row)

def countRotatedSquares (grid : Grid) : Nat :=
  let trees := treePositions grid
  (trees.map fun (row, col) => countRotatedSquaresAt grid trees row col).sum

private def sampleGrid : Grid :=
  #[#[true, false, true],
    #[false, false, false],
    #[true, false, true]]

#guard match parseGrid "#.#\r\n...\r\n#.#\r\n" with
  | .ok grid => grid == sampleGrid
  | .error _ => false
#guard match parseGrid "" with
  | .ok grid => grid == #[]
  | .error _ => false
#guard match parseGrid "#x" with
  | .error message => message == "Invalid grid character: 'x'"
  | .ok _ => false
#guard match parseGrid "##\n#" with
  | .error message => message == "Grid rows must have the same width."
  | .ok _ => false
#guard match parseGrid "##\n\n##" with
  | .error _ => true
  | .ok _ => false
#guard match parseGrid "#####\n#####\n#####\n#####\n#####\n" with
  | .ok grid => countSquares grid == 30
  | .error _ => false

#guard maxSideLength sampleGrid 0 0 == 2
#guard maxSideLength sampleGrid 1 1 == 1
#guard maxSideLength sampleGrid 0 2 == 0
#guard maxSideLength sampleGrid 2 0 == 0
#guard maxSideLength sampleGrid 3 0 == 0
#guard maxSideLength sampleGrid 0 3 == 0
#guard maxSideLength #[] 0 0 == 0
#guard maxSideLength #[#[true, true, true, true], #[true, true, true, true]] 0 0 == 1

#guard hasSquare sampleGrid 0 0 2
#guard !hasSquare sampleGrid 0 0 1
#guard !hasSquare sampleGrid 0 0 0
#guard !hasSquare sampleGrid 0 0 3
#guard !hasSquare sampleGrid 1 1 2
#guard !hasSquare #[] 0 0 1

#guard countSquaresAt sampleGrid 0 0 == 1
#guard countSquaresAt sampleGrid 1 1 == 0
#guard countSquaresAt sampleGrid 2 0 == 0
#guard countSquaresAt #[] 0 0 == 0
#guard countSquaresAt
  #[#[true, true, true], #[true, true, true], #[true, true, true]] 0 0 == 2

#guard countSquares sampleGrid == 1
#guard countSquares #[] == 0
#guard countSquares #[#[true, true, true], #[true, true, true]] == 2
#guard countSquares
  #[#[true, false, true, false, true],
    #[false, false, false, false, false],
    #[true, false, true, false, true],
    #[false, false, false, false, false],
    #[true, false, true, false, true]] == 5
#guard countSquares (Array.replicate 5 (Array.replicate 5 true)) == 30

-- With `b = 0`, a rotated square is just a grid-aligned one.
#guard (List.range 3).all fun row => (List.range 3).all fun col =>
  (List.range 4).all fun side =>
    hasSquare sampleGrid row col side == hasRotatedSquare sampleGrid row col side 0

#guard !hasTreeInt sampleGrid (-1) 0
#guard hasRotatedSquare sampleGrid 0 0 2 0
#guard !hasRotatedSquare sampleGrid 0 2 0 2
#guard treePositions sampleGrid == [(0, 0), (0, 2), (2, 0), (2, 2)]

private def rotatedExample (input : String) (expected : Nat) : Bool :=
  match parseGrid input with
  | .ok grid => countRotatedSquares grid == expected
  | .error _ => false

#guard rotatedExample "#...#\n.....\n.....\n.....\n#...#" 1
#guard rotatedExample ".#...\n....#\n.....\n#....\n...#." 1
#guard rotatedExample "..#..\n.....\n#...#\n.....\n..#.." 1
#guard rotatedExample "....#..\n.......\n#......\n.......\n......#\n.......\n..#...." 1
#guard rotatedExample
  "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#" 6
#guard rotatedExample
  "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#.." 6
#guard rotatedExample "#.###\n.##.#\n##.##\n.#.#.\n.##.#" 5
#guard countRotatedSquares (Array.replicate 7 (Array.replicate 7 true)) == 196

end Aoc2026.Day03
