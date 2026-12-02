-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GeneratorEvidence
Maintainer evidence for `ANSWER.md` of 25-ai2 (not a learner file). The model and the
implementation are copies of `chapters/25-refinement/demos/OracleRun.lean`; the generator is a
copy of `chapters/25-refinement/ai/2-oracle-overclaim/output/Generator.lean.txt`. No test case of
the assistant's generator tried here differs, and the four-request sequence of the reference
answer does.
-/
namespace GeneratorEvidence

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

/-- One step of a pseudo-random generator (a linear congruential generator). -/
def nextSeed (s : Nat) : Nat := (s * 1103515245 + 12345) % 2147483648

/-- Request number `i` of a test case. Every key name carries the request number, so tests never
collide with each other: a put writes a fresh key, a delete targets a fresh key, a get reads a
key written by an earlier request (or a fresh one), and a compaction runs now and then. -/
def genReq (seed i : Nat) : Req :=
  let r := nextSeed (seed + i) / 65536
  match r % 4 with
  | 0 => Req.put s!"k{i}" (toString (r % 10))
  | 1 => Req.del s!"k{i}"
  | 2 => Req.get s!"k{r % (i + 1)}"
  | _ => Req.compact

/-- A test case: `n` requests from one seed. -/
def genCase (seed n : Nat) : List Req :=
  (List.range n).map (genReq seed)

/-- `true` when the two programs give different replies to the same requests. -/
def differs (rs : List Req) : Bool :=
  Model.empty.replies rs != (Imp.mk #[]).replies rs

/-- How many of the seeds `0` to `count - 1` give a test case of `len` requests that differs. -/
def failures (len : Nat) : Nat → Nat
  | 0 => 0
  | i + 1 => failures len i + (if differs (genCase i len) then 1 else 0)

/-- info: (0, 0, 0) -/
#guard_msgs in
#eval (failures 3 1000, failures 8 1000, failures 20 1000)

/-- info: true -/
#guard_msgs in
#eval differs [Req.put "k1" "2", Req.del "k1", Req.compact, Req.get "k1"]

/-- info: (["ok", "ok", "ok", "missing"], ["ok", "ok", "ok", "found 2"]) -/
#guard_msgs in
#eval (Model.empty.replies [Req.put "k1" "2", Req.del "k1", Req.compact, Req.get "k1"],
  (Imp.mk #[]).replies [Req.put "k1" "2", Req.del "k1", Req.compact, Req.get "k1"])

end GeneratorEvidence
