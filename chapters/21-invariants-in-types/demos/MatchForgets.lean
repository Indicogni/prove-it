-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MatchForgets
Lesson 21-05 (M43, a preview of 40-02). The service keeps its most recent error messages, at
most `cap` of them, and drops the oldest when asked. `dropOldest` matches on `r.events` and must
prove that the rest still fits. Read the facts `omega` lists: does it know that `r.events` is the
list it took apart? `dropOldest'` matches on `r` itself, the list and its proof together;
`dropOldestEq` matches on `r.events` and names the equation, `match h :` (21-01).
-/
namespace MatchForgets

/-- At most `cap` recent error messages, oldest first. -/
structure Recent (cap : Nat) where
  events : List String
  fits : events.length ≤ cap

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
  a - c ≤ -1
where
 a := ↑cap
 b := ↑r.events.length
 c := ↑rest.length
-/
#guard_msgs in
def Recent.dropOldest {cap : Nat} (r : Recent cap) : Recent cap :=
  match r.events with
  | [] => r
  | _ :: rest =>
    { events := rest
      fits := by
        have := r.fits -- @at f1
        omega }

def Recent.dropOldest' {cap : Nat} (r : Recent cap) : Recent cap :=
  match r with
  | ⟨[], h⟩ => ⟨[], h⟩
  | ⟨_ :: rest, h⟩ =>
    { events := rest
      fits := by
        simp at h -- @at g1
        omega }

def Recent.dropOldestEq {cap : Nat} (r : Recent cap) : Recent cap :=
  match h : r.events with
  | [] => r
  | _ :: rest =>
    { events := rest
      fits := by
        have := r.fits
        rw [h] at this
        simp at this
        omega }

/-- info: ["timeout", "reset"] -/
#guard_msgs in
#eval (Recent.dropOldestEq (⟨["refused", "timeout", "reset"], by decide⟩ : Recent 3)).events

/-- info: ["timeout", "reset"] -/
#guard_msgs in
#eval (Recent.dropOldest' (⟨["refused", "timeout", "reset"], by decide⟩ : Recent 3)).events

end MatchForgets
