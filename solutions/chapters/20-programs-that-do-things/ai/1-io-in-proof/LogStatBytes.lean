-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogStatBytes
AI item 20-ai1. An assistant's new summary line for `logstat`: the bytes served by successful
requests. Its specification, its theorem, its loop and the line the program prints are copied
unchanged from `output/LogStatBytes.lean.txt`. Below them, the theorem you prove, and one supplied
theorem that uses it. The file leaves out the shell of the program: reading the log, parsing each
line and printing.
-/
namespace LogStatBytes

/-- One request in the access log: its status code and the size of its response in bytes. -/
structure Entry where
  status : Nat
  bytes : Nat
  deriving Repr

/-- The assistant's specification: the bytes of every entry whose status is 2xx, added up. -/
def servedBytesSpec : List Entry → Nat
  | [] => 0
  | e :: es =>
    if 200 ≤ e.status ∧ e.status < 300 then e.bytes + servedBytesSpec es else servedBytesSpec es

/-- The assistant's theorem. Which function does it speak about? -/
theorem servedBytes_correct (xs ys : List Entry) :
    servedBytesSpec (xs ++ ys) = servedBytesSpec xs + servedBytesSpec ys := by
  induction xs with
  | nil => simp [servedBytesSpec]
  | cons e es ih =>
    simp only [List.cons_append, servedBytesSpec, ih]
    split <;> omega

/-- The assistant's loop: one pass over the array. -/
def servedBytesFast (a : Array Entry) : Nat := Id.run do
  let mut n := 0
  for e in a do
    if 200 ≤ e.status ∧ e.status < 300 then
      n := n + e.bytes
  return n

/-- The line the program prints. In the assistant's program, `main` reads the log, parses each
line into an `Entry`, collects the entries in an array and prints `report` of that array. Which
function computes the number? -/
def report (a : Array Entry) : String :=
  "served bytes: " ++ toString (servedBytesFast a)

-- >>> GAP helpers (ai): optional lemmas of your own; you may leave this region empty.
/-- The loop's fold, from any starting total: it adds the specification's count to it. -/
theorem foldl_served (acc : Nat) (es : List Entry) :
    es.foldl (fun n e => if 200 ≤ e.status ∧ e.status < 300 then n + e.bytes else n) acc =
      acc + servedBytesSpec es := by
  induction es generalizing acc with
  | nil => simp [servedBytesSpec]
  | cons e es ih =>
    simp only [List.foldl_cons, servedBytesSpec, ih]
    split <;> omega
-- <<< GAP helpers

/-- Your theorem: the loop that `report` calls computes the assistant's specification. -/
theorem servedBytesFast_eq (a : Array Entry) : servedBytesFast a = servedBytesSpec a.toList := by
  -- >>> GAP g1 (ai): prove that the loop computes the specification, on every array.
  simp [servedBytesFast, ← apply_ite]
  rw [← Array.foldl_toList, foldl_served]
  simp
  -- <<< GAP g1

/-- What your theorem connects: the number in the string `report` builds is the specification's;
what reaches the terminal is outside every theorem (lesson 20-04). -/
theorem report_uses_spec (a : Array Entry) :
    report a = "served bytes: " ++ toString (servedBytesSpec a.toList) := by
  rw [report, servedBytesFast_eq]

end LogStatBytes
