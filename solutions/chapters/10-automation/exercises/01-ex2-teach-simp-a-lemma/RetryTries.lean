-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryTries
Core 10-01-ex2 (code variant). A retry schedule is a list of delays in milliseconds. `totalWait`
adds the delays; `tries` counts them. The file proves, by induction, that the total wait of two
schedules joined is the sum of their total waits, and tags that lemma `@[simp]`. You prove the
same fact for `tries`, and then use the tagged lemma. Nothing here is about real time or about a
running client.
-/
namespace RetryTries

/-- The total wait of a retry schedule: the sum of its delays. -/
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

/-- The number of tries a retry schedule makes: one per delay. -/
def tries : List Nat → Nat
  | [] => 0
  | _ :: ds => tries ds + 1

/-- Joining two schedules adds their total waits. Proved by induction on the first schedule;
tagged `@[simp]`, so every later `simp` in this file may use it. -/
@[simp] theorem totalWait_append (xs ys : List Nat) :
    totalWait (xs ++ ys) = totalWait xs + totalWait ys := by
  induction xs
  case nil => simp [totalWait]
  case cons x xs ih =>
    simp [totalWait, ih]
    omega

/-- Joining two schedules adds their numbers of tries. Tagged `@[simp]` like `totalWait_append`. -/
@[simp] theorem tries_append (xs ys : List Nat) : tries (xs ++ ys) = tries xs + tries ys := by
  -- >>> GAP g1 (core): change the proof of totalWait_append to fit tries.
  induction xs
  case nil => simp [tries]
  case cons x xs ih =>
    simp [tries, ih]
    omega
  -- <<< GAP g1

/-- One more retry, one more try. -/
theorem tries_snoc (log : List Nat) (e : Nat) : tries (log ++ [e]) = tries log + 1 := by
  -- >>> GAP g2 (core): one simp call; tries_append is now in the simp set.
  simp [tries]
  -- <<< GAP g2

end RetryTries
