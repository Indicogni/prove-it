-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
import Common.Text
/-!
# Common.Id
Course-wide identifiers (AUTHORING §7.1): chapters `NN`, lessons `NN-LL`, and graded items
(`NN-LL-exK`, `NN-LL-exKm`, `NN-LL-st`, `NN-mx`, `NN-review`, `NN-aiK`, `NN-gate`,
`NN-gate-twin`), with the folder each one lives in, and the parts of checkpoints, capstones and
mastery drills (`CP1-spec`, `capstone-essentials-sort`, `D1-software-twin`) and the reps
(`rep-04`; their folders are found by `Common.resolveItem`). Pure, tested with `#guard`. FROZEN.
-/

namespace Common

inductive ItemKind where
  /-- `NN-LL-exK`; `mathVariant` for `NN-LL-exKm`. -/
  | exercise (k : Nat) (mathVariant : Bool)
  /-- `NN-LL-st` -/
  | readState
  /-- `NN-mx` -/
  | mixed
  /-- `NN-review` -/
  | review
  /-- `NN-aiK` -/
  | ai (k : Nat)
  /-- `NN-gate` -/
  | gate
  /-- `NN-gate-twin` -/
  | gateTwin
  /-- A part of a set outside the chapters: `scope` is `CP1` (`CP3S`, …), `D1` or `capstone`
  (or `rep` for a rep, `rep-04`, whose `path` is its two digits);
  `path` the rest of the ID (`spec`, `spec-twin`, `st1`; `essentials-sort` for a capstone, whose
  name may hold `-`). The ID is `<scope>-<path>`; `chapter` is 0. -/
  | part (scope path : String)
  deriving Repr, BEq, Inhabited

structure ItemId where
  chapter : Nat
  /-- Present for exercises and read-the-state items only. -/
  lesson : Option Nat := none
  kind : ItemKind
  deriving Repr, BEq, Inhabited

/-- What a command-line ID names. -/
inductive Target where
  | chapter (nn : Nat)
  | lesson (nn ll : Nat)
  | item (id : ItemId)
  /-- A whole checkpoint or drill (`CP1`, `CP3S`, `D1`); a capstone is an item whose path names
  only the capstone (`capstone-essentials`), told apart when it is resolved. -/
  | set (scope : String)
  deriving Repr, BEq, Inhabited

private def twoDigits? (s : String) : Option Nat :=
  if s.length == 2 && s.toList.all Char.isDigit then s.toNat? else none

private def posNat? (s : String) : Option Nat :=
  if !s.isEmpty && s.toList.all Char.isDigit && s.toList.head? != some '0' then s.toNat? else none

/-- `CP1`, `CP3S`, `D2`: the scope of a checkpoint or a mastery drill. -/
def setScope? (s : String) : Option String :=
  let digits := fun (t : String) => !t.isEmpty && t.toList.all Char.isDigit
  if let some n := Text.dropPrefix? s "CP" then
    let last := n.toList.getLastD ' '
    if digits n || (digits (String.ofList n.toList.dropLast) && (last == 'S' || last == 'M')) then some s else none
  else if let some n := Text.dropPrefix? s "D" then (if digits n then some s else none) else none

/-- Parse an ID. Lesson `00` is valid (`NN-00` lanes, §7.1). -/
def Target.parse (s : String) : Option Target :=
  let ok := fun (t : String) => !t.isEmpty && t.toList.all fun ch => ch.isLower || ch.isDigit || ch == '-'
  if let some rest := Text.dropPrefix? s "rep-" then
    if rest.length == 2 && rest.toList.all Char.isDigit then some (.item { chapter := 0, kind := .part "rep" rest }) else none
  else if let some rest := Text.dropPrefix? s "capstone-" then
    if ok rest then some (.item { chapter := 0, kind := .part "capstone" rest }) else none
  else if let some sc := setScope? ((s.splitOn "-").headD "") then
    let rest := (s.drop (sc.length + 1)).toString
    if s == sc then some (.set sc) else if ok rest then some (.item { chapter := 0, kind := .part sc rest }) else none
  else
  match s.splitOn "-" with
  | [nn] => .chapter <$> twoDigits? nn
  | [nn, "mx"] => (fun c => .item { chapter := c, kind := .mixed }) <$> twoDigits? nn
  | [nn, "review"] => (fun c => .item { chapter := c, kind := .review }) <$> twoDigits? nn
  | [nn, "gate"] => (fun c => .item { chapter := c, kind := .gate }) <$> twoDigits? nn
  | [nn, "gate", "twin"] => (fun c => .item { chapter := c, kind := .gateTwin }) <$> twoDigits? nn
  | [nn, x] => do
    let c ← twoDigits? nn
    if let some k := Text.dropPrefix? x "ai" then
      return .item { chapter := c, kind := .ai (← posNat? k) }
    return .lesson c (← twoDigits? x)
  | [nn, ll, x] => do
    let c ← twoDigits? nn
    let l ← twoDigits? ll
    if x == "st" then return .item { chapter := c, lesson := some l, kind := .readState }
    let k ← Text.dropPrefix? x "ex"
    if k.endsWith "m" then
      let k' := String.ofList (k.toList.dropLast)
      return .item { chapter := c, lesson := some l, kind := .exercise (← posNat? k') true }
    return .item { chapter := c, lesson := some l, kind := .exercise (← posNat? k) false }
  | _ => none

namespace ItemId

protected def toString (i : ItemId) : String :=
  let nn := pad2 i.chapter
  let ll := (i.lesson.map pad2).getD "00"
  match i.kind with
  | .exercise k m => s!"{nn}-{ll}-ex{k}{if m then "m" else ""}"
  | .readState => s!"{nn}-{ll}-st"
  | .mixed => s!"{nn}-mx"
  | .review => s!"{nn}-review"
  | .ai k => s!"{nn}-ai{k}"
  | .gate => s!"{nn}-gate"
  | .gateTwin => s!"{nn}-gate-twin"
  | .part sc p => s!"{sc}-{p}"

instance : ToString ItemId := ⟨ItemId.toString⟩

def parse? (s : String) : Option ItemId :=
  match Target.parse s with
  | some (.item i) => some i
  | _ => none

/-- The lesson an item belongs to (`NN-LL`), when it has one. -/
def lessonId? (i : ItemId) : Option String :=
  i.lesson.map fun l => s!"{pad2 i.chapter}-{pad2 l}"

/-- Where the item's folder is, relative to its chapter folder: a subfolder, and either the
exact folder name (`some`) or a folder-name prefix that a `-kebab-slug` follows (`none`). -/
def location (i : ItemId) : String × String × Bool :=
  let ll := (i.lesson.map pad2).getD "00"
  match i.kind with
  | .exercise k m => ("exercises", s!"{ll}-ex{k}{if m then "m" else ""}-", false)
  | .readState => ("exercises", s!"{ll}-st-", false)
  | .mixed => ("exercises", "mx-", false)
  | .review => ("", "review", true)
  | .ai k => ("ai", s!"{k}-", false)
  | .gate => ("", "gate", true)
  | .gateTwin => ("gate", "twin", true)
  | .part _ _ => ("", "", true)

/-- Gates and twins, and every part of a checkpoint, drill or capstone, are graded with the gate
rules (§7.9: `banned = "gate"`, `IO` refused) and a remediation lesson per check. -/
def isGate (i : ItemId) : Bool := i.kind == .gate || i.kind == .gateTwin || i.kind matches .part _ _

/-- A part of a checkpoint, drill or capstone, or a rep. -/
def isPart (i : ItemId) : Bool := i.kind matches .part _ _

/-- A ten-minute rep (`rep-04`, CURRICULUM §4.13): graded with the gate rules like a part, but at
its README's `lesson:`, with hints, and in no set. -/
def isRep (i : ItemId) : Bool := i.kind matches .part "rep" _

end ItemId

/-- The package a chapter number belongs to by default (§4.1, §6). Chapters 40–45 have their
core folder under `chapters/` and may also have math-lens extras under `math/chapters/`;
resolvers try core first. -/
def chapterPackage (nn : Nat) : Package :=
  if (30 ≤ nn && nn ≤ 36) || nn == 46 then .math else .core

/-- The prefix of a chapter folder name: `05-`. -/
def chapterDirPrefix (nn : Nat) : String := pad2 nn ++ "-"

#guard (ItemId.parse? "05-02-ex1").map toString == some "05-02-ex1"
#guard (ItemId.parse? "05-02-ex1m").map toString == some "05-02-ex1m"
#guard (ItemId.parse? "05-02-ex1m").map (·.kind) == some (.exercise 1 true)
#guard (ItemId.parse? "05-02-st").map toString == some "05-02-st"
#guard (ItemId.parse? "08-mx").map toString == some "08-mx"
#guard (ItemId.parse? "05-review").map toString == some "05-review"
#guard (ItemId.parse? "05-ai2").map toString == some "05-ai2"
#guard (ItemId.parse? "05-gate").map toString == some "05-gate"
#guard (ItemId.parse? "05-gate-twin").map toString == some "05-gate-twin"
#guard Target.parse "05" == some (.chapter 5)
#guard Target.parse "05-02" == some (.lesson 5 2)
#guard Target.parse "01-00" == some (.lesson 1 0)
#guard Target.parse "5-02" == none
#guard Target.parse "05-02-ex0" == none
#guard Target.parse "05-02-ex" == none
#guard Target.parse "05-ai" == none
#guard Target.parse "05-02-xx1" == none
#guard (ItemId.parse? "05-02-ex1").map (·.location) == some ("exercises", "02-ex1-", false)
#guard (ItemId.parse? "05-gate-twin").map (·.location) == some ("gate", "twin", true)
#guard (ItemId.parse? "05-02-ex1").bind (·.lessonId?) == some "05-02"
#guard chapterPackage 31 == .math && chapterPackage 41 == .core
#guard (ItemId.parse? "CP1-spec-twin").map (·.kind) == some (.part "CP1" "spec-twin")
#guard (ItemId.parse? "CP3S-st1").map toString == some "CP3S-st1"
#guard (ItemId.parse? "capstone-stack-vm-spec").map toString == some "capstone-stack-vm-spec"
#guard (ItemId.parse? "D2-math-twin").map (·.kind) == some (.part "D2" "math-twin")
#guard Target.parse "CP2" == some (.set "CP2") && Target.parse "D1" == some (.set "D1")
#guard (ItemId.parse? "rep-04").map (·.kind) == some (.part "rep" "04") && (ItemId.parse? "rep-04").map toString == some "rep-04"
#guard (ItemId.parse? "rep-4") == none && (ItemId.parse? "rep-04-twin") == none && (ItemId.parse? "rep-04").any (·.isRep)
#guard Target.parse "CP" == none && Target.parse "CP1-Spec" == none && Target.parse "Dx-a" == none

end Common
