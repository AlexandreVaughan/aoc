namespace Aoc2026.Day02

inductive Color where
  | red | orange | yellow | green | blue | violet
  deriving BEq, ReflBEq, LawfulBEq

def parseColor (letter : Char) : Except String Color :=
  match letter with
  | 'r' => .ok .red
  | 'o' => .ok .orange
  | 'y' => .ok .yellow
  | 'g' => .ok .green
  | 'b' => .ok .blue
  | 'v' => .ok .violet
  | _ => .error s!"Invalid waypoint: '{letter}'"

def parseProgram (input : String) : Except String (List Color) :=
  input.trimAscii.toString.toList.mapM parseColor

#guard match parseProgram "obbvb\r\n" with
  | .ok colors => colors == [.orange, .blue, .blue, .violet, .blue]
  | .error _ => false
#guard match parseProgram "rx" with
  | .error message => message == "Invalid waypoint: 'x'"
  | .ok _ => false
#guard match parseProgram "" with
  | .ok colors => colors == []
  | .error _ => false

def position (color : Color) : Nat :=
  match color with
  | .red => 0
  | .orange => 1
  | .yellow => 2
  | .green => 3
  | .blue => 4
  | .violet => 5

def distance (current target : Color) : Nat :=
  let steps := (position target + 6 - position current) % 6
  if steps == 0 then 6 else steps

#guard distance .red .orange == 1
#guard distance .orange .blue == 3
#guard distance .blue .blue == 6
#guard distance .violet .blue == 5
#guard distance .violet .red == 1

def fartherColor (current first second : Color) : Color :=
  if distance current first >= distance current second then first else second

#guard fartherColor .orange .orange .red == .orange
#guard fartherColor .orange .yellow .red == .red
#guard fartherColor .violet .red .blue == .blue
#guard fartherColor .red .blue .blue == .blue

def bestNext (current : Color) (remaining : List Color) : Option Color :=
  match remaining with
  | [] => none
  | first :: rest => some (rest.foldl (fartherColor current) first)

#guard bestNext .red [.yellow, .blue, .red] == some .red
#guard bestNext .red [.yellow, .blue] == some .blue
#guard bestNext .orange [.red] == some .red
#guard bestNext .red [] == none

def removeInstruction (chosen : Color) (remaining : List Color) : List Color :=
  remaining.erase chosen

#guard removeInstruction .red [.red, .blue, .red] == [.blue, .red]
#guard removeInstruction .yellow [.red, .blue] == [.red, .blue]
#guard removeInstruction .red [] == []

theorem bestNext_result_is_in_remaining (current chosen : Color) (remaining : List Color)
    (h : bestNext current remaining = some chosen) : chosen ∈ remaining := by
  cases remaining with
  | nil => simp [bestNext] at h
  | cons first rest =>
    simp only [bestNext, Option.some.injEq] at h
    rw [← h]
    apply List.foldlRecOn (motive := fun color => color ∈ first :: rest)
    · simp
    · intro best bestMem candidate candidateMem
      unfold fartherColor
      split
      · exact bestMem
      · exact List.mem_cons_of_mem _ candidateMem

-- the proof is needed there because lean won't allow a recursive def
-- without proving it can terminate. we could use partial def and get rid of
-- the proof (alll the part after termination_by) ensures that the recursive call decreases the length of the remaining list, which guarantees termination.
def rearrangeFrom (current : Color) (remaining : List Color) : List Color :=
  match _h : bestNext current remaining with
  | none => []
  | some chosen =>
    chosen :: rearrangeFrom chosen (removeInstruction chosen remaining)
termination_by remaining.length
decreasing_by
  have chosenIsInRemaining := bestNext_result_is_in_remaining current chosen remaining _h
  have len := List.length_erase_of_mem chosenIsInRemaining
  have positive := List.length_pos_of_mem chosenIsInRemaining
  simp only [removeInstruction]
  omega

def rearrange (program : List Color) : List Color :=
  rearrangeFrom .red program

#guard rearrange [.red, .yellow, .blue, .red, .yellow, .blue] ==
  [.red, .red, .blue, .blue, .yellow, .yellow]
#guard rearrange [] == []

def totalDistance (program : List Color) : Nat :=
  let final := program.foldl
    (fun (state : Color × Nat) target =>
      (target, state.2 + distance state.1 target))
    (Color.red, 0)
  final.2

#guard totalDistance [] == 0
#guard totalDistance [.orange, .blue, .blue, .violet, .blue] == 16
#guard totalDistance [.red, .orange, .yellow, .green, .blue, .violet] == 11
#guard totalDistance [.violet, .blue, .green, .yellow, .orange, .red] == 30
#guard totalDistance [.violet, .violet, .violet, .violet, .violet, .violet] == 35
#guard match parseProgram "obbvb\n" with
  | .ok program => totalDistance program == 16
  | .error _ => false
#guard match parseProgram "rybryb" with
  | .ok program => totalDistance (rearrange program) == 32
  | .error _ => false
#guard match parseProgram "vrvbvg" with
  | .ok program => totalDistance (rearrange program) == 33
  | .error _ => false
#guard match parseProgram "groovyyoyo" with
  | .ok program => totalDistance (rearrange program) == 55
  | .error _ => false
#guard match parseProgram "roygbvroygbvroygbv" with
  | .ok program => totalDistance (rearrange program) == 103
  | .error _ => false

end Aoc2026.Day02
