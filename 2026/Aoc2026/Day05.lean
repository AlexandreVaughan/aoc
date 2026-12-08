namespace Aoc2026.Day05

inductive Operation where
  | append (value : Nat)
  | multiply (factor : Nat)
  | divide (divisor : Nat)
  | replace (source target : Nat)
  | octal
  | backspace
  deriving BEq, Repr

abbrev OperationList := List Operation

def exampleButtons : OperationList :=
  [.append 9, .multiply 9, .divide 2,
   .replace 1 9, .octal, .backspace]

/-- Parse one bracketed button, such as `[*9]` or `[1->9]`. -/
def parseOperation (input : String) : Except String Operation := do
  let token := input.trimAscii.toString
  if !(token.startsWith "[" && token.endsWith "]") then
    throw s!"Invalid microwave button: '{token}'"
  let body := (token.drop 1).toString.dropEnd 1 |>.toString
  let parseNumber (text : String) : Except String Nat :=
    match text.toNat? with
    | some value => .ok value
    | none => .error s!"Invalid number in microwave button: '{token}'"
  if body == "oct" then return .octal
  if body == "bksp" then return .backspace
  if body.startsWith "*" then
    return .multiply (← parseNumber (body.drop 1).toString)
  if body.startsWith "/" then
    let divisor ← parseNumber (body.drop 1).toString
    if divisor == 0 then
      throw "Cannot divide the microwave display by zero."
    return .divide divisor
  match body.splitOn "->" with
  | [source, target] =>
    return .replace (← parseNumber source) (← parseNumber target)
  | [_] => return .append (← parseNumber body)
  | _ => throw s!"Invalid microwave button: '{token}'"

/-- Parse buttons separated by spaces, tabs, or line breaks. -/
def parseOperations (input : String) : Except String OperationList :=
  let tokens := (input.splitToList Char.isWhitespace).filter fun token => !token.isEmpty
  tokens.mapM parseOperation

#guard match parseOperations " [9] [*9]\t[/2]\r\n[1->9] [oct] [bksp]\n" with
  | .ok buttons => buttons == exampleButtons
  | .error _ => false
#guard match parseOperations "[12] [*11] [0->8]" with
  | .ok buttons => buttons == [.append 12, .multiply 11, .replace 0 8]
  | .error _ => false
#guard match parseOperations " \n\t" with
  | .ok buttons => buttons == []
  | .error _ => false
#guard (["9", "[9", "9]", "[]", "[*]", "[/0]", "[1->]", "[1->2->3]", "[oops]"].all
  fun token => match parseOperation token with
    | .error _ => true
    | .ok _ => false)

/-- Generate all sequences of at most three presses, including no presses. -/
def generateSequences (buttons : OperationList) : List OperationList :=
  let rec upTo : Nat → List OperationList
    | 0 => [[]]
    | presses + 1 =>
      let shorter := upTo presses
      [] :: buttons.flatMap (fun button =>
        shorter.map fun sequence => button :: sequence)
  upTo 3

#guard generateSequences [] == [[]]
#guard generateSequences [.append 9] ==
  [[], [.append 9], [.append 9, .append 9], [.append 9, .append 9, .append 9]]
#guard ((generateSequences [.append 9, .backspace]).filter
    fun sequence => sequence.length == 2) ==
  [[.append 9, .append 9], [.append 9, .backspace],
   [.backspace, .append 9], [.backspace, .backspace]]
#guard (generateSequences [.append 9, .backspace]).length == 15
#guard (generateSequences exampleButtons).length == 259

private def readDisplay (digits : String) : Except String Nat :=
  match digits.toNat? with
  | some value => .ok value
  | none => .error s!"Invalid microwave display: '{digits}'"

/-- Apply one button press. Division by zero is an error. -/
def applyOperation (state : Nat) (operation : Operation) : Except String Nat :=
  match operation with
  | .append value => readDisplay (toString state ++ toString value)
  | .multiply factor => .ok (state * factor)
  | .divide divisor =>
    if divisor == 0 then
      .error "Cannot divide the microwave display by zero."
    else
      .ok (state / divisor)
  | .replace source target =>
    readDisplay ((toString state).replace (toString source) (toString target))
  | .octal =>
    -- Octal digits are read back as decimal: 123 becomes the displayed number 173.
    readDisplay (String.ofList (Nat.toDigits 8 state))
  | .backspace => .ok (state / 10)

def runSequence (operations : OperationList) : Except String Nat :=
  operations.foldlM applyOperation 0

/-- Part 2: a press that would exceed four digits leaves the display unchanged. -/
def applyLimitedOperation (state : Nat) (operation : Operation) : Except String Nat := do
  let next ← applyOperation state operation
  pure (if next <= 9999 then next else state)

def runLimitedSequence (operations : OperationList) : Except String Nat :=
  operations.foldlM applyLimitedOperation 0

/-- Sum distinct four-digit display values reachable with any number of presses. -/
def sumAllReachable (buttons : OperationList) : Except String Nat := do
  let mut visited := (Array.replicate 10000 false).set! 0 true
  let mut pending := [0]
  let mut total := 0
  -- Each value is queued only once, so at most 10,000 states need exploring.
  for _ in [:10000] do
    match pending with
    | [] => return total
    | state :: rest =>
      pending := rest
      for button in buttons do
        let next ← applyLimitedOperation state button
        -- Starting at zero and rejecting overflow keeps every index below 10,000.
        if !visited[next]! then
          visited := visited.set! next true
          pending := next :: pending
          -- Count a value when first discovered, not each time it is reached.
          total := total + next
  return total

#guard match sumAllReachable exampleButtons with
  | .ok total => total == 35332647
  | .error _ => false
#guard match sumAllReachable [] with
  | .ok total => total == 0
  | .error _ => false
#guard match sumAllReachable [.append 1, .append 1, .backspace] with
  | .ok total => total == 1234
  | .error _ => false
#guard match sumAllReachable [.divide 0] with
  | .error message => message == "Cannot divide the microwave display by zero."
  | .ok _ => false

#guard match applyLimitedOperation 4096 (.multiply 2) with
  | .ok value => value == 8192
  | .error _ => false
#guard match applyLimitedOperation 8192 (.multiply 2) with
  | .ok value => value == 8192
  | .error _ => false
#guard match applyLimitedOperation 999 (.append 9) with
  | .ok value => value == 9999
  | .error _ => false
#guard match applyLimitedOperation 9999 (.append 9) with
  | .ok value => value == 9999
  | .error _ => false
#guard match applyLimitedOperation 9999 .octal with
  | .ok value => value == 9999
  | .error _ => false
#guard match runLimitedSequence [.append 8192, .multiply 2, .backspace] with
  | .ok value => value == 819
  | .error _ => false
#guard match applyLimitedOperation 8192 (.divide 0) with
  | .error message => message == "Cannot divide the microwave display by zero."
  | .ok _ => false

/-- Sum distinct values reachable with at most three button presses. -/
def sumReachable (buttons : OperationList) : Except String Nat := do
  let values ← (generateSequences buttons).mapM runSequence
  pure values.eraseDups.sum

#guard match runSequence [.append 9, .octal, .backspace] with
  | .ok value => value == 1
  | .error _ => false
#guard match runSequence [] with
  | .ok value => value == 0
  | .error _ => false
#guard match sumReachable exampleButtons with
  | .ok total => total == 4268
  | .error _ => false
#guard match sumReachable [] with
  | .ok total => total == 0
  | .error _ => false
#guard match sumReachable [.append 1, .append 1] with
  | .ok total => total == 123
  | .error _ => false
#guard match sumReachable [.divide 0] with
  | .error message => message == "Cannot divide the microwave display by zero."
  | .ok _ => false

private def produces (state : Nat) (operation : Operation) (expected : Nat) : Bool :=
  match applyOperation state operation with
  | .ok result => result == expected
  | .error _ => false

#guard produces 0 (.append 3) 3
#guard produces 3 (.append 3) 33
#guard produces 12 (.append 34) 1234
#guard produces 0 (.multiply 11) 0
#guard produces 123 (.multiply 11) 1353
#guard produces 118 (.divide 7) 16
#guard produces 16 (.divide 7) 2
#guard produces 101 (.replace 1 8) 808
#guard produces 0 (.replace 0 8) 8
#guard produces 101 (.replace 1 0) 0
#guard produces 123 .octal 173
#guard produces 173 .octal 255
#guard produces 0 .octal 0
#guard produces 26 .backspace 2
#guard produces 2 .backspace 0
#guard produces 0 .backspace 0
#guard match applyOperation 118 (.divide 0) with
  | .error _ => true
  | .ok _ => false

end Aoc2026.Day05
