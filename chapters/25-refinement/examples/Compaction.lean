-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Compaction
Lesson 25-03: the write log of 25-01 with compaction, a step that rewrites the log and must leave
every read alone. The key lemma reads one key from a compacted log; then compaction joins the
operations of 25-01 in one run. Before each step of the key lemma, does the goal mention `seen`,
or `e.key :: seen`? The file says nothing about compaction running at the same time as writes.
-/
namespace Compaction

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The model after writing `v` under `k`. -/
def Model.put (m : Model) (k v : String) : Model :=
  fun k' => if k' = k then some v else m k'

/-- The model after deleting `k`. -/
def Model.delete (m : Model) (k : String) : Model :=
  fun k' => if k' = k then none else m k'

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

def LogStore.empty : LogStore := ⟨[]⟩
def LogStore.put (s : LogStore) (k v : String) : LogStore := ⟨⟨k, some v⟩ :: s.log⟩
def LogStore.get (s : LogStore) (k : String) : Option String := replay s.log k

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩

/-- Keep the newest entry for each key; `seen` holds the keys already kept. -/
def compactLog (seen : List String) : List Entry → List Entry
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then compactLog seen rest
    else e :: compactLog (e.key :: seen) rest

/-- Compaction: the same log with every shadowed entry removed. -/
def LogStore.compact (s : LogStore) : LogStore := ⟨compactLog [] s.log⟩

/-- For a key not yet kept, the compacted log answers as the original log does. -/
theorem replay_compactLog (seen : List String) (log : List Entry) (k : String)
    (hk : k ∉ seen) : replay (compactLog seen log) k = replay log k := by
  induction log generalizing seen with -- @at c1
  | nil => rfl -- @at c2
  | cons e rest ih =>
    unfold compactLog -- @at c3
    split -- @at c4
    · next he =>
      have hne : k ≠ e.key := fun h => hk (h ▸ he) -- @at d1
      simp only [replay] -- @at d2
      rw [ite_eq_right hne] -- @at d3
      exact ih seen hk -- @at d4
    · next he =>
      simp only [replay] -- @at k1
      split -- @at k2
      · rfl -- @at k3
      · next hne =>
        exact ih (e.key :: seen) (by simp [hne, hk]) -- @at kept

/-- Compaction is a stuttering step: the model the log stands for does not change. -/
theorem view_compact (s : LogStore) : s.compact.view = s.view := by
  funext k -- @at v1
  exact replay_compactLog [] s.log k (by simp) -- @at v2

/-! ## Runs with compaction -/

/-- One operation a client can send. -/
inductive Op where
  | put (k v : String)
  | delete (k : String)

/-- Print an operation the way the lessons write one, `.put "a" "1"`, not with its full name. -/
instance : Repr Op where
  reprPrec op p := match op with
    | .put k v => Repr.addAppParen (".put " ++ repr k ++ " " ++ repr v) p
    | .delete k => Repr.addAppParen (".delete " ++ repr k) p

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

/-- Both squares, as one statement about any operation (25-01). -/
theorem view_apply (s : LogStore) (op : Op) : (s.apply op).view = s.view.apply op := by
  cases op with
  | put k v => rfl
  | delete k => rfl

/-- Every sequence of operations (25-01). -/
theorem view_run (ops : List Op) (s : LogStore) : (s.run ops).view = s.view.run ops := by
  induction ops generalizing s
  case nil =>
    rfl
  case cons op ops ih =>
    simp only [LogStore.run, Model.run]
    rw [ih]
    rw [view_apply]

/-- What the store's own code may do: a client operation, or a compaction. -/
inductive Cmd where
  | op (o : Op)
  | compact
  deriving Repr

/-- One step of the store. -/
def LogStore.step (s : LogStore) : Cmd → LogStore
  | .op o => s.apply o
  | .compact => s.compact

/-- Run a list of steps on the log, first step first. -/
def LogStore.exec (s : LogStore) : List Cmd → LogStore
  | [] => s
  | c :: cs => (s.step c).exec cs

/-- The operations a run sent, with every compaction left out: what the model sees. -/
def Cmd.toOps : List Cmd → List Op
  | [] => []
  | .op o :: cs => o :: Cmd.toOps cs
  | .compact :: cs => Cmd.toOps cs

/-- A run with compactions anywhere, seen through the abstraction function, is the model's run of
the same operations with every compaction removed. -/
theorem view_exec (cs : List Cmd) (s : LogStore) :
    (s.exec cs).view = s.view.run (Cmd.toOps cs) := by
  induction cs generalizing s with -- @at e1
  | nil => rfl -- @at e2
  | cons c cs ih =>
    cases c with -- @at e3
    | op o =>
      simp only [LogStore.exec, LogStore.step, Cmd.toOps, Model.run] -- @at e4
      rw [ih, view_apply] -- @at e5
    | compact =>
      simp only [LogStore.exec, LogStore.step, Cmd.toOps] -- @at e6
      rw [ih, view_compact] -- @at e7

/-- A run: write `a`, write `b`, compact, write `a` again, delete `b`, compact. -/
def demoRun : List Cmd :=
  [.op (.put "a" "1"), .op (.put "b" "2"), .compact, .op (.put "a" "3"), .op (.delete "b"),
   .compact]

#eval (LogStore.empty.exec demoRun).log -- @at runLog
#eval Cmd.toOps demoRun -- @at runOps
#eval ((LogStore.empty.exec demoRun).view "a", (LogStore.empty.exec demoRun).view "b") -- @at runReads

end Compaction
