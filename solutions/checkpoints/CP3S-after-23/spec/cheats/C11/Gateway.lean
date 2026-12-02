-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Gateway
Checkpoint CP3-S, blank-page item (code). An API gateway looks up the backend for each request in
its routing table, and reserves memory pages for each request body. Part A: you write `spec`, what
any routing lookup must do, and prove it for the supplied `route`. Part B: you repair the page count,
which wraps at 64 bits, and prove the repair right for every size. The task is in `README.md` next
to this file.
-/
namespace Gateway

/-! ## Part A: the routing table -/

/-- The backend for route `r`: the first entry of the table, a list of `(route, backend)` pairs,
whose route is `r`; `none` when no entry has route `r`. -/
def route (r : Nat) : List (Nat × Nat) → Option Nat
  | [] => none
  | e :: rest => if e.1 = r then some e.2 else route r rest

-- >>> GAP s1 (checkpoint): sound, and complete, for every route and every table
def spec (f : Nat → List (Nat × Nat) → Option Nat) : Prop :=
  ∀ q : Nat × List (Nat × Nat),
    ∀ e ∈ q.2, e.1 = q.1 → ∃ e' ∈ q.2, e'.1 = q.1 ∧ f q.1 q.2 = some e'.2
-- <<< GAP s1

/-! ## Part B: pages for a request body -/

/-- The shipped page count: the number of 4096-byte pages that hold `n` bytes, rounded up. The sum
`n + 4095` is computed at 64 bits. -/
def pagesNaive (n : UInt64) : UInt64 := (n + 4095) / 4096

-- >>> GAP s2 (checkpoint): the page count at 64 bits, right for every size
def pages (n : UInt64) : UInt64 :=
  if 0 < n then (n - 1) / 4096 + 1 else 0
-- <<< GAP s2

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
theorem refOK (q : Nat × List (Nat × Nat)) :
    (route q.1 q.2 = none ∨ ∃ e ∈ q.2, e.1 = q.1 ∧ route q.1 q.2 = some e.2) ∧
      (∀ e ∈ q.2, e.1 = q.1 → route q.1 q.2 ≠ none) := by
  revert q
  intro q
  obtain ⟨r, t⟩ := q
  induction t with
  | nil => simp [route]
  | cons e rest ih =>
    by_cases h : e.1 = r
    · simp [route, h]
    · simp only [route, h]
      obtain ⟨ih1, ih2⟩ := ih
      constructor
      · rcases ih1 with h1 | ⟨e', he', h2⟩
        · exact Or.inl h1
        · exact Or.inr ⟨e', List.mem_cons.mpr (Or.inr he'), h2⟩
      · intro e' he' hr
        rcases List.mem_cons.mp he' with h3 | h3
        · subst h3
          exact absurd hr h
        · exact ih2 e' h3 hr
-- <<< GAP helpers

theorem spec_ref : spec route := by
  -- >>> GAP g1 (checkpoint): prove your statement for `route`
  intro q e he hr
  obtain ⟨h1, h2⟩ := refOK q
  rcases h1 with h | h
  · exact absurd h (h2 e he hr)
  · exact h
  -- <<< GAP g1

theorem pagesNaive_wraps : ∃ n : UInt64, (pagesNaive n).toNat * 4096 < n.toNat := by
  -- >>> GAP g2 (checkpoint): a size whose shipped page count is too small to hold it
  exact ⟨0xFFFF_FFFF_FFFF_FFFF, by decide⟩
  -- <<< GAP g2

theorem pages_toNat (n : UInt64) : (pages n).toNat = (n.toNat + 4095) / 4096 := by
  -- >>> GAP g3 (checkpoint): your page count is the true page count, for every 64-bit size
  have hn := UInt64.toNat_lt n
  have h0 : (0 : UInt64).toNat = 0 := rfl
  have h1 : (1 : UInt64).toNat = 1 := rfl
  have h4 : (4096 : UInt64).toNat = 4096 := rfl
  unfold pages
  split
  · next hpos =>
    rw [UInt64.lt_iff_toNat_lt, h0] at hpos
    have hle : (1 : UInt64) ≤ n := by
      rw [UInt64.le_iff_toNat_le, h1]
      omega
    rw [UInt64.toNat_add, UInt64.toNat_div, UInt64.toNat_sub_of_le n 1 hle, h1, h4]
    omega
  · next hpos =>
    rw [UInt64.lt_iff_toNat_lt, h0] at hpos
    rw [h0]
    omega
  -- <<< GAP g3

end Gateway
