# Advent of Code 2026 in Lean

This is a Lean 4 project for learning both programming and proving while solving
Advent of Code puzzles. It uses only Lean's standard library.

## Setup

Install [Lean and elan](https://lean-lang.org/install/) and the Lean 4 VS Code
extension. Open this `2026` folder in VS Code. Elan installs the version pinned
in `lean-toolchain` when a Lean command is first run.

From PowerShell:

```powershell
cd 2026
lake build
lake exe aoc2026
```

The executable reads `Aoc2026/day1.txt` through `Aoc2026/day7.txt` relative to
the `2026` folder. It
prints both Day 1 scores, the original and rearranged Day 2 distances, the
Day 3 square counts, and the Day 4 instruction totals for separate barcodes
and for the combined barcode, and the Day 5 sum of distinct numbers reachable
with at most three button presses and with unlimited presses on a four-digit display,
followed by the Day 6 center light ID and the oriented coordinates of light 2026,
the Day 7 shovel and X coordinates, and both Day 8 passwords. Day 8 uses the
puzzle parameters embedded in `Main.lean`, adding `100000000000000` to the
password start for part 2.
Day 1 expects one non-negative integer ID per line; blank lines are ignored.
Invalid IDs, fewer than three distinct IDs, or invalid Day 2 waypoint letters
are errors. Day 3 expects equally wide rows of `#` and `.` characters; invalid
characters or uneven row widths are errors. Day 4 expects one barcode per line
using `r`, `o`, `y`, `g`, `b`, `v`, and `?`; blank lines are ignored and
invalid characters are errors.
For Day 4 part 2, the line breaks are removed to make one barcode.
Day 5 expects whitespace-separated buttons such as `[9]`, `[*9]`, `[/2]`,
`[1->9]`, `[oct]`, and `[bksp]`. Invalid buttons and division by zero are errors.
Day 6 expects lines such as `5-7,6,2` describing undirected connections between
non-negative light IDs. Blank lines are ignored; malformed lines and an empty
graph are errors. The center search assumes a connected graph; the coordinate
search assumes a connected square grid and uses the puzzle's three known positions.
Day 7 expects one location instruction per line; blank lines are ignored.
Relative instructions can be resolved in either direction, and a midpoint
instruction can resolve either endpoint from the midpoint and the other endpoint.
Malformed instructions and conflicting coordinates are errors. Instructions
unresolved by direct inference are reported; the program fails if the shovel
cannot be resolved.
For X, the program combines the location equations exactly and reports an error
if the coordinates are inconsistent or not uniquely determined.

`lake build` also checks the examples and proofs in the imported modules; a
failed `#guard` or proof fails the build.

## Adding a puzzle

Create a module such as `Aoc2026/Day04.lean` and import it from `Aoc2026.lean`.
Put pure puzzle-solving functions and sample checks (`#guard`) in that module,
alongside any theorems you want to prove. Update `Main.lean` to run a solution
and read its input as needed. Keep puzzle input in a separate file rather than
embedding it in the solution.
