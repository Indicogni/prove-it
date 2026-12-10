-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StockLib (version 2)
Gate 42's library: the stock of one product in a warehouse. Version 2, the current release, makes
three changes to version 1, all of which its authors call compatible:

* `Stock.available_reserve` is no longer tagged `@[simp]`. It still exists, with the same
  statement.
* `Stock.ship_ship` is renamed `Stock.ship_add`. The old name stays for this release as a
  deprecated alias.
* `Move` gains `release n`, written between `reserve n` and `ship n`; `apply` handles it.

It leaves out prices, locations and anything that happens at the same time as something else.
-/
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
