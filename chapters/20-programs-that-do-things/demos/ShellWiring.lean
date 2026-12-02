-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShellWiring
A program split in two: `report` is the pure core, a function from the input lines to the text
to print; `runWith` is the shell, which reads standard input and prints. Which of these facts
can a theorem state and prove: that `main` hands its input to `report`, or that `main` prints
the right text?
-/
namespace ShellWiring

/-- The pure core: how many input lines there were, as text. -/
def report (lines : Array String) : String :=
  "lines: " ++ toString lines.size

/-- The shell: read every line of standard input, then print what `core` makes of them. -/
def runWith (core : Array String → String) : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  IO.println (core lines)

def main : IO Unit := runWith report

/-- `main` is the shell wrapped around `report`, as a definition, checked by `rfl`. -/
theorem main_uses_report : main = runWith report := rfl

/-- info: "lines: 3" -/
#guard_msgs in
#eval report #["GET /", "GET /health", "POST /login"]

end ShellWiring
