-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CasesEvidence
Answer-key evidence for 25-02-st (maintainer file, protected). The four cases of `wrapAdd_inj`
after `split at h <;> split at h`, each restated with its hypotheses named, and closed by `omega`
with `ha`, `hb` or both cleared. Where `omega` fails, the failure is pinned by `#guard_msgs`.
-/
namespace CasesEvidence

set_option linter.unusedVariables false

/-- Case `isTrue.isTrue`: neither bound is needed. -/
example (cap i a b : Nat) (ha : a < cap) (hb : b < cap) (h1 : i + a < cap) (h2 : i + b < cap)
    (h : i + a = i + b) : a = b := by
  clear ha hb
  omega

/-- Case `isFalse.isFalse`: neither bound is needed. -/
example (cap i a b : Nat) (ha : a < cap) (hb : b < cap) (h1 : ¬i + a < cap) (h2 : ¬i + b < cap)
    (h : i + a - cap = i + b - cap) : a = b := by
  clear ha hb
  omega

/-- Case `isTrue.isFalse`: `hb` is enough. -/
example (cap i a b : Nat) (ha : a < cap) (hb : b < cap) (h1 : i + a < cap) (h2 : ¬i + b < cap)
    (h : i + a = i + b - cap) : a = b := by
  clear ha
  omega

-- Case `isTrue.isFalse` without `hb`: `omega` fails, and the case can happen (cap 1, i 0, a 0, b 1).
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  e ≥ 0
  d ≥ 0
  c ≥ 0
  c - e ≤ 0
  c + d - 2*e ≥ 1
  c + d - e ≥ 1
  2*c + d - 2*e ≥ 1
where
 c := ↑i
 d := ↑b
 e := ↑(i + b - cap)
-/
#guard_msgs in
example (cap i a b : Nat) (ha : a < cap) (hb : b < cap) (h1 : i + a < cap) (h2 : ¬i + b < cap)
    (h : i + a = i + b - cap) : a = b := by
  clear hb
  omega

/-- Without `hb` the case can happen with `a ≠ b`: cap 1, i 0, a 0, b 1. -/
example : 0 + 0 < 1 ∧ ¬(0 + 1 < 1) ∧ 0 + 0 = 0 + 1 - 1 ∧ (0 : Nat) ≠ 1 := by decide

/-- Case `isTrue.isFalse`: with `hb`, its hypotheses cannot all hold at once. -/
example (cap i a b : Nat) (hb : b < cap) (h1 : i + a < cap) (h2 : ¬i + b < cap)
    (h : i + a = i + b - cap) : False := by
  omega

/-- Case `isFalse.isTrue`: `ha` is enough. -/
example (cap i a b : Nat) (ha : a < cap) (hb : b < cap) (h1 : ¬i + a < cap) (h2 : i + b < cap)
    (h : i + a - cap = i + b) : a = b := by
  clear hb
  omega

end CasesEvidence
