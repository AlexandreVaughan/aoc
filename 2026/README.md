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

The executable prints `Example total: 6`. `lake build` also checks the examples
and proof in `Aoc2026/Example.lean`; a failed `#guard` or proof fails the build.

## Adding a puzzle

Create a module such as `Aoc2026/Day01.lean` and import it from `Aoc2026.lean`.
Put pure puzzle-solving functions and sample checks (`#guard`) in that module,
alongside any theorems you want to prove. Update `Main.lean` to run a solution
and read its input as needed. Keep puzzle input in a separate file rather than
embedding it in the solution.
