-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OracleOverclaim
AI item 25-ai2. The key-value model and the implementation under test from lesson 25-05, copied
unchanged from `chapters/25-refinement/demos/OracleRun.lean`, and the comparison the oracle runs.
You write one request sequence: a run the assistant's generator could never produce, on which the
two programs disagree. The file leaves out the generator itself (it is in
`output/Generator.lean.txt`) and everything about the service except its replies.
-/
namespace OracleOverclaim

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

/-- `true` when the two programs give different replies to the same requests. -/
def differs (rs : List Req) : Bool :=
  Model.empty.replies rs != (Imp.mk #[]).replies rs

-- >>> GAP s1 (ai): a request sequence on which the model and the implementation reply differently
def seq : List Req :=
  [Req.put "k1" "2", Req.del "k1", Req.compact, Req.get "k1"]
-- <<< GAP s1

end OracleOverclaim
