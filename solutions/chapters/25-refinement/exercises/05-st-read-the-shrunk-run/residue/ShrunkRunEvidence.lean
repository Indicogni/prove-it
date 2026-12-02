-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShrunkRunEvidence
Maintainer evidence for `ANSWERS.toml` of 25-05-st (not a learner file; under `residue/` so that the item does not read it as a part). The model and the
implementation are copies of `chapters/25-refinement/demos/OracleRun.lean`. Each answer is an
evaluation pinned by `#guard_msgs`. Checked by `./prove check` with `ShrunkRunEvidence.check.toml`.
-/
namespace ShrunkRunEvidence

/-- One request of the line protocol. -/
inductive Req where
  | put (k v : String)
  | del (k : String)
  | get (k : String)
  | compact

/-- The request as a line of the protocol. -/
def Req.toLine : Req → String
  | .put k v => s!"put {k} {v}"
  | .del k => s!"del {k}"
  | .get k => s!"get {k}"
  | .compact => "compact"

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The reply to a read: `found v`, or `missing`. -/
def reply : Option String → String
  | some v => s!"found {v}"
  | none => "missing"

/-- The model answers one request: the new model and the reply line. Compaction changes nothing
the model can see. -/
def Model.handle (m : Model) : Req → Model × String
  | .put k v => (fun k' => if k' = k then some v else m k', "ok")
  | .del k => (fun k' => if k' = k then none else m k', "ok")
  | .get k => (m, reply (m k))
  | .compact => (m, "ok")

/-- The model's replies to a sequence of requests. -/
def Model.replies (m : Model) : List Req → List String
  | [] => []
  | r :: rs =>
    let (m', out) := m.handle r
    out :: m'.replies rs

/-- The implementation under test: an append-only array of writes, oldest first; `none` is a
tombstone. -/
structure Imp where
  log : Array (String × Option String)

/-- Read `k`: the last write to `k` wins. -/
def Imp.get (s : Imp) (k : String) : Option String := Id.run do
  let mut ans : Option String := none
  for e in s.log do
    if e.1 = k then ans := e.2
  return ans

/-- Compaction: drop the tombstones, then keep only the newest write for each key. -/
def Imp.compact (s : Imp) : Imp := Id.run do
  let mut live : Array (String × Option String) := #[]
  for e in s.log do
    if e.2.isSome then live := live.push e
  let mut kept : Array (String × Option String) := #[]
  for e in live.reverse do
    if !(kept.any (fun o => o.1 = e.1)) then kept := kept.push e
  return ⟨kept.reverse⟩

/-- The implementation answers one request. -/
def Imp.handle (s : Imp) : Req → Imp × String
  | .put k v => (⟨s.log.push (k, some v)⟩, "ok")
  | .del k => (⟨s.log.push (k, none)⟩, "ok")
  | .get k => (s, reply (s.get k))
  | .compact => (s.compact, "ok")

/-- The implementation's replies to a sequence of requests. -/
def Imp.replies (s : Imp) : List Req → List String
  | [] => []
  | r :: rs =>
    let (s', out) := s.handle r
    out :: s'.replies rs

/-- The sequence the 8-request run found first (seed 4 of `demos/OracleRun.lean`, `#found`). -/
def found : List Req :=
  [.put "b" "2", .compact, .del "b", .compact, .compact, .put "a" "1", .del "a", .get "b"]

/-- The implementation's state after the first `n` requests of `found`. -/
def impAfter (n : Nat) : Imp :=
  (found.take n).foldl (fun s r => (s.handle r).1) (Imp.mk #[])

/-- The model's state after the first `n` requests of `found`. -/
def modelAfter (n : Nat) : Model :=
  (found.take n).foldl (fun m r => (m.handle r).1) Model.empty

/-! ## first_split: reads of `b` after 1 to 4 requests, model then implementation -/
/-- info: [(some "2", some "2"), (some "2", some "2"), (none, none), (none, some "2")] -/
#guard_msgs in
#eval [1, 2, 3, 4].map (fun n => (modelAfter n "b", (impAfter n).get "b"))

/-! ## log_after: entries in the implementation's log after request 4 -/
/-- info: 1 -/
#guard_msgs in
#eval (impAfter 4).log.size

/-! ## log_end: entries in the implementation's log after request 7 -/
/-- info: 3 -/
#guard_msgs in
#eval (impAfter 7).log.size

/-! ## model_reply, imp_reply: the replies to all eight requests -/
/-- info: (["ok", "ok", "ok", "ok", "ok", "ok", "ok", "missing"], ["ok", "ok", "ok", "ok", "ok", "ok", "ok", "found 2"]) -/
#guard_msgs in
#eval (Model.empty.replies found, (Imp.mk #[]).replies found)

end ShrunkRunEvidence
