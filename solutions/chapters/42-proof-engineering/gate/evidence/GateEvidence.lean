-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GateEvidence
Maintainer evidence for the protected answers of Gate 42, its twin and the review (the hints and
paper rubrics in `chapters/42-proof-engineering/HINTS.md`, `review/REVIEW-ANSWER.md`, the mutants'
`WHAT.md`). Not a learner file. The libraries are copies of the `libs/` variants, and version 1 of
`StockLib`, which no item grades, is written out here. Each client block runs the version-1 proofs
shown in the gate's comments against one version, with `#guard_msgs` pinning what Lean says.
Checked by `./prove check` with `GateEvidence.check.toml`; keep the copies in step with `libs/`.
-/
namespace GateEvidence

namespace S1
namespace StockLib

/-- The stock of one product: `onHand` units are on the shelf, and `reserved` of them are promised
to orders that have not shipped. -/
structure Stock where
  onHand : Nat
  reserved : Nat

namespace Stock

/-- Units that can still be promised: on hand and not reserved. Truncated subtraction: 0 once
`reserved` reaches `onHand`. -/
def available (s : Stock) : Nat := s.onHand - s.reserved

/-- Put `n` more units on the shelf. -/
def receive (n : Nat) (s : Stock) : Stock := ⟨s.onHand + n, s.reserved⟩

/-- Reserve `n` units for an order. A reservation never exceeds what is on hand: past that, it
stops at `onHand`. -/
def reserve (n : Nat) (s : Stock) : Stock := ⟨s.onHand, min (s.reserved + n) s.onHand⟩

/-- Ship `n` reserved units: they leave the shelf and the reservation. -/
def ship (n : Nat) (s : Stock) : Stock := ⟨s.onHand - n, s.reserved - n⟩

/-- Every reserved unit is on the shelf. -/
def Covered (s : Stock) : Prop := s.reserved ≤ s.onHand

/-- What `available` means. -/
theorem available_eq (s : Stock) : s.available = s.onHand - s.reserved := rfl

/-- Receiving adds to what is on hand. -/
@[simp] theorem onHand_receive (n : Nat) (s : Stock) : (s.receive n).onHand = s.onHand + n := rfl

/-- Receiving leaves the reservations alone. -/
@[simp] theorem reserved_receive (n : Nat) (s : Stock) : (s.receive n).reserved = s.reserved := rfl

/-- Reserving leaves what is on hand alone. -/
@[simp] theorem onHand_reserve (n : Nat) (s : Stock) : (s.reserve n).onHand = s.onHand := rfl

/-- Reserving adds to the reservations, up to what is on hand. -/
@[simp] theorem reserved_reserve (n : Nat) (s : Stock) :
    (s.reserve n).reserved = min (s.reserved + n) s.onHand := rfl

/-- Shipping takes from what is on hand. -/
@[simp] theorem onHand_ship (n : Nat) (s : Stock) : (s.ship n).onHand = s.onHand - n := rfl

/-- Shipping takes from the reservations. -/
@[simp] theorem reserved_ship (n : Nat) (s : Stock) : (s.ship n).reserved = s.reserved - n := rfl

/-- What a reservation does to what is available. -/
@[simp] theorem available_reserve (n : Nat) (s : Stock) :
    (s.reserve n).available = s.available - n := by
  simp only [available, reserve]
  omega

/-- Two shipments are one shipment of the sum. -/
@[simp] theorem ship_ship (a b : Nat) (s : Stock) : (s.ship a).ship b = s.ship (a + b) := by
  simp only [ship, Nat.sub_sub]

/-- Shipping reserved units leaves what is available unchanged. -/
theorem available_ship (n : Nat) (s : Stock) (h : n ≤ s.reserved) :
    (s.ship n).available = s.available := by
  simp only [available, ship]
  omega

end Stock

/-- What can happen to the stock. -/
inductive Move where
  | receive (n : Nat)
  | reserve (n : Nat)
  | ship (n : Nat)

/-- The stock after one move. -/
def apply : Move → Stock → Stock
  | .receive n, s => s.receive n
  | .reserve n, s => s.reserve n
  | .ship n, s => s.ship n

/-- The stock after a list of moves, oldest first. -/
def replay : List Move → Stock → Stock
  | [], s => s
  | m :: ms, s => replay ms (apply m s)

end StockLib

namespace Client
open StockLib

#guard_msgs in
/-- Reserving more leaves less available. -/
theorem reserve_more_leaves_less (s : Stock) (a b : Nat) (h : a ≤ b) :
    (s.reserve b).available ≤ (s.reserve a).available := by
  simp
  omega

#guard_msgs in
/-- Two shipments that the reservations cover leave what is available unchanged. -/
theorem two_shipments (s : Stock) (a b : Nat) (h : a + b ≤ s.reserved) :
    ((s.ship a).ship b).available = s.available := by
  rw [Stock.ship_ship, Stock.available_ship _ _ h]

#guard_msgs in
/-- No move leaves a reserved unit that is not on the shelf. -/
theorem covered_apply (m : Move) (s : Stock) (h : s.Covered) : (apply m s).Covered := by
  cases m
  · simp only [apply, Stock.receive, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.reserve, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.ship, Stock.Covered] at h ⊢
    omega

#guard_msgs in
/-- No list of moves leaves a reserved unit that is not on the shelf. -/
theorem covered_replay (ms : List Move) (s : Stock) (h : s.Covered) : (replay ms s).Covered := by
  induction ms generalizing s with
  | nil => exact h
  | cons m ms ih => exact ih _ (covered_apply m s h)

#guard_msgs in
/-- Units received and then shipped leave the shelf as it was. -/
theorem receive_then_ship (s : Stock) (n : Nat) : ((s.receive n).ship n).onHand = s.onHand := by
  simp

end Client
end S1

namespace S2
namespace StockLib

/-- The stock of one product: `onHand` units are on the shelf, and `reserved` of them are promised
to orders that have not shipped. -/
structure Stock where
  onHand : Nat
  reserved : Nat

namespace Stock

/-- Units that can still be promised: on hand and not reserved. Truncated subtraction: 0 once
`reserved` reaches `onHand`. -/
def available (s : Stock) : Nat := s.onHand - s.reserved

/-- Put `n` more units on the shelf. -/
def receive (n : Nat) (s : Stock) : Stock := ⟨s.onHand + n, s.reserved⟩

/-- Reserve `n` units for an order. A reservation never exceeds what is on hand: past that, it
stops at `onHand`. -/
def reserve (n : Nat) (s : Stock) : Stock := ⟨s.onHand, min (s.reserved + n) s.onHand⟩

/-- Cancel `n` reserved units: they stay on the shelf. -/
def release (n : Nat) (s : Stock) : Stock := ⟨s.onHand, s.reserved - n⟩

/-- Ship `n` reserved units: they leave the shelf and the reservation. -/
def ship (n : Nat) (s : Stock) : Stock := ⟨s.onHand - n, s.reserved - n⟩

/-- Every reserved unit is on the shelf. -/
def Covered (s : Stock) : Prop := s.reserved ≤ s.onHand

/-- What `available` means. -/
theorem available_eq (s : Stock) : s.available = s.onHand - s.reserved := rfl

/-- Receiving adds to what is on hand. -/
@[simp] theorem onHand_receive (n : Nat) (s : Stock) : (s.receive n).onHand = s.onHand + n := rfl

/-- Receiving leaves the reservations alone. -/
@[simp] theorem reserved_receive (n : Nat) (s : Stock) : (s.receive n).reserved = s.reserved := rfl

/-- Reserving leaves what is on hand alone. -/
@[simp] theorem onHand_reserve (n : Nat) (s : Stock) : (s.reserve n).onHand = s.onHand := rfl

/-- Reserving adds to the reservations, up to what is on hand. -/
@[simp] theorem reserved_reserve (n : Nat) (s : Stock) :
    (s.reserve n).reserved = min (s.reserved + n) s.onHand := rfl

/-- Releasing leaves what is on hand alone. -/
@[simp] theorem onHand_release (n : Nat) (s : Stock) : (s.release n).onHand = s.onHand := rfl

/-- Releasing takes from the reservations. -/
@[simp] theorem reserved_release (n : Nat) (s : Stock) :
    (s.release n).reserved = s.reserved - n := rfl

/-- Shipping takes from what is on hand. -/
@[simp] theorem onHand_ship (n : Nat) (s : Stock) : (s.ship n).onHand = s.onHand - n := rfl

/-- Shipping takes from the reservations. -/
@[simp] theorem reserved_ship (n : Nat) (s : Stock) : (s.ship n).reserved = s.reserved - n := rfl

/-- What a reservation does to what is available. Version 2: no longer tagged `@[simp]`. -/
theorem available_reserve (n : Nat) (s : Stock) :
    (s.reserve n).available = s.available - n := by
  simp only [available, reserve]
  omega

/-- Two shipments are one shipment of the sum. Version 2: the new name of `ship_ship`. -/
@[simp] theorem ship_add (a b : Nat) (s : Stock) : (s.ship a).ship b = s.ship (a + b) := by
  simp only [ship, Nat.sub_sub]

/-- The old name of `ship_add`, kept for one release so that clients have time to move. -/
@[deprecated ship_add (since := "2026-12-01")]
theorem ship_ship (a b : Nat) (s : Stock) : (s.ship a).ship b = s.ship (a + b) := ship_add a b s

/-- Shipping reserved units leaves what is available unchanged. -/
theorem available_ship (n : Nat) (s : Stock) (h : n ≤ s.reserved) :
    (s.ship n).available = s.available := by
  simp only [available, ship]
  omega

end Stock

/-- What can happen to the stock. Version 2: `release` is new. -/
inductive Move where
  | receive (n : Nat)
  | reserve (n : Nat)
  | release (n : Nat)
  | ship (n : Nat)

/-- The stock after one move. -/
def apply : Move → Stock → Stock
  | .receive n, s => s.receive n
  | .reserve n, s => s.reserve n
  | .release n, s => s.release n
  | .ship n, s => s.ship n

/-- The stock after a list of moves, oldest first. -/
def replay : List Move → Stock → Stock
  | [], s => s
  | m :: ms, s => replay ms (apply m s)

end StockLib

namespace Client
open StockLib

/--
error: `simp` made no progress
-/
#guard_msgs in
/-- Reserving more leaves less available. -/
example (s : Stock) (a b : Nat) (h : a ≤ b) :
    (s.reserve b).available ≤ (s.reserve a).available := by
  simp
  omega

/--
warning: `GateEvidence.S2.StockLib.Stock.ship_ship` has been deprecated: Use `GateEvidence.S2.StockLib.Stock.ship_add` instead

Hint: Replace the deprecated name:
  Stock.ship_s̵h̵i̵p̵a̲d̲d̲
-/
#guard_msgs in
/-- Two shipments that the reservations cover leave what is available unchanged. -/
example (s : Stock) (a b : Nat) (h : a + b ≤ s.reserved) :
    ((s.ship a).ship b).available = s.available := by
  rw [Stock.ship_ship, Stock.available_ship _ _ h]

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 1
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
where
 a := ↑s.onHand
 b := ↑s.reserved
 c := ↑(Stock.release n✝ s).reserved
 d := ↑(Stock.release n✝ s).onHand
---
error: unsolved goals
case ship
s : Stock
h : s.Covered
n✝ : Nat
⊢ (apply (Move.ship n✝) s).Covered
---
warning: This simp argument is unused:
  Stock.ship

Hint: Omit it from the simp argument list.
  [apply] simp only [apply, Stock.Covered] at h ⊢

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
-/
#guard_msgs in
/-- No move leaves a reserved unit that is not on the shelf. -/
example (m : Move) (s : Stock) (h : s.Covered) : (apply m s).Covered := by
  cases m
  · simp only [apply, Stock.receive, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.reserve, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.ship, Stock.Covered] at h ⊢
    omega

#guard_msgs in
/-- Units received and then shipped leave the shelf as it was. -/
example (s : Stock) (n : Nat) : ((s.receive n).ship n).onHand = s.onHand := by
  simp

end Client
end S2

namespace S3
namespace StockLib

/-- The stock of one product: `onHand` units are on the shelf, and `reserved` of them are promised
to orders that have not shipped. -/
structure Stock where
  onHand : Nat
  reserved : Nat

namespace Stock

/-- Units that can still be promised: on hand and not reserved. Truncated subtraction: 0 once
`reserved` reaches `onHand`. -/
def available (s : Stock) : Nat := s.onHand - s.reserved

/-- Put `n` more units on the shelf. -/
def receive (n : Nat) (s : Stock) : Stock := ⟨s.onHand + n, s.reserved⟩

/-- Reserve `n` units for an order. A reservation never exceeds what is on hand: past that, it
stops at `onHand`. -/
def reserve (n : Nat) (s : Stock) : Stock := ⟨s.onHand, min (s.reserved + n) s.onHand⟩

/-- Cancel `n` reserved units: they stay on the shelf. -/
def release (n : Nat) (s : Stock) : Stock := ⟨s.onHand, s.reserved - n⟩

/-- Ship `n` reserved units: they leave the shelf and the reservation. -/
def ship (n : Nat) (s : Stock) : Stock := ⟨s.onHand - n, s.reserved - n⟩

/-- Every reserved unit is on the shelf. -/
def Covered (s : Stock) : Prop := s.reserved ≤ s.onHand

/-- What `available` means. -/
theorem available_eq (s : Stock) : s.available = s.onHand - s.reserved := rfl

/-- Receiving adds to what is on hand. -/
@[simp] theorem onHand_receive (n : Nat) (s : Stock) : (s.receive n).onHand = s.onHand + n := rfl

/-- Receiving leaves the reservations alone. -/
@[simp] theorem reserved_receive (n : Nat) (s : Stock) : (s.receive n).reserved = s.reserved := rfl

/-- Reserving leaves what is on hand alone. -/
@[simp] theorem onHand_reserve (n : Nat) (s : Stock) : (s.reserve n).onHand = s.onHand := rfl

/-- Reserving adds to the reservations, up to what is on hand. -/
@[simp] theorem reserved_reserve (n : Nat) (s : Stock) :
    (s.reserve n).reserved = min (s.reserved + n) s.onHand := rfl

/-- Releasing leaves what is on hand alone. -/
@[simp] theorem onHand_release (n : Nat) (s : Stock) : (s.release n).onHand = s.onHand := rfl

/-- Releasing takes from the reservations. -/
@[simp] theorem reserved_release (n : Nat) (s : Stock) :
    (s.release n).reserved = s.reserved - n := rfl

/-- Shipping takes from what is on hand. -/
@[simp] theorem onHand_ship (n : Nat) (s : Stock) : (s.ship n).onHand = s.onHand - n := rfl

/-- Shipping takes from the reservations. -/
@[simp] theorem reserved_ship (n : Nat) (s : Stock) : (s.ship n).reserved = s.reserved - n := rfl

/-- What a reservation does to what is available. Not tagged `@[simp]` since version 2. -/
theorem available_reserve (n : Nat) (s : Stock) :
    (s.reserve n).available = s.available - n := by
  simp only [available, reserve]
  omega

/-- Two shipments are one shipment of the sum. Called `ship_ship` in version 1. -/
@[simp] theorem ship_add (a b : Nat) (s : Stock) : (s.ship a).ship b = s.ship (a + b) := by
  simp only [ship, Nat.sub_sub]

/-- Shipping reserved units leaves what is available unchanged. -/
theorem available_ship (n : Nat) (s : Stock) (h : n ≤ s.reserved) :
    (s.ship n).available = s.available := by
  simp only [available, ship]
  omega

end Stock

/-- What can happen to the stock. Version 3: `sell` is new. -/
inductive Move where
  | receive (n : Nat)
  | reserve (n : Nat)
  | release (n : Nat)
  | ship (n : Nat)
  /-- Sell `n` units over the counter: reserve them and ship them at once. -/
  | sell (n : Nat)

/-- The stock after one move. -/
def apply : Move → Stock → Stock
  | .receive n, s => s.receive n
  | .reserve n, s => s.reserve n
  | .release n, s => s.release n
  | .ship n, s => s.ship n
  | .sell n, s => (s.reserve n).ship n

/-- The stock after a list of moves, oldest first. -/
def replay : List Move → Stock → Stock
  | [], s => s
  | m :: ms, s => replay ms (apply m s)

end StockLib

namespace Client
open StockLib

/--
error: `simp` made no progress
-/
#guard_msgs in
/-- Reserving more leaves less available. -/
example (s : Stock) (a b : Nat) (h : a ≤ b) :
    (s.reserve b).available ≤ (s.reserve a).available := by
  simp
  omega

/--
error: Unknown constant `GateEvidence.S3.StockLib.Stock.ship_ship`
---
error: unsolved goals
s : Stock
a b : Nat
h : a + b ≤ s.reserved
⊢ (Stock.ship b (Stock.ship a s)).available = s.available
-/
#guard_msgs in
/-- Two shipments that the reservations cover leave what is available unchanged. -/
example (s : Stock) (a b : Nat) (h : a + b ≤ s.reserved) :
    ((s.ship a).ship b).available = s.available := by
  rw [Stock.ship_ship, Stock.available_ship _ _ h]

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 1
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
where
 a := ↑s.onHand
 b := ↑s.reserved
 c := ↑(Stock.release n✝ s).reserved
 d := ↑(Stock.release n✝ s).onHand
---
error: unsolved goals
case ship
s : Stock
h : s.Covered
n✝ : Nat
⊢ (apply (Move.ship n✝) s).Covered

case sell
s : Stock
h : s.Covered
n✝ : Nat
⊢ (apply (Move.sell n✝) s).Covered
---
warning: This simp argument is unused:
  Stock.ship

Hint: Omit it from the simp argument list.
  [apply] simp only [apply, Stock.Covered] at h ⊢

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
-/
#guard_msgs in
/-- No move leaves a reserved unit that is not on the shelf. -/
example (m : Move) (s : Stock) (h : s.Covered) : (apply m s).Covered := by
  cases m
  · simp only [apply, Stock.receive, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.reserve, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.ship, Stock.Covered] at h ⊢
    omega

#guard_msgs in
/-- Units received and then shipped leave the shelf as it was. -/
example (s : Stock) (n : Nat) : ((s.receive n).ship n).onHand = s.onHand := by
  simp

end Client
end S3

namespace T1
namespace OddSumLib

/-- The sum of the first `n` odd numbers: `oddSum 3 = 1 + 3 + 5`. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

/-- No odd numbers sum to 0. -/
@[simp] theorem oddSum_zero : oddSum 0 = 0 := by
  rw [oddSum]

/-- One more odd number: the `(n + 1)`-th odd number is `2 * n + 1`. -/
@[simp] theorem oddSum_succ (n : Nat) : oddSum (n + 1) = oddSum n + (2 * n + 1) := by
  rw [oddSum]

/-- The closed form: the first `n` odd numbers sum to `n` squared. -/
theorem oddSum_eq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rw [oddSum_zero]
  | succ k ih =>
    rw [oddSum_succ, ih]
    simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
    omega

end OddSumLib

namespace Client
open OddSumLib

#guard_msgs in
/-- The first five odd numbers, 1 + 3 + 5 + 7 + 9, sum to 25. -/
theorem oddSum_five : oddSum 5 = 25 := by
  rfl

#guard_msgs in
/-- Consecutive sums differ by the next odd number. -/
theorem oddSum_step (n : Nat) : oddSum (n + 1) - oddSum n = 2 * n + 1 := by
  simp

#guard_msgs in
/-- A sum of at least one odd number is positive. -/
theorem oddSum_pos (n : Nat) (h : 0 < n) : 0 < oddSum n := by
  cases n with
  | zero => omega
  | succ k =>
    have hk := oddSum_succ k
    omega

#guard_msgs in
/-- Two more odd numbers, `2n + 1` and `2n + 3`, add `4n + 4`. -/
theorem oddSum_add_two (n : Nat) : oddSum (n + 2) = oddSum n + 4 * n + 4 := by
  show oddSum n + (2 * n + 1) + (2 * (n + 1) + 1) = oddSum n + 4 * n + 4
  omega

#guard_msgs in
/-- A divisor of `n` divides the sum of the first `n` odd numbers. -/
theorem dvd_oddSum (k n : Nat) (h : k ∣ n) : k ∣ oddSum n := by
  rw [oddSum_eq]
  exact Nat.dvd_mul_right_of_dvd h n

end Client
end T1

namespace T2
namespace OddSumLib

/-- The sum of the first `n` odd numbers: `oddSum 3 = 1 + 3 + 5`. Version 2: sealed, below. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

/-- No odd numbers sum to 0. -/
@[simp] theorem oddSum_zero : oddSum 0 = 0 := by
  rw [oddSum]

/-- One more odd number: the `(n + 1)`-th odd number is `2 * n + 1`. Version 2: `n` is
implicit. -/
@[simp] theorem oddSum_succ {n : Nat} : oddSum (n + 1) = oddSum n + (2 * n + 1) := by
  rw [oddSum]

/-- The closed form: the first `n` odd numbers sum to `n` squared. -/
theorem oddSum_eq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rw [oddSum_zero]
  | succ k ih =>
    rw [oddSum_succ, ih]
    simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
    omega

-- Version 2: `oddSum` is sealed once its equations are proved; clients use the three lemmas.
attribute [irreducible] oddSum

end OddSumLib

namespace Client
open OddSumLib

/--
error: Tactic `rfl` failed: The left-hand side
  oddSum 5
is not definitionally equal to the right-hand side
  25

⊢ oddSum 5 = 25
-/
#guard_msgs in
/-- The first five odd numbers, 1 + 3 + 5 + 7 + 9, sum to 25. -/
example : oddSum 5 = 25 := by
  rfl

#guard_msgs in
/-- Consecutive sums differ by the next odd number. -/
example (n : Nat) : oddSum (n + 1) - oddSum n = 2 * n + 1 := by
  simp

/--
error: Function expected at
  oddSum_succ
but this term has type
  oddSum (?m.48 + 1) = oddSum ?m.48 + (2 * ?m.48 + 1)

Note: Expected a function because this term is being applied to the argument
  k
-/
#guard_msgs in
/-- A sum of at least one odd number is positive. -/
example (n : Nat) (h : 0 < n) : 0 < oddSum n := by
  cases n with
  | zero => omega
  | succ k =>
    have hk := oddSum_succ k
    omega

/--
error: `show` tactic failed, pattern
  oddSum n + (2 * n + 1) + (2 * (n + 1) + 1) = oddSum n + 4 * n + 4
is not definitionally equal to target
  oddSum (n + 2) = oddSum n + 4 * n + 4
-/
#guard_msgs in
/-- Two more odd numbers, `2n + 1` and `2n + 3`, add `4n + 4`. -/
example (n : Nat) : oddSum (n + 2) = oddSum n + 4 * n + 4 := by
  show oddSum n + (2 * n + 1) + (2 * (n + 1) + 1) = oddSum n + 4 * n + 4
  omega

#guard_msgs in
/-- A divisor of `n` divides the sum of the first `n` odd numbers. -/
example (k n : Nat) (h : k ∣ n) : k ∣ oddSum n := by
  rw [oddSum_eq]
  exact Nat.dvd_mul_right_of_dvd h n

end Client
end T2

namespace T3
/-! A hypothetical version 3 of `OddSumLib` that restates the closed form with `^` (paper rubric
of the twin, part 3): `dvd_oddSum`'s reference proof fails at its `exact` line, and
`oddSum_five`'s reference proof still passes. -/

def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

theorem oddSum_eq (n : Nat) : oddSum n = n ^ 2 := by
  rw [Nat.pow_two]
  induction n with
  | zero => rfl
  | succ k ih =>
    show oddSum k + (2 * k + 1) = (k + 1) * (k + 1)
    rw [ih]
    simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
    omega

/--
error: Type mismatch
  Nat.dvd_mul_right_of_dvd h n
has type
  k ∣ n * n
but is expected to have type
  k ∣ n ^ 2
-/
#guard_msgs in
example (k n : Nat) (h : k ∣ n) : k ∣ oddSum n := by
  rw [oddSum_eq]
  exact Nat.dvd_mul_right_of_dvd h n

#guard_msgs in
example : oddSum 5 = 25 := by
  rw [oddSum_eq]

end T3

namespace R1
/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit. Truncated subtraction: 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- `charge` spelled out as a structure. -/
@[simp] theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ :=
  rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- Two charges are one charge of the sum. -/
@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset]
  omega

end Quota

open Quota

/--
error: unsolved goals
q : Quota
a b : Nat
⊢ { used := q.used + a + b, limit := q.limit }.remaining = q.remaining - (a + b)
-/
#guard_msgs in
/-- Client: two charges take their sum off what remains. -/
example (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  simp

/--
error: unsolved goals
q : Quota
n : Nat
h : n ≤ q.limit
⊢ { used := q.reset.used + n, limit := q.reset.limit }.remaining + n = q.limit
---
warning: This simp argument is unused:
  h

Hint: Omit it from the simp argument list.
  [apply] simp

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
-/
#guard_msgs in
/-- Client: a charge that fits in a fresh period takes exactly its size off the limit. -/
example (q : Quota) (n : Nat) (h : n ≤ q.limit) :
    (q.reset.charge n).remaining + n = q.limit := by
  simp [h]

#guard_msgs in
/-- Client: charges never move the limit. -/
example (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).limit = q.limit := by
  simp

/--
info: Try this:
  [apply] simp only [charge_def]
---
error: unsolved goals
q : Quota
a b : Nat
⊢ { used := q.used + a + b, limit := q.limit }.remaining = q.remaining - (a + b)
-/
#guard_msgs in
example (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  simp?

end R1

namespace R2
/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit. Truncated subtraction: 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- `charge` spelled out as a structure. -/
theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ :=
  rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- Two charges are one charge of the sum. -/
@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset]
  omega

end Quota

open Quota

#guard_msgs in
/-- Client: two charges take their sum off what remains. -/
theorem remaining_after_two_charges (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  simp

#guard_msgs in
/-- Client: a charge that fits in a fresh period takes exactly its size off the limit. -/
theorem reset_then_charge_add (q : Quota) (n : Nat) (h : n ≤ q.limit) :
    (q.reset.charge n).remaining + n = q.limit := by
  simp [h]

#guard_msgs in
/-- Client: charges never move the limit. -/
theorem limit_after_two_charges (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).limit = q.limit := by
  simp

/--
info: Try this:
  [apply] simp only [charge_charge, remaining_charge]
-/
#guard_msgs in
example (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  simp?

end R2

end GateEvidence
