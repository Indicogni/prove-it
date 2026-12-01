-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Ledger
Gate 08: a warehouse ledger. The plain total of a list of stock movements is compared with the
fast total that keeps a running sum, and a tree of storage bins is restocked by one unit per bin.
The file leaves out removals, units and anything that changes while the ledger is read: every
amount is a natural number.
-/
namespace Ledger

/-- The total of a list of amounts: the first amount plus the total of the rest. -/
def total : List Nat → Nat
  | [] => 0
  | x :: rest => x + total rest

/-- The fast total: walk the list once and add each amount to a running sum `acc`. -/
def totalAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: rest, acc => totalAcc rest (acc + x)

/-- What the ledger service runs: the fast total, started at zero. -/
def totalFast (xs : List Nat) : Nat := totalAcc xs 0

/-- A shelf of storage bins, stored as a tree. `Shelf.empty` holds nothing; `Shelf.bin c l r`
is a bin with `c` units in it and two smaller shelves below it. -/
inductive Shelf where
  | empty
  | bin (count : Nat) (left right : Shelf)

/-- The number of units on a shelf: every bin's count, added up. -/
def stock : Shelf → Nat
  | Shelf.empty => 0
  | Shelf.bin c l r => c + stock l + stock r

/-- The number of bins on a shelf. -/
def bins : Shelf → Nat
  | Shelf.empty => 0
  | Shelf.bin _ l r => bins l + bins r + 1

/-- A restock round: every bin gets one more unit; the shape of the shelf does not change. -/
def restock : Shelf → Shelf
  | Shelf.empty => Shelf.empty
  | Shelf.bin c l r => Shelf.bin (c + 1) (restock l) (restock r)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

theorem totalAcc_eq (xs : List Nat) (acc : Nat) : totalAcc xs acc = total xs + acc := by
  -- >>> GAP g1 (gate): prove that the fast total from any starting sum is the total plus that sum.
  induction xs generalizing acc with
  | nil =>
    rw [totalAcc, total]
    omega
  | cons x rest ih =>
    rw [totalAcc, ih, total, Nat.add_comm acc x, Nat.add_left_comm, Nat.add_assoc]
  -- <<< GAP g1

theorem totalFast_eq (xs : List Nat) : totalFast xs = total xs := by
  -- >>> GAP g2 (gate): prove that the service's fast total is the total.
  rw [totalFast, totalAcc_eq]
  omega
  -- <<< GAP g2

theorem stock_restock (s : Shelf) : stock (restock s) = stock s + bins s := by
  -- >>> GAP g3 (gate): prove that a restock round adds one unit per bin.
  induction s with
  | empty =>
    rw [restock, stock, bins]
  | bin c l r ihl ihr =>
    rw [restock, stock, stock, bins, ihl, ihr]
    omega
  -- <<< GAP g3

end Ledger
