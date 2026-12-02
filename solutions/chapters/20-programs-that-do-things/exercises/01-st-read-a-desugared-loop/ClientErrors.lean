-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClientErrors
Read-the-state item 20-01-st. A status code from 400 to 499 is a client error: the request was
wrong, for example a page that does not exist (404). `firstClientError` returns the first one in a
log, with an early `return`. The `#print` line shows what Lean made of that loop; read it, answer
the questions in `ANSWERS.toml`, then write `lastClientError`.
-/
namespace ClientErrors

/-- The first client error in `codes`, or `none` when there is none. -/
def firstClientError (codes : Array Nat) : Option Nat := Id.run do
  for c in codes do
    if 400 ≤ c ∧ c < 500 then return some c
  return none

-- Put the cursor at the end of this line and read the Infoview.
#print firstClientError

/-- The last client error in `codes`, or `none` when there is none. Can a loop that must see every
element use an early `return`? What does it carry from one pass to the next instead? -/
def lastClientError (codes : Array Nat) : Option Nat :=
  -- >>> GAP g1 (read-state): Id.run do, a let mut holding the last client error seen, a for loop
  Id.run do
    let mut last := none
    for c in codes do
      if 400 ≤ c ∧ c < 500 then last := some c
    return last
  -- <<< GAP g1

end ClientErrors
