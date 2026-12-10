-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeadBranch
Lesson 43-01: a macro `oops!` that stands for a term that cannot have a type, used only in the
branch of an `if` that no input ever takes. Nothing in this file runs `neverOops`. The sidecar
`DeadBranch.check.toml` records what Lean reports.
-/
namespace DeadBranch

/-- `oops!` stands for `1 + "one"`: a number plus a string. -/
macro "oops!" : term => `(1 + "one")

def neverOops (n : Nat) : Nat :=
  if n = n then n else oops!

end DeadBranch
