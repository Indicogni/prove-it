-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer notes (moved here from the shipped check.toml, which learners can read).
-- Truth pattern: pair 1 statement, pair 2 negation, pair 3 negation, pair 4 statement; the twin
-- arranges its pairs differently, so no rule about the position of a slot passes both. Pairs 1
-- and 2 are the M18 contrast (`∀ t, ∃ k` true, `∃ k, ∀ t` false), and neither is an instance of
-- `Bounded`. Part B is a kills item (AUTHORING §5.1 kind 5): reference objects flat and cycle,
-- mutants backoff, stepUp and twice, a family on each side (cappedAt holds, ramp fails), and two
-- necessary theorems: bounded_first_three (hidden witness at flat) and not_bounded_of_outgrows
-- (hidden witness at backoff). The kills catch the swapped order `∀ k, ∃ t`, the swapped
-- arguments `Covers (s k) t`, `∃ k, ∀ t`, a constant-only reading, `True`, `False`, a list of the
-- reference objects, and any reading of finitely many fixed indices (not_bounded_of_outgrows
-- against bounded_cappedAt 0): `./prove dev vacuity CP1-spec` runs each of these readings from
-- vacuity/extra/ (True and False are its own). Every honest proof is constructive provided
-- `omega` never closes a goal with a connective in it (it brings in Classical.choice there; split
-- with `constructor` or `⟨by omega, …⟩` first). Policy lesson 07-05 on every path; learner lines
-- may write `+`, `*`, `<` and `≤` (the construct rows of open-07-integrator-requests.md §1), but
-- the reference keeps every witness a variable, a numeral or a function of the file applied to
-- one, with the arithmetic left to `omega` after `unfold`.
namespace Timeouts.Hidden
open Timeouts

/-! Hidden checks for checkpoint 1's blank-page item. Each check uses the learner's theorems,
never re-proves them, so a check that fails names the claim or the definition that does not
say what the README asks. Proofs use explicit terms, `unfold`, `decide` and `omega` only. -/

/-- Claim 1 at a concrete timeout: some retry waits longer than 60 seconds. -/
-- @lesson 06-05
theorem outgrows_sixty : ∃ k : Nat, 60 < backoff k :=
  outgrows_each 60

/-- The refutation of claim 2 also refutes the stronger claim that adds `0 < k`. -/
-- @lesson 06-06
theorem no_later_retry_outgrows_all : ¬ ∃ k : Nat, ∀ t : Nat, t < backoff k ∧ 0 < k := by
  intro h
  apply one_outgrows_all_neg
  obtain ⟨k, hk⟩ := h
  exact ⟨k, fun t => (hk t).1⟩

/-- The refutation of claim 3 also refutes "every wait is odd". -/
-- @lesson 05-03
theorem not_every_wait_odd : ¬ ∀ k : Nat, ¬ 2 ∣ backoff k :=
  fun h => odd_or_four_neg (fun k => Or.inl (h k))

/-- Claim 4 at the backoff itself and retry 5. -/
-- @lesson 07-02
theorem zero_shift_backoff : backoff (5 + 0) = backoff (0 + 5) :=
  zero_shift backoff 5

/-- Part B: every constant schedule is bounded, read at the constant 30, which is `flat`. -/
-- @lesson 06-04
theorem bounded_thirty : Bounded (cappedAt 30) :=
  bounded_cappedAt 30

/-- Part B: a ramp that starts at 1 second is not bounded either. -/
-- @lesson 06-06
theorem not_bounded_ramp_zero : ¬ Bounded (ramp 0) :=
  not_bounded_ramp 0

/-- Witness for `bounded_first_three`: its hypothesis holds for `flat`, so the theorem is not
true only because no schedule is bounded. -/
-- @lesson 06-03
theorem first_three_witness : ∃ t : Nat, Covers t (flat 0) ∧ Covers t (flat 1) ∧ Covers t (flat 2) :=
  bounded_first_three flat bounded_flat

/-- Witness for `not_bounded_of_outgrows`: its hypothesis holds for `backoff`, so the theorem is
not true only because no schedule outgrows every timeout. -/
-- @lesson 06-06
theorem outgrows_witness : ¬ Bounded backoff :=
  not_bounded_of_outgrows backoff (fun t => ⟨t, by unfold backoff; omega⟩)

end Timeouts.Hidden
