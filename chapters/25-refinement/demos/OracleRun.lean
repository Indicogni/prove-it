-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OracleRun
Lesson 25-05, the Lean-only oracle. `Model` is the key-value model of lessons 25-01 and 25-03,
answering requests of a line protocol. `Imp` is an implementation written the way production code
often is: an array, loops, and a compaction pass. A driver generates request sequences from seeds,
runs both, and compares their replies line by line; when they differ, it shrinks the sequence one
request at a time. How many sequences of 3 requests disagree? Of 8? What is left after
shrinking? At the end, every sequence of up to four requests is tried, none skipped.
-/
namespace OracleRun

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

/-- The first seed below `count` whose sequence of `len` requests differs, searching upward. -/
def firstFailure (len count : Nat) : Option Nat :=
  ((List.range count).filter (fun i => differs (genReqs i len))).head?

/-- Remove one request at a time, as long as the replies still differ. -/
def shrink : Nat → List Req → List Req
  | 0, rs => rs
  | fuel + 1, rs =>
    match (List.range rs.length).find? (fun i => differs (rs.eraseIdx i)) with
    | some i => shrink fuel (rs.eraseIdx i)
    | none => rs

/-- info: 0 -/
#guard_msgs in
#eval failures 3 1000

/-- info: 37 -/
#guard_msgs in
#eval failures 8 1000

/-- info: some 4 -/
#guard_msgs in
#eval firstFailure 8 1000

/-- info: ["put b 2", "compact", "del b", "compact", "compact", "put a 1", "del a", "get b"] -/
#guard_msgs in
#eval (genReqs 4 8).map Req.toLine

/-- info: ["put b 2", "del b", "compact", "get b"] -/
#guard_msgs in
#eval (shrink 20 (genReqs 4 8)).map Req.toLine

/-- info: (["ok", "ok", "ok", "missing"], ["ok", "ok", "ok", "found 2"]) -/
#guard_msgs in
#eval (Model.empty.replies (shrink 20 (genReqs 4 8)), (Imp.mk #[]).replies (shrink 20 (genReqs 4 8)))

#eval failures 3 1000 -- @at short
#eval failures 8 1000 -- @at long
#eval firstFailure 8 1000 -- @at first
#eval (genReqs 4 8).map Req.toLine -- @at found
#eval (shrink 20 (genReqs 4 8)).map Req.toLine -- @at shrunk
#eval (shrink 20 (genReqs 4 8)).length -- @at shrunkLen
#eval (Model.empty.replies (shrink 20 (genReqs 4 8)), (Imp.mk #[]).replies (shrink 20 (genReqs 4 8))) -- @at replies

/-! ## Every short sequence, not a sample -/

/-- Every request the generator can make: two keys, three values. -/
def alphabet : List Req :=
  [.put "a" "0", .put "a" "1", .put "a" "2", .put "b" "0", .put "b" "1", .put "b" "2",
   .del "a", .del "b", .get "a", .get "b", .compact]

/-- Every sequence of exactly `n` requests over the generator's alphabet. -/
def allSeqs : Nat → List (List Req)
  | 0 => [[]]
  | n + 1 => (allSeqs n).flatMap (fun rs => alphabet.map (fun r => r :: rs))

/-- How many sequences of exactly `n` requests there are, and how many of them differ. -/
def exhaust (n : Nat) : Nat × Nat :=
  ((allSeqs n).length, ((allSeqs n).filter differs).length)

/-- info: [(1, 0), (11, 0), (121, 0), (1331, 0)] -/
#guard_msgs in
#eval [exhaust 0, exhaust 1, exhaust 2, exhaust 3]

/-- info: (14641, 6) -/
#guard_msgs in
#eval exhaust 4

#eval [exhaust 0, exhaust 1, exhaust 2, exhaust 3] -- @at upTo3
#eval exhaust 4 -- @at len4
#eval alphabet.length -- @at alphabetSize

/-! ## The shrunk run, request by request -/

/-- The sequence the shrinker kept. -/
def shrunkSeq : List Req := [.put "b" "2", .del "b", .compact, .get "b"]

#guard (shrink 20 (genReqs 4 8)).map Req.toLine == shrunkSeq.map Req.toLine

/-- The model after a list of requests. -/
def Model.after (m : Model) : List Req → Model
  | [] => m
  | r :: rs => (m.handle r).1.after rs

/-- The implementation after a list of requests. -/
def Imp.after (s : Imp) : List Req → Imp
  | [] => s
  | r :: rs => (s.handle r).1.after rs

/-! ## For the lesson's tables: values printed without quotes -/

/-- Text that `#eval` prints as it is, without quotes. -/
structure Shown where
  text : String
  deriving Inhabited

instance : Repr Shown := ⟨fun s _ => Std.Format.text s.text⟩

/-- A value as the tables print it: `2`, or `none`. -/
def showVal : Option String → String
  | some v => v
  | none => "none"

/-- `Imp`'s log as the tables print it, oldest first: `(b, 2)` is a write of `2` under `b`, and
`(b, none)` is a tombstone. -/
def showLog (log : Array (String × Option String)) : Shown :=
  ⟨"[" ++ ", ".intercalate (log.toList.map (fun e => s!"({e.1}, {showVal e.2})")) ++ "]"⟩

#eval Shown.mk (shrunkSeq.map Req.toLine)[0]! -- @at req1
#eval Shown.mk (shrunkSeq.map Req.toLine)[1]! -- @at req2
#eval Shown.mk (shrunkSeq.map Req.toLine)[2]! -- @at req3
#eval Shown.mk (shrunkSeq.map Req.toLine)[3]! -- @at req4
#eval Shown.mk (showVal (Model.empty.after (shrunkSeq.take 1) "b")) -- @at model1
#eval Shown.mk (showVal (Model.empty.after (shrunkSeq.take 2) "b")) -- @at model2
#eval Shown.mk (showVal (Model.empty.after (shrunkSeq.take 3) "b")) -- @at model3
#eval Shown.mk (showVal (Model.empty.after (shrunkSeq.take 4) "b")) -- @at model4
#eval showLog (Imp.mk #[] |>.after (shrunkSeq.take 1)).log -- @at imp1
#eval showLog (Imp.mk #[] |>.after (shrunkSeq.take 2)).log -- @at imp2
#eval showLog (Imp.mk #[] |>.after (shrunkSeq.take 3)).log -- @at imp3
#eval showLog (Imp.mk #[] |>.after (shrunkSeq.take 4)).log -- @at imp4
#eval Shown.mk (Model.empty.replies shrunkSeq)[0]! -- @at specReply1
#eval Shown.mk (Model.empty.replies shrunkSeq)[1]! -- @at specReply2
#eval Shown.mk (Model.empty.replies shrunkSeq)[2]! -- @at specReply3
#eval Shown.mk (Model.empty.replies shrunkSeq)[3]! -- @at specReply4
#eval Shown.mk ((Imp.mk #[]).replies shrunkSeq)[0]! -- @at impReply1
#eval Shown.mk ((Imp.mk #[]).replies shrunkSeq)[1]! -- @at impReply2
#eval Shown.mk ((Imp.mk #[]).replies shrunkSeq)[2]! -- @at impReply3
#eval Shown.mk ((Imp.mk #[]).replies shrunkSeq)[3]! -- @at impReply4
#eval (firstFailure 8 1000).getD 0 -- @at firstSeed

end OracleRun
