-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryCodes
Core exercise (code lens) for lesson 10-02. `decide` proves closed facts about the retry list.
The second theorem asks the same fact about one status `s`, a variable, and `decide` does not
take a goal with a variable in it. It leaves out the client that sends the requests.
-/
namespace RetryCodes

/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat
  deriving DecidableEq

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

/-- Retry a request exactly when its status is on the list. -/
def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false

/-- Worked: one closed question about one status. -/
theorem shouldRetry_503 : shouldRetry ⟨503⟩ = true := by
  decide

/-- Every status on the list has a code below 600. -/
theorem codes_below_600 : ∀ s ∈ retryable, s.code < 600 := by
  -- >>> GAP g1 (core): every entry of the fixed list has a code below 600.
  sorry -- GAP
  -- <<< GAP g1

/-- The changed statement: one status `s`, known to be on the list. -/
theorem code_below_600 (s : Status) (h : s ∈ retryable) : s.code < 600 := by
  -- >>> GAP g2 (core): this s, which is on the list, has a code below 600.
  sorry -- GAP
  -- <<< GAP g2

/-- Witness: `code_below_600` at the status 503, which is on the list. -/
theorem code_below_600_witness : (⟨503⟩ : Status).code < 600 :=
  code_below_600 ⟨503⟩ (by decide)

end RetryCodes
