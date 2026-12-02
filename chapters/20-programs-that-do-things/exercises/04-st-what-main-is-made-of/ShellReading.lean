-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShellReading
Read-the-state item 20-04-st. A log tool in two parts: two pure functions make the text, and a
shell reads standard input and prints. This one prints on two outputs: a report on standard output
and a complaint on standard error. Which function produces which output, what is at the bottom of
the printing, and what does an axiom list say about it?
-/
namespace ShellReading

/-- The report for standard output: how many lines arrived. -/
def report (lines : Array String) : String :=
  "lines: " ++ toString lines.size

/-- The complaint for standard error: how many of the lines were blank. -/
def complaint (lines : Array String) : String :=
  "blank lines: " ++ toString (lines.filter (· == "")).size

/-- The shell: read every line of standard input, then print `out` of the lines with
`IO.println` and `err` of the lines with `IO.eprintln`. -/
def runWith (out err : Array String → String) : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  IO.println (out lines)
  IO.eprintln (err lines)

/-- The tool as the build runs it. -/
def tool : IO Unit := runWith report complaint

/-- The program. -/
def main : IO Unit := tool

-- The first step down from `IO.eprintln`: what does it call?
#print IO.eprintln

/-- How is `main` built from the shell and the two pure functions? -/
-- >>> GAP g1 (read-state): the two sides are equal by unfolding definitions.
theorem main_wiring : main = runWith report complaint := by
  sorry -- GAP
-- <<< GAP g1

#guard report #["GET / 200 512", "", "GET /x 404 120"] = "lines: 3"
#guard complaint #["GET / 200 512", "", "GET /x 404 120"] = "blank lines: 1"

end ShellReading
