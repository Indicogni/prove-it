-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForInByInduction
The server-error count proved without the loop-to-fold lemma: move the loop from the array to
its list with `Array.forIn_toList`, then induct on the list with the library equation
`List.forIn_cons`. This route does not need the body in any particular shape. Where does the
proof meet the `if` of the loop body?
-/
namespace ForInByInduction

def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs

def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

/-- The loop over a list, from any count `acc`, ends at `acc` plus the specification. -/
theorem forIn_errors (cs : List Nat) (acc : Nat) :
    (forIn cs acc fun c n =>
      if c ≥ 500 then pure (ForInStep.yield (n + 1)) else pure (ForInStep.yield n) : Id Nat).run
      = acc + errorsIn cs := by
  induction cs generalizing acc with
  | nil => rfl
  | cons c cs ih =>
    by_cases h : c ≥ 500
    · simp only [List.forIn_cons, ite_eq_left h, errorsIn, pure_bind, ih]
      omega
    · simp only [List.forIn_cons, ite_eq_right h, errorsIn, pure_bind, ih]

theorem countErrors_eq_errorsIn (codes : Array Nat) :
    countErrors codes = errorsIn codes.toList := by
  simp only [countErrors, ← Array.forIn_toList, bind_pure]
  rw [forIn_errors]
  omega

end ForInByInduction
