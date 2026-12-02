-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A list of the reference objects, written by value ("u is seven or residue, term by term"). The
-- guard's own "lists the reference objects" variant names `seven` and `residue`, which the file
-- defines after `Bounded`, so it cannot elaborate (open-CP1-engine-requests §8); this body can.
-- The family `bounded_constant` is false for it at c = 0: term 0 of `constant 0` is 0, of
-- `seven` 7 and of `residue` 2.
u = (fun _ => 7) ∨ u = (fun n => n % 5 + 2)
theorem refute_bounded_constant : ¬ ∀ c : Nat, Sequences.Bounded (Sequences.constant c) := by
  intro h
  rcases h 0 with h0 | h0
  · have h1 := congrFun h0 0
    simp [Sequences.constant] at h1
  · have h1 := congrFun h0 0
    simp [Sequences.constant] at h1
