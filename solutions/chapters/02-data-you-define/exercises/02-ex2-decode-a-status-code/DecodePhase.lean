-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecodePhase
An older service stores a session's phase as a number. You write `decode`, which turns the number
back into a `Phase`, and answers `none` for a number that is not a status code.
-/
namespace DecodePhase

/-- The phase a login session is in. Each constructor is one situation. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

-- To try your answer, add a line such as
--   example : decode 2 = some Phase.expired := rfl
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.
-- Lean accepts that line when both sides compute to the same value. (`#eval decode 2` cannot print
-- its answer yet. The printer for `Option` asks for a printer for `Phase`, and `#eval` builds one
-- on the spot only when the outer type is one you defined; here the outer type is `Option`. With no
-- printer found, `#eval` falls back to running the value as a computation, and the error you see
-- is that fallback's. Lesson 02-05 explains the search and gives `Phase` the printer it needs.)

/-- The status codes of the older service: 0 is signed out, 1 active, 2 expired and 3 revoked.
Every other number is not a status code. -/
def decode (code : Nat) : Option Phase :=
  -- >>> GAP g1 (core): some phase for each code from 0 to 3, and none for every other number
  if code == 0 then some Phase.signedOut
  else if code == 1 then some Phase.active
  else if code == 2 then some Phase.expired
  else if code == 3 then some Phase.revoked
  else none
  -- <<< GAP g1

end DecodePhase
