-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ByteMeter
Core for lesson 25-01. A web server's metrics meter keeps the size in bytes of every response,
newest first. Dashboards never read the list: they read the total, `Meter.total`, which is the
abstraction function here. You write `spec`, the square for `record` seen through the total, and
prove it for `record`. The check then runs your statement on wrong versions of `record`: it must
be false for each of them. The file says nothing about overflow of a
fixed-width counter, concurrent requests, or memory.
-/
namespace ByteMeter

/-- The implementation: every response size in bytes, newest first. -/
structure Meter where
  samples : List Nat
  deriving Repr

/-- Add up a list of sizes. -/
def sumSizes : List Nat → Nat
  | [] => 0
  | n :: rest => n + sumSizes rest

/-- The abstraction function: the total number of bytes the meter stands for. -/
def Meter.total (m : Meter) : Nat := sumSizes m.samples

/-- The operation: record one response of `n` bytes. -/
def record (m : Meter) (n : Nat) : Meter := if m.samples = [] then m else ⟨n :: m.samples⟩

/-- A few (meter, size) pairs to try a statement on with `./prove mutate`. The check uses its own
list. -/
def inputs : List (Meter × Nat) := [(⟨[]⟩, 0), (⟨[]⟩, 512), (⟨[200, 1500]⟩, 40)]

-- >>> GAP s1 (core): for every pair p of a meter p.1 and a size p.2, f p.1 p.2 adds p.2 to the total.
def spec (f : Meter → Nat → Meter) : Prop :=
  ∀ p : Meter × Nat, (f p.1 p.2).total = p.1.total + p.2
-- <<< GAP s1

-- >>> GAP g1 (core): record meets your statement.
theorem spec_ref : spec record := by
  intro p
  simp only [record, Meter.total, sumSizes]
  omega
-- <<< GAP g1

end ByteMeter
