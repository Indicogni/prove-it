-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryLog
Lesson 10-01's lab. An HTTP client keeps a log of its retries as a list, and appends one entry
per retry. One claim, proved three ways: two `rw` steps, three single-lemma `simp only` steps,
and one `simp`. Count the steps and watch what each one rewrites. Then the goals of the two
commits: commit b's join with `[]`, and commit a's `double` with one direction tagged. The log is
a bare `List Nat`; nothing here is about the client that writes it.
-/
namespace RetryLog

/-- Appending one entry to the log makes it one longer. Two rewrites, each with a lemma you
name: which part of the goal does each one change? -/
theorem log_length_rw (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  rw [List.length_append] -- @at w1
  rw [List.length_singleton] -- @at w2

/-- The same claim, with `simp only` and one lemma per step. What is left after each step, and
which step closes the goal? -/
theorem log_length_steps (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp only [List.length_append] -- @at t1
  simp only [List.length_cons] -- @at t2
  simp only [List.length_nil] -- @at t3

/-- The same claim, with one `simp`. How many rewrites does this one step stand for? -/
theorem log_length_simp (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp -- @at s1

/-- Commit b's goal. What does `simp only` with the one length lemma leave, and what closes it? -/
theorem log_join_nil (xs ys : List Nat) : (xs ++ ys ++ []).length = xs.length + ys.length := by
  simp only [List.length_append] -- @at b1
  simp only [List.length_nil, Nat.add_zero] -- @at b2

/-- `double n` is `n + n`, written as a function. -/
def double (n : Nat) : Nat := n + n

/-- Commit a's lemma, with one direction only tagged: `double` becomes `2 * …`, never back. -/
@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  unfold double
  omega

/-- Commit a's goal, with one tag. Where does `simp` stop now? -/
theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  simp -- @at d1
  omega -- @at d2

end RetryLog
