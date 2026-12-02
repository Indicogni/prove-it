-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CompatibleVersions
Core 20-02-ex2. A package resolver treats two releases as compatible when their major and minor
numbers agree: a patch release changes no interface. Someone wrote that rule as `==`. Is this `==`
the same relation as `=`, and what happens to `contains` and `∈` when it is not? Nothing here
models the rest of semantic versioning (pre-releases, build tags, ranges).
-/
namespace CompatibleVersions

/-- A release number `major.minor.patch`, such as 1.4.2. -/
structure Version where
  major : Nat
  minor : Nat
  patch : Nat
  deriving Repr

/-- Compatible releases: same major and minor number; the patch number is ignored. -/
instance : BEq Version where
  beq a b := a.major == b.major && a.minor == b.minor

/-- Release 1.4.2 and release 1.4.7 are different releases. -/
theorem compat_ne : (⟨1, 4, 2⟩ : Version) ≠ ⟨1, 4, 7⟩ := by
  -- >>> GAP g1 (core): assume they are equal; the patch numbers clash.
  intro h
  cases h
  -- <<< GAP g1

/-- No instance can promise that this `==` agrees with `=`. -/
theorem version_not_lawful : ¬ LawfulBEq Version := by
  -- >>> GAP g2 (core): assume a promise, and feed it two releases that are `==` but not equal.
  intro h
  exact compat_ne (h.eq_of_beq (by decide))
  -- <<< GAP g2

/-- A list can contain a release, in the sense of `==`, that is not one of its elements. -/
theorem contains_not_mem :
    ∃ (vs : List Version) (v : Version), vs.contains v = true ∧ v ∉ vs := by
  -- >>> GAP g3 (core): name a one-release list and a compatible release that is not in it.
  refine ⟨[⟨1, 4, 2⟩], ⟨1, 4, 7⟩, by decide, ?_⟩
  simp
  -- <<< GAP g3

end CompatibleVersions
