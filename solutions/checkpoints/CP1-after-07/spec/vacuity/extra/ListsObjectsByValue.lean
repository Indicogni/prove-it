-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- A list of the reference objects, written by value ("s waits like flat or like cycle"). The
-- guard's own "lists the reference objects" variant names `flat` and `cycle`, which the file
-- defines after `Bounded`, so it cannot elaborate (open-CP1-engine-requests §8); this body can.
-- The family `bounded_cappedAt` is false for it at c = 0: `cappedAt 0` waits 0 seconds before
-- retry 0, `flat` waits 30 and `cycle` waits 1.
s = (fun _ => 30) ∨ s = (fun k => k % 4 + 1)
theorem refute_bounded_cappedAt : ¬ ∀ c : Nat, Timeouts.Bounded (Timeouts.cappedAt c) := by
  intro h
  rcases h 0 with h0 | h0
  · have h1 := congrFun h0 0
    simp [Timeouts.cappedAt] at h1
  · have h1 := congrFun h0 0
    simp [Timeouts.cappedAt] at h1
