-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountClientErrors
Core 20-05-ex2. A dashboard shows how many bytes a service sent back on client errors: the
responses whose status code is from 400 to 499, such as 404 (not found) or 429 (too many
requests). The total is a `for` loop; `clientErrorBytesIn` is the specification. Only the final
statement is given. Which lemmas do you need on the way, and from which starting total must the
fold lemma hold?
-/
namespace CountClientErrors

/-- One response from the access log: its status code and its size in bytes. -/
structure Response where
  status : Nat
  bytes : Nat
  deriving Repr

/-- The bytes sent on client errors in `rs`, added up by a loop. -/
def clientErrorBytes (rs : Array Response) : Nat := Id.run do
  let mut total := 0
  for r in rs do
    if 400 ≤ r.status ∧ r.status < 500 then total := total + r.bytes
  return total

/-- The specification: look at the first response, then add up the rest. -/
def clientErrorBytesIn : List Response → Nat
  | [] => 0
  | r :: rs =>
    if 400 ≤ r.status ∧ r.status < 500 then r.bytes + clientErrorBytesIn rs
    else clientErrorBytesIn rs

-- >>> GAP helpers (core): state and prove the lemmas of the three steps here.
/-- Step 1: the loop is a left fold over the array's list, with the same step. -/
theorem clientErrorBytes_eq_foldl (rs : Array Response) :
    clientErrorBytes rs
      = rs.toList.foldl
          (fun t r => if 400 ≤ r.status ∧ r.status < 500 then t + r.bytes else t) 0 := by
  simp [clientErrorBytes, ← apply_ite]

/-- Step 2: the fold, started from any total `acc`, ends at `acc` plus the specification. -/
theorem foldl_clientErrorBytes (rs : List Response) (acc : Nat) :
    rs.foldl (fun t r => if 400 ≤ r.status ∧ r.status < 500 then t + r.bytes else t) acc
      = acc + clientErrorBytesIn rs := by
  fun_induction clientErrorBytesIn rs generalizing acc with
  | case1 => rfl
  | case2 r rs h ih =>
    simp only [List.foldl_cons, ite_eq_left h, ih]
    omega
  | case3 r rs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih]
-- <<< GAP helpers

/-- The loop adds up what the specification adds up. -/
theorem clientErrorBytes_eq (rs : Array Response) :
    clientErrorBytes rs = clientErrorBytesIn rs.toList := by
  -- >>> GAP g1 (core): chain your lemmas.
  rw [clientErrorBytes_eq_foldl, foldl_clientErrorBytes]
  omega
  -- <<< GAP g1

end CountClientErrors
