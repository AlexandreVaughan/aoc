import Aoc2026.Day02

namespace Aoc2026.Day04

/-- A missing color represents an illegible position in the barcode. -/
abbrev Barcode := Array (Option Aoc2026.Day02.Color)

/-- Parse one barcode, using `none` for an illegible color. -/
def parseBarcode (input : String) : Except String Barcode := do
  let cells ← input.trimAscii.toString.toList.mapM fun cell =>
    if cell == '?' then
      pure none
    else
      match Aoc2026.Day02.parseColor cell with
      | .ok color => pure (some color)
      | .error _ => throw s!"Invalid barcode character: '{cell}'"
  pure cells.toArray

/-- Parse one barcode per line, ignoring blank lines. -/
def parseBarcodes (input : String) : Except String (List Barcode) :=
  let lines := (input.splitOn "\n").map fun line => line.trimAscii.toString
  (lines.filter fun line => !line.isEmpty).mapM parseBarcode

/-- Parse the document as one barcode, removing line breaks. -/
def parseCombinedBarcode (input : String) : Except String Barcode :=
  parseBarcode ((input.replace "\r\n" "\n").replace "\n" "")

/-- Combine what we know about an instruction with one barcode position.
    The outer `none` means the known colors conflict. -/
def combineColors (known cell : Option Aoc2026.Day02.Color) :
    Option (Option Aoc2026.Day02.Color) :=
  match cell, known with
  | none, _ => some known
  | some color, none => some (some color)
  | some color, some previous =>
    if color == previous then some known else none

/-- Find a color for one instruction position, choosing red if unconstrained. -/
def findSlotColor (indexed : List (Option Aoc2026.Day02.Color × Nat))
    (length slot : Nat) : Option Aoc2026.Day02.Color := do
  let color ← indexed.foldlM (fun known (cell, index) =>
    if index % length == slot then
      combineColors known cell
    else
      some known) none
  pure (color.getD .red)

/-- Find instructions of the given length, or `none` if the known colors conflict.
    Unconstrained instructions are filled with red. A length of zero is invalid. -/
def findSequence (barcode : Barcode) (length : Nat) : Option (Array Aoc2026.Day02.Color) :=
  if length == 0 then none else do
    let indexed := barcode.toList.zipIdx
    let sequence ← (List.range length).mapM (findSlotColor indexed length)
    pure sequence.toArray

/-- Find the shortest positive-length instruction sequence.
    An empty barcode has no candidate lengths and returns `none`. -/
def findShortestSequence (barcode : Barcode) : Option (Array Aoc2026.Day02.Color) :=
  (List.range barcode.size).findSome? fun offset =>
    findSequence barcode (offset + 1)

/-- Add the lengths of the shortest sequences, or return `none` for an empty barcode. -/
def totalInstructions (barcodes : List Barcode) : Option Nat := do
  let sequences ← barcodes.mapM findShortestSequence
  pure (sequences.map fun sequence => sequence.size).sum

#guard match parseBarcode "?rv" with
  | .ok barcode => barcode == #[none, some .red, some .violet]
  | .error _ => false
#guard match parseBarcodes "rg\r\n\r\n?rv\n???\n" with
  | .ok barcodes =>
    barcodes == [#[some .red, some .green], #[none, some .red, some .violet],
      #[none, none, none]]
  | .error _ => false
#guard match parseBarcodes "rg\nrx" with
  | .error message => message == "Invalid barcode character: 'x'"
  | .ok _ => false
#guard match parseBarcodes "" with
  | .ok barcodes => barcodes == []
  | .error _ => false
#guard match parseCombinedBarcode "?r\r\nv\n??\n" with
  | .ok barcode => barcode == #[none, some .red, some .violet, none, none]
  | .error _ => false
#guard match parseCombinedBarcode "r\nx" with
  | .error message => message == "Invalid barcode character: 'x'"
  | .ok _ => false
#guard match parseCombinedBarcode
    "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r" with
  | .ok barcode => (findShortestSequence barcode).map Array.size == some 16
  | .error _ => false

#guard findSequence #[none, some .red, some .violet] 1 == none
#guard findSequence #[none, some .red, some .violet] 2 == some #[.violet, .red]
#guard findSequence #[some .red, none, some .green] 1 == none
#guard findSequence #[some .red, none, some .red] 1 == some #[.red]
#guard findSequence
  #[some .orange, none, none, some .violet, none, none, none, some .yellow] 5 ==
  some #[.orange, .red, .yellow, .violet, .red]
#guard findSequence #[none, none, none] 1 == some #[.red]
#guard findSequence #[some .red] 2 == some #[.red, .red]
#guard findSequence #[] 0 == none

#guard findShortestSequence
  #[some .red, some .green, some .blue, some .red, some .green,
    some .blue, some .red, some .green, some .blue, some .red] ==
  some #[.red, .green, .blue]
#guard findShortestSequence #[none, some .red, some .violet] == some #[.violet, .red]
#guard findShortestSequence
  #[some .orange, none, none, some .violet, none, none, none, some .yellow] ==
  some #[.orange, .red, .yellow, .violet, .red]
#guard findShortestSequence #[none, none, none] == some #[.red]
#guard findShortestSequence #[some .red, some .green, some .blue] ==
  some #[.red, .green, .blue]
#guard findShortestSequence #[] == none

#guard match parseBarcodes "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???" with
  | .ok barcodes => totalInstructions barcodes == some 16
  | .error _ => false
#guard totalInstructions [] == some 0
#guard totalInstructions [#[some .red], #[]] == none

end Aoc2026.Day04
