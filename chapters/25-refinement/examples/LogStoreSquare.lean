-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogStoreSquare
Lesson 25-01: a key-value store kept as an append-only write log, and the model it stands for.
`LogStore.view` maps a log to the reads it produces. Does putting then viewing give the same model
as viewing then putting? Does that settle every sequence of operations? The file says nothing about
concurrent clients, crashes, disk, memory or speed.
-/
namespace LogStoreSquare

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The model after writing `v` under `k`. -/
def Model.put (m : Model) (k v : String) : Model :=
  fun k' => if k' = k then some v else m k'

/-- One write in the log: a value, or `none` for a delete (a tombstone). -/
structure Entry where
  key : String
  val : Option String
  deriving Repr, DecidableEq

/-- The implementation: an append-only log of writes, newest first. -/
structure LogStore where
  log : List Entry
  deriving Repr

/-- Read `k` from a log: the newest entry for `k` decides. -/
def replay : List Entry → String → Option String
  | [], _ => none
  | e :: rest, k => if k = e.key then e.val else replay rest k

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log

/-- The model after deleting `k`. -/
def Model.delete (m : Model) (k : String) : Model :=
  fun k' => if k' = k then none else m k'

/-- Delete by writing a tombstone: a newer entry for `k` with no value. -/
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩

def LogStore.empty : LogStore := ⟨[]⟩
def LogStore.put (s : LogStore) (k v : String) : LogStore := ⟨⟨k, some v⟩ :: s.log⟩
def LogStore.get (s : LogStore) (k : String) : Option String := replay s.log k

/-! ## One square per operation -/

/-- Where both start: the empty log stands for the empty model. -/
theorem view_empty : LogStore.empty.view = Model.empty := by
  rfl -- @at e0

/-- The square for `put`: put then view, or view then the model's put. -/
theorem view_put (s : LogStore) (k v : String) : (s.put k v).view = s.view.put k v := by
  rfl -- @at p1

/-- The square for `delete`. -/
theorem view_delete (s : LogStore) (k : String) : (s.delete k).view = s.view.delete k := by
  rfl -- @at d1

/-- The square for reads: what `get` answers is what the model holds. -/
theorem get_eq_view (s : LogStore) (k : String) : s.get k = s.view k := by
  rfl -- @at g1

/-- The square for `delete`, written for a checker that tries a statement on sample inputs: the
arguments bundled into one pair `p`, the store `p.1` and the key `p.2`. -/
theorem view_delete_pair : ∀ p : LogStore × String, (p.1.delete p.2).view = p.1.view.delete p.2 :=
  fun p => view_delete p.1 p.2

/-! ## Many logs, one model -/

/-- Two writes to `"a"`; the older one is shadowed. -/
def twoWrites : LogStore := (LogStore.empty.put "a" "1").put "a" "2"

/-- One write to `"a"`. -/
def oneWrite : LogStore := LogStore.empty.put "a" "2"

#eval twoWrites -- @at logTwo
#eval oneWrite -- @at logOne

/-- Text that `#eval` prints as it is, without quotes (for the lesson's tables). -/
structure Shown where
  text : String

instance : Repr Shown := ⟨fun s _ => Std.Format.text s.text⟩

/-- A log as the lesson's tables print it, newest entry first: `(a, 1)` is a write of `1` under
`a`, and `(a, none)` is a tombstone. -/
def showLog (log : List Entry) : Shown :=
  ⟨"[" ++ ", ".intercalate (log.map (fun e => s!"({e.key}, {e.val.getD "none"})")) ++ "]"⟩

-- The tombstone `delete` on the sequence of 25-01's reveal: the log after each step, then the read.
#eval showLog (LogStore.empty.put "a" "1").log -- @at tomb1
#eval showLog ((LogStore.empty.put "a" "1").put "a" "2").log -- @at tomb2
#eval showLog (((LogStore.empty.put "a" "1").put "a" "2").delete "a").log -- @at tomb3
#eval (((LogStore.empty.put "a" "1").put "a" "2").delete "a").get "a" -- @at tombRead

-- Different logs, the same reads at the keys tried.
#guard twoWrites.log ≠ oneWrite.log
#guard twoWrites.get "a" == oneWrite.get "a"
#guard twoWrites.get "b" == oneWrite.get "b"

/-! ## Every sequence of operations -/

/-- One operation a client can send. -/
inductive Op where
  | put (k v : String)
  | delete (k : String)
  deriving Repr

/-- Run one operation on the log. -/
def LogStore.apply (s : LogStore) : Op → LogStore
  | .put k v => s.put k v
  | .delete k => s.delete k

/-- Run one operation on the model. -/
def Model.apply (m : Model) : Op → Model
  | .put k v => m.put k v
  | .delete k => m.delete k

/-- Run a list of operations on the log, first operation first. -/
def LogStore.run (s : LogStore) : List Op → LogStore
  | [] => s
  | op :: ops => (s.apply op).run ops

/-- Run a list of operations on the model, first operation first. -/
def Model.run (m : Model) : List Op → Model
  | [] => m
  | op :: ops => (m.apply op).run ops

/-- Both squares, as one statement about any operation. -/
theorem view_apply (s : LogStore) (op : Op) : (s.apply op).view = s.view.apply op := by
  cases op with -- @at a1
  | put k v => rfl -- @at a2
  | delete k => rfl -- @at a3

/-- Every sequence: run the log then view, or view then run the model. Which store does the
step case need the hypothesis for? -/
theorem view_run (ops : List Op) (s : LogStore) : (s.run ops).view = s.view.run ops := by
  induction ops generalizing s -- @at r1
  case nil =>
    rfl -- @at r0
  case cons op ops ih =>
    simp only [LogStore.run, Model.run] -- @at r2
    rw [ih] -- @at r3
    rw [view_apply] -- @at r4

/-- What a client reads after any list of operations from the empty store is what the model holds
after the same list: the start square, the squares for each operation, and the read square. -/
theorem get_run (ops : List Op) (k : String) :
    (LogStore.empty.run ops).get k = (Model.empty.run ops) k := by
  rw [get_eq_view, view_run, view_empty] -- @at gr1

end LogStoreSquare
