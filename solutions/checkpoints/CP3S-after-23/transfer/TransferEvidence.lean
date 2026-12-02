-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TransferEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). Probe 1: a cache lookup that is proved
sound and still answers `none` for a key the cache holds. Probe 2: a structure whose proof field
`decide` refuses does not build. Checked by `./prove check` with `TransferEvidence.check.toml`.
-/
namespace TransferEvidence

/-! ## Probe 1 -/

/-- A cache: a list of (key, value) entries. -/
abbrev Cache := List (Nat × Nat)

/-- A lookup that only reads the newest entry: sound, and not complete. -/
def get (c : Cache) (k : Nat) : Option Nat :=
  match c with
  | [] => none
  | e :: _ => if e.1 = k then some e.2 else none

theorem get_sound (c : Cache) (k v : Nat) (h : get c k = some v) : (k, v) ∈ c := by
  cases c with
  | nil => simp [get] at h
  | cons e rest =>
    obtain ⟨a, b⟩ := e
    by_cases hk : a = k
    · subst hk
      simp [get] at h
      subst h
      simp
    · simp [get, hk] at h

/-- The example cache of the probe: 7 maps to 70, and 9 maps to 90 in an older entry. -/
def cache : Cache := [(7, 70), (9, 90)]

#guard get cache 7 == some 70
#guard get cache 9 == none
example : (9, 90) ∈ cache := by decide

/-! ## Probe 2 -/

/-- The rate limiter's per-tenant limits: a burst of at most one minute's worth of the rate. -/
structure Limits where
  rate : Nat
  burst : Nat
  fits : burst ≤ rate * 60

/--
error: Tactic `decide` proved that the proposition
  900 ≤ 10 * 60
is false
-/
#guard_msgs in
example : Limits := { rate := 10, burst := 900, fits := by decide }

/-- A tenant whose burst fits builds. -/
def tenantB : Limits := { rate := 10, burst := 600, fits := by decide }

end TransferEvidence
