-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixCompaction
Core exercise for lesson 25-05. `Imp` is the implementation the oracle tested: an append-only
array of writes, oldest first, where `none` is a tombstone. Its compaction answered `found 2` where
the model answered `missing`. Write a compaction that keeps one entry per key and changes no read.
The generator, the comparison and the failure count from the lesson are supplied below it.
-/
namespace FixCompaction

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

/-- The implementation under test: an append-only array of writes, oldest first; `none` is a
tombstone. -/
structure Imp where
  log : Array (String × Option String)
  deriving Inhabited

/-- Read `k`: the last write to `k` wins. -/
def Imp.get (s : Imp) (k : String) : Option String := Id.run do
  let mut ans : Option String := none
  for e in s.log do
    if e.1 = k then ans := e.2
  return ans

/-- Compaction: keep at most one entry for each key, so that every read answers as before. The
teammate's version, which the oracle caught, dropped the tombstones first and then kept the newest
write for each key:

```
  let mut live : Array (String × Option String) := #[]
  for e in s.log do
    if e.2.isSome then live := live.push e
  let mut kept : Array (String × Option String) := #[]
  for e in live.reverse do
    if !(kept.any (fun o => o.1 = e.1)) then kept := kept.push e
  return ⟨kept.reverse⟩
```
-/
-- >>> GAP s1 (core): one entry per key at most, and every read answers as it did before.
def Imp.compact (s : Imp) : Imp :=
  let newestFirst := s.log.toList.reverse
  let kept := newestFirst.foldl
    (fun acc e => if acc.any (fun o => o.1 = e.1) then acc else acc ++ [e]) []
  ⟨(kept.filter (fun e => e.2.isSome)).reverse.toArray⟩
-- <<< GAP s1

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

/-- `n` requests from a seed, over two keys and three values. -/
def genReqs (seed : Nat) : Nat → List Req
  | 0 => []
  | n + 1 =>
    let s := nextSeed seed
    let r := s / 65536
    let k := if r % 2 = 0 then "a" else "b"
    let req := match r / 2 % 4 with
      | 0 => Req.put k (toString (r / 8 % 3))
      | 1 => Req.del k
      | 2 => Req.get k
      | _ => Req.compact
    req :: genReqs s n

/-- `true` when the two programs give different replies to the same requests. -/
def differs (rs : List Req) : Bool :=
  Model.empty.replies rs != (Imp.mk #[]).replies rs

/-- How many of the seeds `0` to `count - 1` give a sequence of `len` requests that differs. -/
def failures (len : Nat) : Nat → Nat
  | 0 => 0
  | i + 1 => failures len i + (if differs (genReqs i len) then 1 else 0)

/-- The four requests the oracle's shrinker kept. -/
def shrunk : List Req := [.put "b" "2", .del "b", .compact, .get "b"]

end FixCompaction
