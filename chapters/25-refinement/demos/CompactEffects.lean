-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CompactEffects
Lesson 25-03: one store, four operations, then compaction. How long is the log before and after,
and what does each key read? Then a second compaction a teammate proposed, which keeps the oldest
entry for each key instead of the newest. What does key `"a"` read after it?
-/
namespace CompactEffects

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

/-- The teammate's compaction: walk the log oldest first, and keep the first entry seen. -/
def LogStore.compactOldest (s : LogStore) : LogStore := ⟨(compactLog [] s.log.reverse).reverse⟩

/-- Write `a`, write `b`, write `a` again, delete `b`. -/
def demo : LogStore := (((LogStore.empty.put "a" "1").put "b" "2").put "a" "3").delete "b"

/-- info: (4, 2) -/
#guard_msgs in
#eval (demo.log.length, demo.compact.log.length)

/-- info: { log := [{ key := "b", val := none }, { key := "a", val := some "3" }] } -/
#guard_msgs in
#eval demo.compact

/-- info: (some "3", none) -/
#guard_msgs in
#eval (demo.view "a", demo.view "b")

/-- info: (some "3", none) -/
#guard_msgs in
#eval (demo.compact.view "a", demo.compact.view "b")

/-- info: (some "3", some "1") -/
#guard_msgs in
#eval (demo.view "a", demo.compactOldest.view "a")

/-- info: (none, some "2") -/
#guard_msgs in
#eval (demo.view "b", demo.compactOldest.view "b")

#eval (demo.log.length, demo.compact.log.length) -- @at lengths
#eval demo.log.length -- @at before
#eval demo.compact.log.length -- @at after
#eval demo.compact -- @at compacted
#eval (demo.view "a", demo.view "b") -- @at readsBefore
#eval (demo.compact.view "a", demo.compact.view "b") -- @at readsAfter
#eval (demo.view "a", demo.compactOldest.view "a") -- @at oldest
#eval (demo.view "b", demo.compactOldest.view "b") -- @at oldestB

/-! ## The walk, entry by entry -/

/-- What the walk does with one entry. -/
inductive Fate where
  | kept
  | skipped
  deriving Inhabited

/-- Print a fate as a plain word, for the lesson's tables. -/
instance : Repr Fate where
  reprPrec f _ := match f with
    | .kept => "kept"
    | .skipped => "skipped"

/-- `compactLog`'s walk written down: for each entry, the kept keys before it, whether it is kept,
and the kept keys the rest of the walk runs with. -/
def compactTrace (seen : List String) : List Entry → List (List String × Fate × List String)
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then (seen, .skipped, seen) :: compactTrace seen rest
    else (seen, .kept, e.key :: seen) :: compactTrace (e.key :: seen) rest

#eval (demo.log.map (fun e => (e.key, e.val)))[0]! -- @at entry1
#eval (demo.log.map (fun e => (e.key, e.val)))[1]! -- @at entry2
#eval (demo.log.map (fun e => (e.key, e.val)))[2]! -- @at entry3
#eval (demo.log.map (fun e => (e.key, e.val)))[3]! -- @at entry4
#eval ((compactTrace [] demo.log).map (·.1))[0]! -- @at before1
#eval ((compactTrace [] demo.log).map (·.1))[1]! -- @at before2
#eval ((compactTrace [] demo.log).map (·.1))[2]! -- @at before3
#eval ((compactTrace [] demo.log).map (·.1))[3]! -- @at before4
#eval ((compactTrace [] demo.log).map (·.2.1))[0]! -- @at fate1
#eval ((compactTrace [] demo.log).map (·.2.1))[1]! -- @at fate2
#eval ((compactTrace [] demo.log).map (·.2.1))[2]! -- @at fate3
#eval ((compactTrace [] demo.log).map (·.2.1))[3]! -- @at fate4
#eval ((compactTrace [] demo.log).map (·.2.2))[0]! -- @at after1
#eval ((compactTrace [] demo.log).map (·.2.2))[1]! -- @at after2
#eval ((compactTrace [] demo.log).map (·.2.2))[2]! -- @at after3
#eval ((compactTrace [] demo.log).map (·.2.2))[3]! -- @at after4

-- The teammate's walk goes oldest first: the reversed log, then the same `compactLog`.
#eval (demo.log.reverse.map (fun e => (e.key, e.val)))[0]! -- @at oldEntry1
#eval (demo.log.reverse.map (fun e => (e.key, e.val)))[1]! -- @at oldEntry2
#eval (demo.log.reverse.map (fun e => (e.key, e.val)))[2]! -- @at oldEntry3
#eval (demo.log.reverse.map (fun e => (e.key, e.val)))[3]! -- @at oldEntry4
#eval ((compactTrace [] demo.log.reverse).map (·.2.1))[0]! -- @at oldFate1
#eval ((compactTrace [] demo.log.reverse).map (·.2.1))[1]! -- @at oldFate2
#eval ((compactTrace [] demo.log.reverse).map (·.2.1))[2]! -- @at oldFate3
#eval ((compactTrace [] demo.log.reverse).map (·.2.1))[3]! -- @at oldFate4
#eval demo.compactOldest.log.map (fun e => (e.key, e.val)) -- @at oldestLog

end CompactEffects
