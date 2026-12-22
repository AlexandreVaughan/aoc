import Std

namespace Aoc2026.Day08

structure Parameters where
  seed : String
  passwordStart : Nat
  passwordLength : Nat
  deriving Repr




/-- Find the step that created a one-based position; step 0 is the seed. -/
def stepForPosition (seedLength position : Nat) : Except String Nat :=
  if seedLength == 0 then
    .error "The seed must not be empty."
  else if position == 0 then
    .error "Positions start at 1."
  else if position <= seedLength then
    .ok 0
  else if seedLength == 1 && position > 2 then
    .error "A one-letter seed cannot provide the letters needed for step 2."
  else
    let added := position - seedLength
    -- Step n has added n * (n + 1) / 2 letters. Solving this for n:
    --   n * (n + 1) / 2 = added
    --   (2 * n + 1)^2 = 8 * added + 1
    --   n = (sqrt (8 * added + 1) - 1) / 2
    -- Nat.sqrt rounds down, so check whether the candidate added enough.
    let candidate := (Nat.sqrt (8 * added + 1) - 1) / 2
    if candidate * (candidate + 1) / 2 < added then
      .ok (candidate + 1)
    else
      .ok candidate

theorem seedPosition_isStepZero (seedLength position : Nat)
    (seedNonempty : seedLength ≠ 0)
    (positionPositive : position ≠ 0)
    (insideSeed : position ≤ seedLength) :
    stepForPosition seedLength position = .ok 0 := by
  have testFalse : ¬ (seedLength == 0) = true := by
    intro testTrue
    have seedIsZero : seedLength = 0 := beq_iff_eq.mp testTrue
    exact seedNonempty seedIsZero
  unfold stepForPosition
  rw [ite_eq_right testFalse]
  have positionTestFalse : ¬ (position == 0) = true := by
    intro testTrue
    have positionIsZero : position = 0 := beq_iff_eq.mp testTrue
    exact positionPositive positionIsZero
  rw [ite_eq_right positionTestFalse]
  rw [ite_eq_left insideSeed]



#guard match stepForPosition 5 5 with | .ok step => step == 0 | .error _ => false
#guard match stepForPosition 5 6 with | .ok step => step == 1 | .error _ => false
#guard match stepForPosition 5 7 with | .ok step => step == 2 | .error _ => false
#guard match stepForPosition 5 8 with | .ok step => step == 2 | .error _ => false
#guard match stepForPosition 5 12 with | .ok step => step == 4 | .error _ => false
#guard match stepForPosition 5 60 with | .ok step => step == 10 | .error _ => false
#guard match stepForPosition 5 61 with | .ok step => step == 11 | .error _ => false
#guard match stepForPosition 5 (5 + 1000000 * 1000001 / 2) with
  | .ok step => step == 1000000
  | .error _ => false
#guard match stepForPosition 1 2 with | .ok step => step == 1 | .error _ => false
#guard match stepForPosition 1 3 with | .error _ => true | .ok _ => false
#guard match stepForPosition 0 1 with | .error _ => true | .ok _ => false
#guard match stepForPosition 5 0 with | .error _ => true | .ok _ => false

/-- Find the copied-from position, or `none` when the position is in the seed. -/
def sourcePosition (seedLength position : Nat) : Except String (Option Nat) := do
  let step ← stepForPosition seedLength position
  if step == 0 then
    pure none
  else
    let previousLength := seedLength + (step - 1) * step / 2
    let offset := position - previousLength - 1
    -- Step n copies positions n through 2*n - 1, in reverse order.
    pure (some (2 * step - 1 - offset))


#guard match sourcePosition 5 12 with | .ok result => result == some 7 | .error _ => false
#guard match sourcePosition 5 15 with | .ok result => result == some 4 | .error _ => false
#guard match sourcePosition 5 7 with | .ok result => result == some 3 | .error _ => false
#guard match sourcePosition 5 8 with | .ok result => result == some 2 | .error _ => false
#guard match sourcePosition 5 6 with | .ok result => result == some 1 | .error _ => false
#guard match sourcePosition 5 3 with | .ok result => result == none | .error _ => false
#guard match sourcePosition 5 0 with | .error _ => true | .ok _ => false
#guard match sourcePosition 1 3 with | .error _ => true | .ok _ => false

/-- Find a one-based position by following its source positions back to the seed. -/
def letterAtPosition (seed : String) (position : Nat) : Except String Char :=
  let letters := seed.toList.toArray
  let rec trace (remaining current : Nat) : Except String Char := do
    let source ← sourcePosition letters.size current
    match source with
    | none =>
      match letters[current - 1]? with
      | some letter => pure letter
      | none => throw s!"Seed position {current} is out of bounds."
    | some previous =>
      match remaining with
      | 0 => throw "Source position search exceeded its step limit."
      | remaining + 1 => trace remaining previous
  -- Each source position is earlier, so at most `position` jumps are needed.
  trace position position

#guard match letterAtPosition "abcde" 12 with | .ok letter => letter == 'c' | .error _ => false
#guard match letterAtPosition "abcde" 3 with | .ok letter => letter == 'c' | .error _ => false
#guard match (List.range 8).mapM (fun offset => letterAtPosition "abcde" (60 + offset)) with
  | .ok letters => String.ofList letters == "dceacbed"
  | .error _ => false
#guard match letterAtPosition "" 1 with | .error _ => true | .ok _ => false
#guard match letterAtPosition "abcde" 0 with | .error _ => true | .ok _ => false
#guard match letterAtPosition "a" 3 with | .error _ => true | .ok _ => false

/-- Find the password; positions in the puzzle are one-based. -/
def getPassword (seed : String) (start length : Nat) : Except String String := do
  if seed.isEmpty then
    throw "The seed must not be empty."
  if start == 0 then
    throw "Positions start at 1."
  let letters ← (List.range length).mapM fun offset => letterAtPosition seed (start + offset)
  pure (String.ofList letters)

#guard match getPassword "abcde" 60 8 with
  | .ok password => password == "dceacbed"
  | .error _ => false
#guard match getPassword "abcde" (100000000000000 + 60) 8 with
  | .ok password => password == "edebcaac"
  | .error _ => false
#guard match getPassword "abcde" 4 4 with
  | .ok password => password == "deac"
  | .error _ => false
#guard match getPassword "abcde" 1 0 with
  | .ok password => password == ""
  | .error _ => false
#guard match getPassword "" 1 0 with | .error _ => true | .ok _ => false
#guard match getPassword "abcde" 0 0 with | .error _ => true | .ok _ => false
#guard match getPassword "a" 2 2 with | .error _ => true | .ok _ => false

end Aoc2026.Day08
