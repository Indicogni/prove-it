-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MissingArrow
The shell of a log tool reads standard input and hands the lines to the pure core `report`. This
version names the lines with `:=` where `demos/ShellWiring.lean` writes `←`. What is
`stdin.lines` before it runs, and what does Lean say when it reaches `report`?
-/
namespace MissingArrow

/-- The pure core: how many input lines there were, as text. -/
def report (lines : Array String) : String :=
  "lines: " ++ toString lines.size

def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines := stdin.lines
  IO.println (report lines)

end MissingArrow
