import Std

namespace Aoc2026.Day06

/-- In an undirected graph, each connection should appear at both endpoints. -/
abbrev Graph := Std.HashMap Nat (List Nat)

/-- Coordinates in the temporary grid, measured from a chosen corner. -/
abbrev Coordinates := Nat × Nat

/-- A placement associates each light ID with its temporary coordinates. -/
abbrev Positions := Std.HashMap Nat Coordinates

def Graph.findNode (graph : Graph) (id : Nat) : Option (List Nat) :=
  graph.get? id


/-- Add one direction of an edge, creating the node if necessary. -/
private def Graph.addDirectedEdge (graph : Graph) (id neighbor : Nat) : Graph :=
  match graph.findNode id with
  | none => graph.insert id [neighbor]
  | some neighbors =>
    if neighbors.contains neighbor then graph
    else graph.insert id (neighbor :: neighbors)

/-- Add an undirected connection, creating missing nodes. -/
def Graph.addConnection (graph : Graph) (first second : Nat) : Graph :=
  (graph.addDirectedEdge first second).addDirectedEdge second first

private def parseNodeId (text : String) : Except String Nat :=
  let text := text.trimAscii.toString
  match text.toNat? with
  | some id => .ok id
  | none => .error s!"Invalid light ID: '{text}'"

private def parseConnections (graph : Graph) (line : String) : Except String Graph := do
  match line.splitOn "-" with
  | [source, targets] =>
    let id ← parseNodeId source
    let neighbors ← (targets.splitOn ",").mapM parseNodeId
    pure (neighbors.foldl (fun graph neighbor => graph.addConnection id neighbor) graph)
  | _ => throw s!"Invalid connection line: '{line}'"

/-- Parse an instruction manual, ignoring blank lines. -/
def parseGraph (input : String) : Except String Graph :=
  let lines := (input.splitOn "\n").map fun line => line.trimAscii.toString
  let lines := lines.filter fun line => !line.isEmpty
  lines.foldlM parseConnections Std.HashMap.emptyWithCapacity

/-- Process the queue in order, with one unit of fuel for each possible node. -/
private def searchDistances (graph : Graph) (remaining : Nat)
    (queue : Array (Nat × Nat)) (head : Nat) (distances : Std.HashMap Nat Nat) :
    Except String (Std.HashMap Nat Nat) := do
  match queue[head]? with
  | none => return distances
  | some (node, distance) =>
    match remaining with
    | 0 => throw "BFS exhausted its node limit."
    | remaining + 1 =>
      let neighbors ← match graph.findNode node with
        | none => throw s!"Node {node} is not in the graph."
        | some neighbors => pure neighbors
      let (distances, queue) ← neighbors.foldlM (fun (distances, queue) neighbor => do
        if (graph.findNode neighbor).isNone then
          throw s!"Node {node} refers to missing neighbor {neighbor}."
        if (distances.get? neighbor).isNone then
          -- Mark on enqueue so no node enters the queue twice.
          pure (distances.insert neighbor (distance + 1), queue.push (neighbor, distance + 1))
        else
          pure (distances, queue)) (distances, queue)
      searchDistances graph remaining queue (head + 1) distances

/-- Find shortest distances from `start` to all reachable nodes using BFS. -/
def Graph.distancesFrom (graph : Graph) (start : Nat) : Except String (Std.HashMap Nat Nat) := do
  if (graph.findNode start).isNone then
    throw s!"Starting node {start} is not in the graph."
  let distances : Std.HashMap Nat Nat := Std.HashMap.emptyWithCapacity.insert start 0
  searchDistances graph graph.size #[(start, 0)] 0 distances

/-- Find the distance to the farthest node reachable from `start`. -/
def Graph.maxDistanceFrom (graph : Graph) (start : Nat) : Except String Nat := do
  let distances ← graph.distancesFrom start
  pure (distances.fold (fun largest _ distance => max largest distance) 0)

/-- Find a node with the smallest maximum distance.
    Assumes the graph is connected, as in the puzzle's grid. -/
def Graph.findCenter (graph : Graph) : Except String (Option Nat) := do
  let best ← graph.foldM (fun (best : Option (Nat × Nat)) id _ => do
    let distance ← graph.maxDistanceFrom id
    match best with
    | none => pure (some (id, distance))
    | some (_, bestDistance) =>
      if distance < bestDistance then pure (some (id, distance))
      else pure best) none
  pure (best.map Prod.fst)

private def Graph.isCorner (graph : Graph) (id : Nat) : Bool :=
  match graph.findNode id with
  | none => false
  | some neighbors => neighbors.length = 2

example (x : Option Nat) (h : x = none) :
    (match x with
     | none => 0
     | some _ => 1) = 0 := by
  rw [h]

theorem missingNode_notCorner (graph : Graph) (id : Nat)
    (missing : graph.findNode id =none) : graph.isCorner id = false := by
  unfold Graph.isCorner
  rw [missing]

theorem twoNeighbors_isCorner (graph : Graph) (id a b : Nat)
    (found : graph.findNode id = some [a, b]) :
    graph.isCorner id = true := by
  unfold Graph.isCorner
  rw [found]
  rfl

theorem lengthTwo_isCorner (graph : Graph) (id : Nat)
    (neighbors : List Nat)
    (found : graph.findNode id = some neighbors)
    (two : neighbors.length = 2) :
    graph.isCorner id = true := by
  unfold Graph.isCorner
  rw [found]
  change decide (neighbors.length = 2) = true
  rw [two]
  rfl

theorem twoNeighbors_isCorner_again (graph : Graph) (id a b : Nat)
    (found : graph.findNode id = some [a, b]) :
    graph.isCorner id = true := by
  apply lengthTwo_isCorner
  rw [found]
  rfl



def Graph.findFirstCorner (graph : Graph) : Option Nat :=
  graph.keys.find? (fun id => graph.isCorner id)

/-- Assign temporary coordinates from a corner of a connected square grid.
    Either adjacent corner may become the x-axis; the placement is unoriented.
    For a grid of side length L, if d is the distance from the origin and dx
    is the distance from the x-axis corner:
        d  = x + y
        dx = (L - x) + y
        x  = (d - dx + L) / 2
    The same idea gives y. Either adjacent corner can become the x-axis,
    so the placement is still unoriented.
    -/
def Graph.coordinatesFrom (graph : Graph) (origin : Nat) : Except String Positions := do
  if !graph.isCorner origin then
    throw s!"Light {origin} is not a corner."
  let fromOrigin ← graph.distancesFrom origin
  if fromOrigin.size != graph.size then
    throw "The graph is not connected."
  let diameter := fromOrigin.fold (fun largest _ distance => max largest distance) 0
  if diameter == 0 || diameter % 2 != 0 then
    throw "The graph does not have the expected square-grid distances."
  let side := diameter / 2
  let adjacentCorners := graph.keys.filter fun id =>
    graph.isCorner id && fromOrigin.get? id == some side
  match adjacentCorners with
  | [xCorner, yCorner] =>
    let fromX ← graph.distancesFrom xCorner
    let fromY ← graph.distancesFrom yCorner
    fromOrigin.foldM (fun (positions : Positions) id distance => do
      let some dx := fromX.get? id | throw s!"Light {id} is unreachable from the x corner."
      let some dy := fromY.get? id | throw s!"Light {id} is unreachable from the y corner."
      -- For an origin distance d, d - dx + side = 2*x (and similarly for y).
      if distance + side < dx || distance + side < dy then
        throw s!"Invalid corner distances for light {id}."
      let twiceX := distance + side - dx
      let twiceY := distance + side - dy
      if twiceX % 2 != 0 || twiceY % 2 != 0 ||
          twiceX > 2 * side || twiceY > 2 * side then
        throw s!"Invalid corner distances for light {id}."
      pure (positions.insert id (twiceX / 2, twiceY / 2))) Std.HashMap.emptyWithCapacity
  | _ => throw "Expected two corners adjacent to the origin corner."

/-- The transformed x- and y-axis directions and the translation. -/
structure Transformation where
  xAxis : Int × Int
  yAxis : Int × Int
  translation : Int × Int
  deriving BEq, Repr

/-- Rotate or reflect a temporary coordinate, then translate it. -/
def Transformation.apply (transformation : Transformation) (point : Coordinates) : Int × Int :=
  let (x, y) := point
  let (xx, xy) := transformation.xAxis
  let (yx, yy) := transformation.yAxis
  let (tx, ty) := transformation.translation
  ((x : Int) * xx + (y : Int) * yx + tx,
   (x : Int) * xy + (y : Int) * yy + ty)

-- Each pair describes where the temporary x- and y-axis unit vectors point.
private def orientations : List ((Int × Int) × (Int × Int)) :=
  [((1, 0), (0, 1)), ((0, 1), (-1, 0)),
   ((-1, 0), (0, -1)), ((0, -1), (1, 0)),
   ((-1, 0), (0, 1)), ((1, 0), (0, -1)),
   ((0, 1), (1, 0)), ((0, -1), (-1, 0))]

/-- Find the unique orientation and translation matching the known light positions. -/
def findTransformation (positions : Positions) (anchors : List (Nat × (Int × Int))) :
    Except String Transformation := do
  let known ← anchors.mapM fun (id, actual) => do
    let some temporary := positions.get? id | throw s!"Light {id} has no temporary coordinates."
    pure (temporary, actual)
  match known with
  | [] => throw "At least one known light position is required."
  | (first, target) :: _ =>
    let candidates := orientations.filterMap fun (xAxis, yAxis) =>
      let orientation : Transformation := ⟨xAxis, yAxis, (0, 0)⟩
      let (x, y) := orientation.apply first
      let translation := (target.1 - x, target.2 - y)
      let transformation : Transformation := ⟨xAxis, yAxis, translation⟩
      if known.all (fun (temporary, actual) => transformation.apply temporary == actual) then
        some transformation
      else none
    match candidates with
    | [transformation] => pure transformation
    | [] => throw "No transformation matches the known light positions."
    | _ => throw "The known light positions do not determine a unique transformation."

private def exampleGraph : Graph :=
  (Std.HashMap.emptyWithCapacity.insert 7 [8]).insert 8 [7]

#guard exampleGraph.findNode 8 == some [7]
#guard exampleGraph.findNode 9 == none
#guard (Graph.findNode Std.HashMap.emptyWithCapacity 7) == none
private def connectedGraph : Graph :=
  Graph.addConnection Std.HashMap.emptyWithCapacity 7 8

#guard connectedGraph.findNode 7 == some [8]
#guard connectedGraph.findNode 8 == some [7]
#guard (connectedGraph.addConnection 8 7).findNode 7 == some [8]
#guard (connectedGraph.addConnection 8 7).findNode 8 == some [7]
#guard (connectedGraph.addConnection 7 9).findNode 7 == some [9, 8]
#guard (connectedGraph.addConnection 7 9).findNode 9 == some [7]
#guard (connectedGraph.addConnection 7 7).findNode 7 == some [7, 8]

private def gridExample : Graph :=
  let edges := [(4, 9), (9, 2), (1, 6), (6, 5), (3, 8), (8, 7),
    (4, 1), (1, 3), (9, 6), (6, 8), (2, 5), (5, 7)]
  edges.foldl (fun graph (a, b) => graph.addConnection a b) Std.HashMap.emptyWithCapacity

#guard match gridExample.coordinatesFrom 4 with
  | .error _ => false
  | .ok positions =>
    match findTransformation positions [(1, (11, 20)), (2, (10, 22)), (3, (12, 20))] with
    | .error _ => false
    | .ok transformation =>
      match positions.get? 7 with
      | some point => transformation.apply point == (12, 22)
      | none => false

private def orientationTestPositions : Positions :=
  ((Std.HashMap.emptyWithCapacity.insert 1 (0, 0)).insert 2 (1, 0)).insert 3 (0, 1)

#guard orientations.all fun (xAxis, yAxis) =>
  let expected : Transformation := ⟨xAxis, yAxis, (-7, 12)⟩
  let anchors := [(1, expected.apply (0, 0)), (2, expected.apply (1, 0)),
    (3, expected.apply (0, 1))]
  match findTransformation orientationTestPositions anchors with
  | .ok result => result == expected
  | .error _ => false
#guard match findTransformation orientationTestPositions [(4, (0, 0))] with
  | .error _ => true
  | .ok _ => false
#guard match findTransformation orientationTestPositions [(1, (0, 0))] with
  | .error _ => true
  | .ok _ => false
#guard match findTransformation orientationTestPositions
    [(1, (0, 0)), (2, (5, 0)), (3, (0, 1))] with
  | .error _ => true
  | .ok _ => false

#guard gridExample.isCorner 4 == true
#guard gridExample.isCorner 9 == false
#guard gridExample.isCorner 7 == true
#guard match gridExample.findFirstCorner with
  | some id => gridExample.isCorner id
  | none => false

#guard match gridExample.coordinatesFrom 4 with
  | .ok positions =>
    positions.size == 9 && positions.get? 4 == some (0, 0) &&
      positions.get? 6 == some (1, 1) && positions.get? 7 == some (2, 2) &&
      ((positions.get? 2 == some (2, 0) && positions.get? 3 == some (0, 2) &&
        positions.get? 9 == some (1, 0) && positions.get? 1 == some (0, 1) &&
        positions.get? 5 == some (2, 1) && positions.get? 8 == some (1, 2)) ||
       (positions.get? 2 == some (0, 2) && positions.get? 3 == some (2, 0) &&
        positions.get? 9 == some (0, 1) && positions.get? 1 == some (1, 0) &&
        positions.get? 5 == some (1, 2) && positions.get? 8 == some (2, 1)))
  | .error _ => false
#guard match gridExample.findFirstCorner with
  | some corner => match gridExample.coordinatesFrom corner with
    | .ok positions => positions.get? corner == some (0, 0)
    | .error _ => false
  | none => false
#guard match gridExample.coordinatesFrom 6 with
  | .error _ => true
  | .ok _ => false
#guard match Graph.coordinatesFrom (gridExample.insert 10 []) 4 with
  | .error _ => true
  | .ok _ => false

#guard match parseGraph "7-8\r\n6-9,8\r\n1-4,6\r\n5-7,6,2\r\n9-2,4\r\n3-1\r\n8-3\r\n" with
  | .ok graph =>
    graph.size == 9 && match graph.findCenter with
      | .ok center => center == some 6
      | .error _ => false
  | .error _ => false
#guard match parseGraph " 7 - 8, 8 \n8-7\n\n" with
  | .ok graph => graph.findNode 7 == some [8] && graph.findNode 8 == some [7]
  | .error _ => false
#guard match parseGraph "" with
  | .ok graph => graph.size == 0
  | .error _ => false
#guard (["7", "7-", "-8", "7-8,", "7-8-x", "x-8"].all fun input =>
  match parseGraph input with
  | .error _ => true
  | .ok _ => false)

#guard match gridExample.distancesFrom 6 with
  | .ok distances =>
    distances.size == 9 && distances.get? 6 == some 0 &&
      distances.get? 9 == some 1 && distances.get? 4 == some 2 &&
      distances.get? 7 == some 2
  | .error _ => false
#guard match gridExample.distancesFrom 4 with
  | .ok distances => distances.get? 6 == some 2 && distances.get? 7 == some 4
  | .error _ => false
#guard match gridExample.maxDistanceFrom 6 with
  | .ok distance => distance == 2
  | .error _ => false
#guard match gridExample.maxDistanceFrom 4 with
  | .ok distance => distance == 4
  | .error _ => false
#guard match gridExample.findCenter with
  | .ok center => center == some 6
  | .error _ => false
#guard match Graph.findCenter Std.HashMap.emptyWithCapacity with
  | .ok center => center == none
  | .error _ => false
#guard match Graph.findCenter (Std.HashMap.emptyWithCapacity.insert 42 []) with
  | .ok center => center == some 42
  | .error _ => false
#guard match Graph.findCenter (Std.HashMap.emptyWithCapacity.insert 1 [2]) with
  | .error _ => true
  | .ok _ => false
#guard match connectedGraph.maxDistanceFrom 9 with
  | .error _ => true
  | .ok _ => false
#guard match connectedGraph.distancesFrom 9 with
  | .error _ => true
  | .ok _ => false
#guard match Graph.distancesFrom (exampleGraph.insert 9 []) 7 with
  | .ok distances => distances.size == 2 && (distances.get? 9).isNone
  | .error _ => false
#guard match Graph.distancesFrom (Std.HashMap.emptyWithCapacity.insert 1 [2]) 1 with
  | .error _ => true
  | .ok _ => false

end Aoc2026.Day06
