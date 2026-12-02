-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImpDecideStuck
Lesson 25-05: closed statements about the replies, given to `decide`: the model's replies to the
shrunk sequence, the implementation's replies to a sequence with no compaction in it, and the
implementation's replies to the shrunk sequence. The model and the implementation are copies of
`OracleRun.lean` (files do not import each other). Which of the three can `decide` evaluate?
-/
namespace ImpDecideStuck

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

/-- The four requests left after shrinking. -/
def shrunk : List Req := [.put "b" "2", .del "b", .compact, .get "b"]

/-- The model's replies to the shrunk sequence, evaluated by `decide`. -/
theorem model_replies_shrunk : Model.empty.replies shrunk = ["ok", "ok", "ok", "missing"] := by
  decide

/-- The implementation's replies to a write, a delete and a read, with no compaction, given to
`decide`. -/
theorem imp_replies_no_compact :
    (Imp.mk #[]).replies [.put "b" "2", .del "b", .get "b"] = ["ok", "ok", "missing"] := by
  decide

/-- The implementation's replies to the shrunk sequence, given to `decide`. -/
theorem imp_replies_shrunk : (Imp.mk #[]).replies shrunk = ["ok", "ok", "ok", "found 2"] := by
  decide

-- The same claim about the implementation, as a test that runs compiled code.
#guard (Imp.mk #[]).replies shrunk == ["ok", "ok", "ok", "found 2"]

end ImpDecideStuck
