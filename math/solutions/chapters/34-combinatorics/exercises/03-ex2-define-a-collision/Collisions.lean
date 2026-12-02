-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# Collisions
Core for lesson 34-03. You write the statement `Collides f s`: "two different elements of `s` have
the same image under `f`". The locked theorems test it on cases whose answer you already know: it
must hold for remainders mod 3 on `Finset.range 4` and, by pigeonhole, for every map from a bigger
finite set into a smaller one; it must fail for any map on a one-element set and for doubling on
`Finset.range 5`. Then you put a collision in order with `wlog`. The statement says nothing about
how many collisions there are, or where.
-/
namespace Collisions

/-- The remainder mod 3: the reference map, under which 0 and 3 collide. -/
def modThree : ℕ → ℕ := fun x => x % 3

-- >>> GAP s1 (core): two different elements of s have the same image under f.
def Collides (f : ℕ → ℕ) (s : Finset ℕ) : Prop :=
  ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y
-- <<< GAP s1

/-- Remainders mod 3 on `Finset.range 4`: 0 and 3 have the same remainder. -/
theorem holds_ref : Collides modThree (Finset.range 4) := by
  -- >>> GAP g1 (core): unfold your statement and check the finite case.
  unfold Collides
  decide
  -- <<< GAP g1

/-- On a one-element set nothing collides: there are no two different elements. -/
theorem kills_single (f : ℕ → ℕ) : ¬ Collides f {7} := by
  -- >>> GAP g2 (core): assume a collision, and look at what the two elements must be.
  unfold Collides
  intro h
  obtain ⟨x, hx, y, hy, hne, _⟩ := h
  rw [Finset.mem_singleton] at hx hy
  omega
  -- <<< GAP g2

/-- Doubling never sends two different numbers to the same place. -/
theorem kills_inj : ¬ Collides (fun x => 2 * x) (Finset.range 5) := by
  -- >>> GAP g3 (core): assume a collision, then compare 2 * x with 2 * y.
  unfold Collides
  intro h
  obtain ⟨x, _, y, _, hne, hxy⟩ := h
  simp only at hxy
  omega
  -- <<< GAP g3

/-- Pigeonhole: a map from `s` into a smaller `t` has a collision on `s`. -/
theorem holds_family (f : ℕ → ℕ) (s t : Finset ℕ) (hc : t.card < s.card)
    (hm : ∀ x ∈ s, f x ∈ t) : Collides f s := by
  -- >>> GAP g4 (core): every s and t at once; which library lemma has this conclusion?
  unfold Collides
  exact Finset.exists_ne_map_eq_of_card_lt_of_maps_to hc hm
  -- <<< GAP g4

/-- A collision can always be named in order, the smaller element first. -/
theorem ordered (f : ℕ → ℕ) (s : Finset ℕ) (h : Collides f s) :
    ∃ x ∈ s, ∃ y ∈ s, x < y ∧ f x = f y := by
  -- >>> GAP g5 (core): open the collision, then use wlog for the two orders.
  obtain ⟨x, hx, y, hy, hne, hxy⟩ := h
  wlog hlt : x < y generalizing x y with H
  · exact H y hy x hx (Ne.symm hne) hxy.symm (by omega)
  · exact ⟨x, hx, y, hy, hlt, hxy⟩
  -- <<< GAP g5

/-- `ordered` applied to `holds_ref`: its hypothesis can hold. -/
theorem ordered_witness :
    ∃ x ∈ Finset.range 4, ∃ y ∈ Finset.range 4, x < y ∧ modThree x = modThree y :=
  ordered modThree (Finset.range 4) holds_ref

end Collisions
