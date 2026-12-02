-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeleteResurrects
Lesson 25-01: the log store with a different `delete`. This one removes the newest entry for the
key from the log instead of writing a tombstone. Three tests pass. Does the commuting square for
`delete` hold? The last declaration asks Lean about one store built by three operations.
-/
namespace DeleteResurrects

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

/-- Remove the newest entry for `k`, and leave the rest of the log alone. -/
def dropNewest : List Entry → String → List Entry
  | [], _ => []
  | e :: rest, k => if e.key = k then rest else e :: dropNewest rest k

/-- A delete that removes an entry instead of writing a tombstone. -/
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨dropNewest s.log k⟩

-- Three tests of `delete`. Each one passes.
#guard ((LogStore.empty.put "a" "1").delete "a").get "a" == none
#guard (((LogStore.empty.put "a" "1").put "b" "2").delete "a").get "b" == some "2"
#guard (((LogStore.empty.put "a" "1").put "b" "2").delete "b").get "a" == some "1"

/-- info: some "1" -/
#guard_msgs in
#eval (((LogStore.empty.put "a" "1").put "a" "2").delete "a").get "a"

#eval (((LogStore.empty.put "a" "1").put "a" "2").delete "a").get "a" -- @at twoPuts

/-- Text that `#eval` prints as it is, without quotes (for the lesson's tables). -/
structure Shown where
  text : String

instance : Repr Shown := ⟨fun s _ => Std.Format.text s.text⟩

/-- A log as the lesson's tables print it, newest entry first: `(a, 1)` is a write of `1` under
`a`, and `(a, none)` is a tombstone. -/
def showLog (log : List Entry) : Shown :=
  ⟨"[" ++ ", ".intercalate (log.map (fun e => s!"({e.key}, {e.val.getD "none"})")) ++ "]"⟩

-- The log after each step of the same sequence.
#eval showLog (LogStore.empty.put "a" "1").log -- @at drop1
#eval showLog ((LogStore.empty.put "a" "1").put "a" "2").log -- @at drop2
#eval showLog (((LogStore.empty.put "a" "1").put "a" "2").delete "a").log -- @at drop3

/-- The square for `delete`, asked at one store and one key. -/
example :
    (((LogStore.empty.put "a" "1").put "a" "2").delete "a").view "a" =
      (((LogStore.empty.put "a" "1").put "a" "2").view.delete "a") "a" := by
  decide

end DeleteResurrects
