-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KeepTheEquation
Lesson 21-01. `route` sends request `n` to the backend `pick` chooses, or to a fallback host when
the pool is empty. `route_mem` says the answer is a backend of the pool or the fallback. Plain
`cases pick backends n` splits on the result but keeps no record of what was split; `cases h :`
names the equation in each branch. Which branch of `routeForgets` could use that equation?
-/
namespace KeepTheEquation

/-- Round robin, as in `demos/RoundRobin.lean`. -/
def pick (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none

/-- Request `n` goes to the backend `pick` chooses, or to `fallback` when the pool is empty. -/
def route (backends : Array String) (fallback : String) (n : Nat) : String :=
  match pick backends n with
  | some b => b
  | none => fallback

/-- Whatever `pick` returns is a backend of the pool. -/
theorem pick_mem (backends : Array String) (n : Nat) (b : String)
    (h : pick backends n = some b) : b ∈ backends := by
  unfold pick at h
  split at h
  · simp at h
    rw [← h]
    simp
  · contradiction

/--
error: unsolved goals
case none
backends : Array String
fallback : String
n : Nat
⊢ (match pick backends n with
    | some b => b
    | none => fallback) =
    fallback
---
error: unsolved goals
case some
backends : Array String
fallback : String
n : Nat
b : String
⊢ (match pick backends n with
    | some b => b
    | none => fallback) ∈
    backends
-/
#guard_msgs in
theorem routeForgets (backends : Array String) (fallback : String) (n : Nat) :
    route backends fallback n ∈ backends ∨ route backends fallback n = fallback := by
  cases pick backends n with
  | none => right; simp [route]
  | some b => left; simp [route]

/-- Every request goes to a backend of the pool, or to the fallback. -/
theorem route_mem (backends : Array String) (fallback : String) (n : Nat) :
    route backends fallback n ∈ backends ∨ route backends fallback n = fallback := by
  cases h : pick backends n with
  | none =>
    right
    simp [route, h]
  | some b =>
    left
    simp [route, h]
    exact pick_mem backends n b h

/-- The same split, written with an `rcases` pattern. -/
theorem route_mem' (backends : Array String) (fallback : String) (n : Nat) :
    route backends fallback n ∈ backends ∨ route backends fallback n = fallback := by
  rcases h : pick backends n with _ | b
  · right
    simp [route, h]
  · left
    simp [route, h]
    exact pick_mem backends n b h

/-- info: 'KeepTheEquation.route_mem' depends on axioms: [propext] -/
#guard_msgs in
#print axioms route_mem

end KeepTheEquation
