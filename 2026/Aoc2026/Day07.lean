import Std

namespace Aoc2026.Day07

structure Point where
  x : Rat
  y : Rat
  deriving BEq, Repr

/-- Coordinates of locations that have been resolved. -/
abbrev Locations := Std.HashMap String Point

/-- The three ways an instruction can describe a location. -/
inductive LocationDescription where
  | absolute (point : Point)
  | relative (reference : String) (offset : Point)
  | between (first second : String)
  deriving BEq, Repr

structure Instruction where
  label : String
  description : LocationDescription
  deriving BEq, Repr

private def parseLabel (text : String) : Except String String :=
  if !text.isEmpty && text.toList.all (fun c => 'A' ≤ c && c ≤ 'Z') then
    .ok text
  else
    .error s!"Invalid location label: '{text}'"

private def parseCoordinate (text : String) : Except String Rat :=
  let value := if text.startsWith "+" then
      (text.drop 1).toString.toNat?.map Int.ofNat
    else text.toInt?
  match value with
  | some number => .ok (number : Rat)
  | none => .error s!"Invalid coordinate: '{text}'"

private def parsePoint (text : String) : Except String Point := do
  match text.splitOn "," with
  | [x, y] => pure { x := ← parseCoordinate x, y := ← parseCoordinate y }
  | _ => throw s!"Invalid coordinate pair: '{text}'"

/-- Parse one instruction without resolving its referenced locations. -/
def parseInstruction (line : String) : Except String Instruction := do
  let words := (line.splitToList Char.isWhitespace).filter fun word => !word.isEmpty
  match words with
  | [label, "is", "at", coordinates] =>
    return ⟨← parseLabel label, .absolute (← parsePoint coordinates)⟩
  | [label, "is", offset, "from", reference] =>
    return ⟨← parseLabel label, .relative (← parseLabel reference) (← parsePoint offset)⟩
  | [label, "is", "between", first, "and", second] =>
    return ⟨← parseLabel label, .between (← parseLabel first) (← parseLabel second)⟩
  | _ => throw s!"Invalid location instruction: '{line}'"

/-- Parse one instruction per nonblank line. -/
def parseInstructions (input : String) : Except String (List Instruction) :=
  let lines := (input.splitOn "\n").map fun line => line.trimAscii.toString
  (lines.filter fun line => !line.isEmpty).mapM parseInstruction

#guard match parseInstructions "A is at 1,2\r\n\r\nB is +1,-2 from A\n" with
  | .ok instructions =>
    instructions == [{ label := "A", description := .absolute { x := 1, y := 2 } },
      { label := "B", description := .relative "A" { x := 1, y := -2 } }]
  | .error _ => false
#guard match parseInstructions "A is at 1,2\ninvalid\n" with
  | .error _ => true
  | .ok _ => false

#guard match parseInstruction "A is at 10606,13707" with
  | .ok instruction =>
    instruction == { label := "A", description := .absolute { x := 10606, y := 13707 } }
  | .error _ => false
#guard match parseInstruction "B is +17,-161 from A" with
  | .ok instruction =>
    instruction == { label := "B", description := .relative "A" { x := 17, y := -161 } }
  | .error _ => false
#guard match parseInstruction "SHOVEL is between F and C" with
  | .ok instruction =>
    instruction == { label := "SHOVEL", description := .between "F" "C" }
  | .error _ => false
#guard match parseInstruction "G is +0,-0 from H" with
  | .ok instruction =>
    instruction == { label := "G", description := .relative "H" { x := 0, y := 0 } }
  | .error _ => false
#guard (["A is at 1", "A is at +,2", "A is at +-1,2",
    "A is 1,2 from x", "A is between B and", "A is at 1,2 extra"].all fun line =>
  match parseInstruction line with
  | .error _ => true
  | .ok _ => false)

/-- Add or replace a location with known coordinates. -/
def Locations.addAbsolute (locations : Locations) (label : String) (point : Point) : Locations :=
  locations.insert label point

/-- Add or replace a location relative to an already resolved location. -/
def Locations.addRelative (locations : Locations) (label reference : String) (offset : Point) :
    Except String Locations := do
  let some point := locations.get? reference
    | throw s!"Unknown reference location: '{reference}'"
  pure (locations.addAbsolute label { x := point.x + offset.x, y := point.y + offset.y })

/-- Add or replace a location halfway between two resolved locations. -/
def Locations.addBetween (locations : Locations) (label first second : String) :
    Except String Locations := do
  let some a := locations.get? first
    | throw s!"Unknown reference location: '{first}'"
  let some b := locations.get? second
    | throw s!"Unknown reference location: '{second}'"
  pure (locations.addAbsolute label { x := (a.x + b.x) / 2, y := (a.y + b.y) / 2 })

/-- Resolve an instruction when its references are known; otherwise defer it. -/
private def Instruction.tryResolve (instruction : Instruction) (locations : Locations) :
    Except String (Option Locations) := do
  match instruction.description with
  | .absolute point =>
    pure (some (locations.addAbsolute instruction.label point))
  | .relative reference offset =>
    if (locations.get? reference).isNone then pure none
    else return some (← locations.addRelative instruction.label reference offset)
  | .between first second =>
    if (locations.get? first).isNone || (locations.get? second).isNone then pure none
    else return some (← locations.addBetween instruction.label first second)

/-- Resolve every possible instruction, returning any that still lack references. -/
def resolveInstructions (instructions : List Instruction) :
    Except String (Locations × List Instruction) := do
  let rec resolve (remaining : Nat) (locations : Locations) (pending : List Instruction) :
      Except String (Locations × List Instruction) := do
    match pending with
    | [] => pure (locations, [])
    | _ =>
      match remaining with
      | 0 => throw "Location resolution exceeded its pass limit."
      | remaining + 1 =>
        let (updated, deferred) ← pending.foldlM (fun (state : Locations × List Instruction) instruction => do
          let (known, waiting) := state
          match ← instruction.tryResolve known with
          | some next =>
            match known.get? instruction.label with
            | some previous =>
              if next.get? instruction.label != some previous then
                throw s!"Conflicting coordinates for location '{instruction.label}'."
              pure (next, waiting)
            | none => pure (next, waiting)
          | none => pure (known, instruction :: waiting)) (locations, [])
        let deferred := deferred.reverse
        if deferred.length == pending.length then
          return (updated, deferred)
        resolve remaining updated deferred
  resolve (instructions.length + 1) Std.HashMap.emptyWithCapacity instructions

private def puzzleExample : Except String (Locations × List Instruction) := do
  let lines := ["A is at 10606,13707", "B is +17,-161 from A", "C is -91,+60 from D",
    "E is at 10379,13888", "G is +0,-0 from H", "SHOVEL is between F and C",
    "F is at 9960,13817", "D is between E and B"]
  resolveInstructions (← lines.mapM parseInstruction)

#guard match puzzleExample with
  | .ok (locations, pending) =>
    locations.get? "SHOVEL" == some { x := 10185, y := 13797 } &&
      pending.map Instruction.label == ["G"]
  | .error _ => false
#guard match resolveInstructions [] with
  | .ok (locations, pending) => locations.size == 0 && pending.isEmpty
  | .error _ => false
#guard match resolveInstructions
    [{ label := "A", description := .relative "B" { x := 1, y := 0 } },
     { label := "B", description := .relative "A" { x := 0, y := 0 } }] with
  | .ok (locations, pending) => locations.size == 0 && pending.map Instruction.label == ["A", "B"]
  | .error _ => false
#guard match resolveInstructions
    [{ label := "A", description := .relative "B" { x := 1, y := 0 } },
     { label := "A", description := .absolute { x := 2, y := 0 } },
     { label := "B", description := .absolute { x := 1, y := 0 } }] with
  | .ok (locations, pending) =>
    locations.get? "A" == some { x := 2, y := 0 } && pending.isEmpty
  | .error _ => false
#guard match resolveInstructions
    [{ label := "A", description := .absolute { x := 0, y := 0 } },
     { label := "A", description := .absolute { x := 1, y := 0 } }] with
  | .error message => message == "Conflicting coordinates for location 'A'."
  | .ok _ => false
#guard match resolveInstructions
    [{ label := "A", description := .relative "B" { x := 1, y := 0 } },
     { label := "A", description := .absolute { x := 0, y := 0 } },
     { label := "B", description := .absolute { x := 1, y := 0 } }] with
  | .error message => message == "Conflicting coordinates for location 'A'."
  | .ok _ => false

private def exampleLocations : Locations :=
  Locations.addAbsolute Std.HashMap.emptyWithCapacity "A" { x := 10606, y := 13707 }

#guard match exampleLocations.addRelative "B" "A" { x := 17, y := -161 } with
  | .ok locations =>
    locations.get? "B" == some { x := 10623, y := 13546 } &&
      locations.get? "A" == some { x := 10606, y := 13707 }
  | .error _ => false
#guard match exampleLocations.addRelative "B" "missing" { x := 0, y := 0 } with
  | .error message => message == "Unknown reference location: 'missing'"
  | .ok _ => false
#guard match (exampleLocations.addAbsolute "B" { x := 10623, y := 13546 }).addBetween "D" "A" "B" with
  | .ok locations =>
    locations.get? "D" == some { x := 21229 / 2, y := 27253 / 2 } &&
      locations.get? "A" == some { x := 10606, y := 13707 }
  | .error _ => false
#guard match exampleLocations.addBetween "D" "missing" "A" with
  | .error message => message == "Unknown reference location: 'missing'"
  | .ok _ => false
#guard match exampleLocations.addBetween "D" "A" "missing" with
  | .error message => message == "Unknown reference location: 'missing'"
  | .ok _ => false

end Aoc2026.Day07
