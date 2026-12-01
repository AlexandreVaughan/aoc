namespace Aoc2026.Day01

def parseIds (input : String) : Except String (List Nat) :=
  let lines := (input.splitOn "\n").map (fun line => line.trimAscii.toString)
  let nonemptyLines := lines.filter (fun line => !line.isEmpty)
  nonemptyLines.mapM fun line =>
    match line.toNat? with
    | some id => .ok id
    | none => .error s!"Invalid ID: '{line}'"

#guard match parseIds "57\n55\r\n57\n" with
  | .ok ids => ids == [57, 55, 57]
  | .error _ => false
#guard match parseIds "57\nnot-a-number\n" with
  | .error message => message == "Invalid ID: 'not-a-number'"
  | .ok _ => false

def countOccurrences (target : Nat) : List Nat → Nat
  | [] => 0
  | head :: tail =>
    (if head == target then 1 else 0) + countOccurrences target tail

#guard countOccurrences 57 [57, 55, 57] == 2
#guard countOccurrences 57 [55, 76] == 0
#guard countOccurrences 57 [] == 0

theorem countOccurrences_cons_self (target : Nat) (tail : List Nat) :
    countOccurrences target (target :: tail) =
      1 + countOccurrences target tail := by
  simp [countOccurrences]

def frequencies (ids : List Nat) : List (Nat × Nat) :=
  ids.eraseDups.map (fun id => (id, countOccurrences id ids))

#guard frequencies [57, 55, 57] == [(57, 2), (55, 1)]

def sortedFrequencies (ids : List Nat) : List (Nat × Nat) :=
  (frequencies ids).mergeSort (fun a b => a.2 >= b.2)

#guard sortedFrequencies [57, 55, 76, 57, 76, 76] ==
  [(76, 3), (57, 2), (55, 1)]

def scoreFirstThree (pairs : List (Nat × Nat)) : Option Nat :=
  match pairs with
  | (a, _) :: (b, _) :: (c, _) :: _ => some (a * b * c)
  | _ => none

def score (ids : List Nat) : Option Nat :=
  scoreFirstThree (sortedFrequencies ids)

def reversed_score (ids : List Nat) : Option Nat :=
  scoreFirstThree (sortedFrequencies ids).reverse

#guard score [57, 55, 76, 57, 76, 76] == some 238260
#guard score [57, 57] == none
#guard score [57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57,
  45, 57, 76, 43, 43, 76] == some 186276

#guard reversed_score [2, 3, 3, 5, 5, 5, 7, 7, 7, 7] == some 30
#guard reversed_score [57, 57] == none

end Aoc2026.Day01
