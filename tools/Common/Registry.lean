-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common.Basic
import Common.WorkerSchema
/-!
# Common.Registry
The schemas of the generated tactic and construct registries and the structural kinds
(AUTHORING §3.7, §9.4: `generated/tactics.{core,math}.json`, `generated/constructs.{core,math}.json`,
`generated/structural-kinds.json`), the path lists the policy reads, and the two pure rules the
policy needs: does an entry's predicate admit a tactic node, and is a lesson allowed to use
something introduced at given lessons on every path through it. FROZEN.
-/

namespace Common
open Lean (Json ToJson FromJson toJson fromJson?)

/-- A predicate on a tactic node's sub-nodes. `none` means "either way". -/
structure TacticPredicate where
  only : Option Bool
  usingClause : Option Bool
  «generalizing» : Option Bool
  withClause : Option Bool
  /-- `some true`: an `at` location is required; `some false`: forbidden. -/
  location : Option Bool
  /-- Config items this entry allows (`+kernel`, …). Every other item is denied (§3.7 rule 2). -/
  config : Array String
  indexedMajor : Option Bool
  deriving Repr, BEq, Inhabited, ToJson, FromJson

def TacticPredicate.any : TacticPredicate :=
  { only := none, usingClause := none, «generalizing» := none, withClause := none,
    location := none, config := #[], indexedMajor := none }

private def optOk (want : Option Bool) (have_ : Bool) : Bool :=
  (want.map (· == have_)).getD true

/-- Does the predicate admit this node shape? -/
def TacticPredicate.admits (p : TacticPredicate) (s : TacticShape) : Bool :=
  optOk p.only s.only && optOk p.usingClause s.usingClause &&
  optOk p.«generalizing» s.«generalizing» && optOk p.withClause s.withClause &&
  optOk p.location s.location.isSome &&
  s.config.all p.config.contains &&
  (match p.indexedMajor, s.indexedMajor with
   | some w, some h => w == h
   | some true, none => false
   | _, _ => true)

/-- The lesson that introduces an entry on one path. `path = "*"` means every path. A
reading-only introduction (owner rulings 0006 #4 and #7: the spoken-reading card at 00-03, `def`
at 01-01) lets course text show the entry from that lesson (`{{name}}`, the "Notation so far"
card) but not a learner region or a reference solution write it: the policy skips it. -/
structure Intro where
  path : String
  lesson : String
  readingOnly : Option Bool := none
  deriving Repr, BEq, Inhabited, FromJson

/-- `readingOnly` is written only when set, so the generated registries change only where a row
is marked. -/
instance : ToJson Intro := ⟨fun i => Json.mkObj ([("path", toJson i.path), ("lesson", toJson i.lesson)] ++
  if i.readingOnly == some true then [("readingOnly", toJson true)] else [])⟩

structure TacticEntry where
  /-- Stable id: `simp`, `simp-only`, `decide-kernel`, … -/
  id : String
  /-- The name prose uses (`{{tactic <;>}}`), from the schedule seed: `<;>` for `then-all`, `cases`
  for every `cases` form. `none` only in files written before it existed. -/
  name : Option String := none
  /-- Syntax kind, for example `Lean.Parser.Tactic.simp`. -/
  kind : String
  predicate : TacticPredicate
  /-- `core` or `math`. -/
  package : String
  introducedBy : Array Intro
  meaning : String
  territory : String
  fails : String
  versionScoped : Bool
  /-- The demo file that proves the entry exists on the pin. -/
  demo : String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

structure ConstructEntry where
  id : String
  /-- The name prose uses (`{{name Iff.mp}}`): the constant for a library constant, else the
  schedule token (`∧`, `⟨…⟩`). `none` only in files written before it existed. -/
  name : Option String := none
  /-- A syntax kind, when the construct is syntax. -/
  kind : Option String
  /-- A constant name, when the construct is a library constant. -/
  constant : Option String
  introducedBy : Array Intro
  /-- The spoken reading, for notation. -/
  reading : Option String
  meaning : String
  demo : String
  /-- Library constants are listed but do not count toward the six per lesson (§3.7 rule 1). -/
  counts : Bool
  deriving Repr, BEq, Inhabited, ToJson, FromJson

structure TacticRegistry where
  v : Nat
  toolchain : String
  package : String
  entries : Array TacticEntry
  deriving Repr, Inhabited, ToJson, FromJson

structure ConstructRegistry where
  v : Nat
  toolchain : String
  package : String
  entries : Array ConstructEntry
  deriving Repr, Inhabited, ToJson, FromJson

/-- Syntax kinds that are always allowed (§3.7 rule 3), generated from a probe file. -/
structure StructuralKinds where
  v : Nat
  toolchain : String
  kinds : Array String
  deriving Repr, Inhabited, ToJson, FromJson

/-- One generated path: its lessons in order (§4.2). -/
structure PathList where
  name : String
  lessons : Array String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The paths whose lesson list contains `lesson`. -/
def pathsThrough (paths : Array PathList) (lesson : String) : Array PathList :=
  paths.filter (·.lessons.contains lesson)

/-- Is something introduced by `intros` available at `lesson` on path `p` (introduced at
`lesson` or earlier on that path)? -/
def availableOn (p : PathList) (intros : Array Intro) (lesson : String) : Bool :=
  match p.lessons.findIdx? (· == lesson) with
  | none => false
  | some at_ =>
    intros.any fun i => i.readingOnly != some true &&
      (i.path == "*" || i.path == p.name) &&
      ((p.lessons.findIdx? (· == i.lesson)).map (fun j => decide (j ≤ at_))).getD false

/-- Available on every path through `lesson` (§3.7 rule 5). A lesson on no path (an orphan or
an experimental lesson) is checked against course order: every path list is consulted and the
entry must be introduced at or before it on at least one. -/
def availableOnEveryPath (paths : Array PathList) (intros : Array Intro) (lesson : String) : Bool :=
  let ps := pathsThrough paths lesson
  if ps.isEmpty then false else ps.all (availableOn · intros lesson)

private def sw : PathList := { name := "software", lessons := #["04-03", "05-01", "05-02", "05-03"] }
private def ma : PathList := { name := "math-express", lessons := #["05-01", "05-03"] }
#guard availableOnEveryPath #[sw, ma] #[{ path := "*", lesson := "05-01" }] "05-03"
#guard !availableOnEveryPath #[sw, ma] #[{ path := "*", lesson := "05-02" }] "05-03"
#guard availableOnEveryPath #[sw, ma] #[{ path := "software", lesson := "05-02" },
                                         { path := "math-express", lesson := "05-01" }] "05-03"
#guard !availableOnEveryPath #[sw, ma] #[{ path := "*", lesson := "05-01" }] "09-09"
#guard !availableOnEveryPath #[sw, ma] #[{ path := "*", lesson := "05-01", readingOnly := some true }] "05-03"
#guard availableOnEveryPath #[sw, ma] #[{ path := "*", lesson := "04-03", readingOnly := some true },
                                         { path := "*", lesson := "05-01" }] "05-03"

#guard TacticPredicate.any.admits TacticShape.plain
#guard !TacticPredicate.any.admits { TacticShape.plain with config := #["+arith"] }
#guard ({ TacticPredicate.any with config := #["+kernel"] }).admits { TacticShape.plain with config := #["+kernel"] }
#guard !({ TacticPredicate.any with only := some true }).admits TacticShape.plain
#guard !({ TacticPredicate.any with location := some false }).admits { TacticShape.plain with location := some "at h" }
#guard !({ TacticPredicate.any with indexedMajor := some true }).admits TacticShape.plain

end Common
