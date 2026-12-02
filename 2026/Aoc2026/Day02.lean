namespace Aoc2026.Day02

inductive Color where
  | red | orange | yellow | green | blue | violet
  deriving BEq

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

end Aoc2026.Day02
