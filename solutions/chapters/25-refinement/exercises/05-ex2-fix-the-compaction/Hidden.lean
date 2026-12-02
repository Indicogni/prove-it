-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FixCompaction.Hidden
open FixCompaction

/-- The state after running the requests from `s`. -/
def run (s : Imp) : List Req → Imp
  | [] => s
  | r :: rs => run (s.handle r).1 rs

/-- `true` when no key appears twice in the list. -/
def distinct : List String → Bool
  | [] => true
  | k :: ks => !ks.contains k && distinct ks

/-- `true` when the log holds at most one entry for each key. -/
def oneEach (s : Imp) : Bool :=
  distinct (s.log.toList.map Prod.fst)

-- @lesson 25-05
#guard Model.empty.replies shrunk == (Imp.mk #[]).replies shrunk

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "a" "1", .put "a" "3", .compact, .get "a"] == ["ok", "ok", "ok", "found 3"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "a" "1", .compact, .compact, .get "a"] == ["ok", "ok", "ok", "found 1"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "a" "1", .del "a", .put "a" "2", .compact, .get "a"] == ["ok", "ok", "ok", "ok", "found 2"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "a" "1", .put "b" "2", .del "a", .compact, .get "a", .get "b"] == ["ok", "ok", "ok", "ok", "missing", "found 2"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "b" "2", .del "b", .compact, .put "a" "1", .compact, .get "b", .get "a"] == ["ok", "ok", "ok", "ok", "ok", "missing", "found 1"]

-- @lesson 25-03
#guard oneEach (Imp.mk #[("a", some "1"), ("a", some "2"), ("b", some "3"), ("a", none), ("b", some "4")]).compact

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "c" "1", .compact, .get "c"] == ["ok", "ok", "found 1"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "user" "1", .put "user2" "2", .del "user", .compact, .get "user", .get "user2"] == ["ok", "ok", "ok", "ok", "missing", "found 2"]

-- @lesson 25-03
#guard (Imp.mk #[]).replies [.put "user2" "2", .put "user" "1", .del "user2", .compact, .get "user2", .get "user"] == ["ok", "ok", "ok", "ok", "missing", "found 1"]

-- @lesson 25-03
#guard oneEach (Imp.mk #[("a", some "1"), ("c", some "5"), ("b", some "3"), ("c", none), ("a", some "2"), ("user", some "7"), ("user2", some "8"), ("user", some "9")]).compact

-- @lesson 25-03
#guard (List.range 1000).all (fun i => oneEach (run (Imp.mk #[]) (genReqs i 8 ++ [.compact])))

-- @lesson 25-05
#guard failures 4 1000 == 0

-- @lesson 25-05
#guard failures 5 1000 == 0

-- @lesson 25-05
#guard failures 6 1000 == 0

-- @lesson 25-05
#guard failures 7 1000 == 0

-- @lesson 25-05
#guard failures 8 1000 == 0

-- @lesson 25-05
#guard failures 9 1000 == 0

-- @lesson 25-05
#guard failures 10 1000 == 0

end FixCompaction.Hidden
