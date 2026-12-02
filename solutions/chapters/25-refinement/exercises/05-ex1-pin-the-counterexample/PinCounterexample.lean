-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PinCounterexample
Warm-up for lesson 25-05. The oracle found four requests on which the implementation and the
model disagree. Here you pin down the model's side: what it replies to those four requests, to a
write followed by a read, and to the four requests for any key and any value.
-/
namespace PinCounterexample

/-- One request of the line protocol. -/
inductive Req where
  | put (k v : String)
  | del (k : String)
  | get (k : String)
  | compact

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

/-- The four requests left after shrinking. -/
def shrunk : List Req := [.put "b" "2", .del "b", .compact, .get "b"]

/-- The model's replies to the shrunk sequence. -/
-- >>> GAP g1 (warm-up): a closed statement about the model; let Lean evaluate both sides.
theorem model_shrunk : Model.empty.replies shrunk = ["ok", "ok", "ok", "missing"] := by
  decide
-- <<< GAP g1

/-- A write, then a read of the same key, for every key and every value. -/
-- >>> GAP g2 (warm-up): `k` and `v` are unknown; unfold the definitions and simplify.
theorem model_put_get (k v : String) :
    Model.empty.replies [.put k v, .get k] = ["ok", s!"found {v}"] := by
  simp [Model.replies, Model.handle, Model.empty, reply]
-- <<< GAP g2

/-- The shrunk sequence's shape, for every key and every value: the model answers `missing`. -/
-- >>> GAP g3 (warm-up): the same moves as in g2.
theorem model_forgets (k v : String) :
    Model.empty.replies [.put k v, .del k, .compact, .get k] = ["ok", "ok", "ok", "missing"] := by
  simp [Model.replies, Model.handle, Model.empty, reply]
-- <<< GAP g3

end PinCounterexample
