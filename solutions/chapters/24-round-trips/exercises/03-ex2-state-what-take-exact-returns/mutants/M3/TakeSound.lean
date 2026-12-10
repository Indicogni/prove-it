-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeSound
Core for lesson 24-03. A stream decoder reads each payload with a take function: given a count
`n` and the bytes, it answers with a chunk and the bytes after it, or `none`. You write `Sound take`,
what every answer of such a function must be, and prove it for the service's reader `takePayload`.
The check runs your statement on wrong take functions a teammate might write: it must be false for
each of them. The file says nothing about when a take function answers `none`.
-/
namespace TakeSound

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- The service's payload reader. It refuses a count of 256 or more before it reads anything (a
guard against oversized requests), and otherwise reads exactly `n` bytes with `takeExact`. -/
def takePayload (n : Nat) (bytes : List UInt8) : Option (List UInt8 × List UInt8) :=
  if n < 256 then (takeExact n bytes).map (fun r => (r.1.reverse, r.2)) else none

/-- A few (count, bytes) pairs to try a statement on with `./prove mutate`. The check uses its own
list. -/
def inputs : List (Nat × List UInt8) := [(0, []), (2, [7, 8, 9]), (5, [7, 8])]

/-- When `takeExact` answers, the chunk has `n` items, and the chunk followed by the rest is the
input. (The lesson's lab proves it step by step.) -/
theorem takeExact_sound {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
  induction n generalizing xs chunk with
  | zero =>
    simp only [takeExact] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    exact ⟨rfl, rfl⟩
  | succ n ih =>
    cases xs with
    | nil => contradiction
    | cons x tl =>
      simp only [takeExact] at h
      split at h
      · rename_i c r heq
        injection h with hpair
        injection hpair with h1 h2
        subst h1 h2
        obtain ⟨hl, ha⟩ := ih tl c heq
        rw [← ha]
        exact ⟨by rw [List.length_cons, hl], rfl⟩
      · contradiction

-- >>> GAP helpers (core): lemmas of your own, if your proof needs them.
-- <<< GAP helpers

-- >>> GAP s1 (core): every answer of take, for every count and every byte string you give it.
def Sound (take : Nat → List UInt8 → Option (List UInt8 × List UInt8)) : Prop :=
  ∀ c : Nat × List UInt8, ∀ r ∈ take c.1 c.2, r.1.length = c.1 ∧ r.1 ++ r.2 = c.2
-- <<< GAP s1

/-- `takePayload` meets your statement. -/
theorem sound_takePayload : Sound takePayload := by
  -- >>> GAP g1 (core): takePayload meets your statement.
  intro c r hr
  unfold takePayload at hr
  split at hr
  · exact takeExact_sound c.1 c.2 r.1 r.2 hr
  · contradiction
  -- <<< GAP g1

end TakeSound
