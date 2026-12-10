-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaHook
The chapter 42 hook. A small quota library ships in two versions. Version 2 changes one thing:
`remaining_charge` is no longer tagged `@[simp]`. The client theorem `two_charges_bound` is written
once and proved, word for word, against each version. Against version 2 Lean reports an error.
Which line reports it, and which line is the fragile one?
-/
namespace QuotaHook

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

-- Version 1 of the library.
namespace V1

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

end V1

-- Version 2 of the library: the same definitions and lemmas; `remaining_charge` is no longer
-- tagged `@[simp]`.
namespace V2

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

end V2

open V1 in
/-- The client claim against version 1: two charges take at most `a + b` units off what remains. -/
theorem two_charges_bound (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp
  omega

-- The same claim and the same proof, against version 2.
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  d ≥ 0
  c ≥ 0
  c - d - e - f ≥ 1
where
 c := ↑(remaining q)
 d := ↑(remaining (charge (a + b) q))
 e := ↑a
 f := ↑b
-/
#guard_msgs in
open V2 in
example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp
  omega

end QuotaHook
