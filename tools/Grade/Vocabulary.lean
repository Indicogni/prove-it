-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Vocabulary
Check 11 (AUTHORING §5.1, §8.5): the bodies of `learner_defs` and `learner_statements`, followed
through the learner's own declarations, reference only

* the item's `vocabulary` (an entry names a constant and the constants under it: `List.Perm`
  allows `List.Perm.cons`; a short name matches by suffix: `Sorted` is `<File>.Sorted`);
* the logical core: `Eq`, `Ne`, `And`, `Or`, `Not`, `Iff`, `Exists`, `True`, `False`, numerals, the
  arithmetic and order classes (`+ - * / % ^`, `≤ < ≥ >`, `∣`, unary `-`), `Bool` literals;
* instances Lean inserts (a constant whose last component starts with `inst`, or whose type is a
  core class, as Mathlib's `Zero.toOfNat0`), theorems (a proof
  inside a definition names no notion), and the types of the definition's own signature (which
  the starter supplies);
* three keywords for definition-writing items: `"match"` allows the eliminators of the
  signature's types (`casesOn`, `rec`, `brecOn`, …) and their plumbing, and leaves the matchers
  (`f.match_1`) unread, `"constructors"` their
  constructors, `"if"` allows `ite`, `dite` and `decide`.

The walk reads the compiled definition, not the pre-definition: structural recursion is its
`brecOn` and `below` terms, so a vocabulary entry that names a type (`Tree`) allows every constant
under it, `Tree.brecOn` and `Tree.rec` included; an item that asks for one eliminator denies the
others (`constructs_deny = ["match"]`) or names it in `names_used` (open-41-02-vocabulary-match).

Never, whatever the vocabulary says: the implementation and the mutants (`GradeRequest.forbidVocab`);
and the objects the `kills` theorems name (data definitions of the challenge in their statements)
unless the vocabulary names one exactly.
This blocks the two cheap answers: "f equals the reference" and a statement that re-implements
the function (§5.1). A supplied definition is allowed only through the vocabulary. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def logicalCore : Array Name := #[``Eq, ``Ne, ``And, ``Or, ``Not, ``Iff, ``Exists, ``True, ``False,
  ``OfNat.ofNat, ``HAdd.hAdd, ``HSub.hSub, ``HMul.hMul, ``HDiv.hDiv, ``HMod.hMod, ``HPow.hPow,
  ``LE.le, ``LT.lt, ``GE.ge, ``GT.gt, ``Neg.neg, ``Dvd.dvd, ``Bool.true, ``Bool.false, ``sorryAx,
  ``outParam, ``optParam,
  -- the equality transport a compiled `match` on an indexed family writes (open-40-engine-requests §5)
  ``Eq.refl, ``Eq.ndrec, ``Eq.rec, ``HEq, ``HEq.refl, ``HEq.rec, ``HEq.ndrec, ``False.elim]

def eliminatorSuffixes : List String :=
  ["casesOn", "rec", "recOn", "brecOn", "below", "binductionOn", "noConfusion", "noConfusionType", "ibelow", "ctorIdx"]

def matchPlumbing : Array Name := #[``PUnit, ``PUnit.unit, ``PProd, ``PProd.mk, ``PProd.fst, ``PProd.snd,
  ``Unit, ``Unit.unit, ``PSigma, ``PSigma.mk, ``PSigma.fst, ``PSigma.snd]

/-- Does vocabulary entry `v` allow constant `k`? -/
def vocabAllows (vocab : Array String) (k : Name) : Bool :=
  let s := k.toString
  vocab.any fun v => s == v || s.endsWith ("." ++ v) || s.startsWith (v ++ ".") || (s.splitOn ("." ++ v ++ ".")).length > 1

#guard vocabAllows #["Sorted", "List.Perm"] `Sorting.Sorted && vocabAllows #["List.Perm"] `List.Perm.cons
#guard !vocabAllows #["List.count"] `List.countP && !vocabAllows #["Sorted"] `NotSorted

/-- Is `k` an instance Lean inserts (`instHAdd`, `List.instMembership`, `instDecidableEqNat`)? -/
def instanceLike (k : Name) : Bool := match k with
  | .str _ s => s.startsWith "inst"
  | _ => false

/-- The result type of a (possibly dependent) function type. -/
def resultOf : Expr → Expr
  | .forallE _ _ b _ => resultOf b
  | e => e

/-- The arithmetic and order classes of the logical core. -/
def coreClasses : Array Name := #[``OfNat, ``LE, ``LT, ``Add, ``Sub, ``Mul, ``Div, ``Mod, ``Pow, ``Neg,
  ``Dvd, ``HAdd, ``HSub, ``HMul, ``HDiv, ``HMod, ``HPow, ``Zero, ``One, ``NatCast]

/-- Does `k` only provide a core class for some type (its type ends in `OfNat α n`, `LE α`, …)?
Mathlib's numerals and orders reach those through instances not named `inst…` (`Zero.toOfNat0`,
`Preorder.toLE`; the math package's kills items). -/
def coreClassInstance (env : Environment) (k : Name) : Bool :=
  ((env.find? k).bind fun ci => (resultOf ci.type).getAppFn.constName?).any coreClasses.contains

/-- Declarations Lean generates for a definition: the matcher of a `match` (`f.match_1`, also one
it reuses from a supplied definition of the same shape), `_sparseCasesOn_<n>`, `_proof_<n>`,
`_unary` and the equation lemmas `eq_<n>`. They are part of the definition that reaches them, so
check 11 follows their bodies instead of judging their names (open-21-04-vocabulary-noise,
open-25-ai1-match-aux, open-26-mx-vocabulary). -/
def isAuxDecl (k : Name) : Bool := match k with
  | .str _ s => s.startsWith "match_" || s.startsWith "_sparseCasesOn_" || s.startsWith "_proof_" ||
      s == "_unary" || s == "_binary" || (s.startsWith "eq_" && (s.drop 3).all Char.isDigit && s.length > 3)
  | _ => false

#guard isAuxDecl `F.reply.match_1 && isAuxDecl `F.x._proof_2 && isAuxDecl `F.f.eq_1 && !isAuxDecl `F.eq_of_beq

/-- The constants of `e`, without the arguments of `sorryAx` (the `Lean.Name` tag a `sorry` that
error recovery inserted carries is not a notion the learner used). -/
def constantsNoSorry (e : Expr) : Array Name :=
  (e.replace fun x => if x.isAppOf ``sorryAx then some (.const ``sorryAx []) else none).getUsedConstants

def checkVocabulary : Check := fun c => do
  let roots := (c.req.learnerDefs ++ c.req.learnerStatements).filterMap fun n => (c.resolveInChallenge n).map (n, ·)
  -- the objects the kills theorems name: data definitions of the challenge
  let learnerNames := roots.map (·.2)
  let objects : Array Name := Id.run do
    let mut out := #[]
    for k in c.req.kills do
      let some kn := c.resolveInChallenge k | continue
      let some ci := c.challenge.find? kn | continue
      for x in ci.type.getUsedConstants do
        if !c.inChallenge x || learnerNames.contains x || out.contains x then continue
        match c.challenge.find? x with
        | some (.defnInfo d) =>
          -- a predicate (its type ends in `Prop` or a sort) is a notion, not an object
          let rec target : Expr → Expr | .forallE _ _ b _ => target b | e => e
          unless (target d.type).isSort do out := out.push x
        | _ => pure ()
    return out
  -- an object the item's vocabulary names exactly is the author's choice (a setoid a lifted
  -- definition must name, 41-03-ex4m); the implementation and its mutants never are
  let forbidden := fun (vocab : Array String) (k : Name) => c.req.forbidVocab.any (nameMatches · k.toString) ||
    (objects.contains k && !vocab.any fun v => k.toString == v || k.toString.endsWith ("." ++ v))
  let mut fs := #[]
  for (header, root) in roots do
    -- the definition's own list (`vocabulary_by_name`), else the item's
    let vocab := ((c.req.vocabularyByName.find? fun (n, _) => n == header || nameMatches n root.toString).map (·.2)).getD c.req.vocabulary
    let some sig := c.challenge.find? root | continue
    let sigConsts := sig.type.getUsedConstants
    let sigTypes := sigConsts.filter fun t => (c.graded.find? t) matches some (.inductInfo _)
    let special := fun (k : Name) =>
      (vocab.contains "match" && (matchPlumbing.contains k || sigTypes.any fun t =>
        eliminatorSuffixes.any fun s => k == t ++ Name.mkSimple s)) ||
      (vocab.contains "constructors" && sigTypes.any fun t =>
        match c.graded.find? t with | some (.inductInfo i) => i.ctors.contains k | _ => false) ||
      -- the `Decidable` instance of an `if`'s condition, whatever its name (`Nat.decLt`,
      -- `Nat.decidable_dvd`: open-CP2-requests §4.2), and any `*.match_<n>` a `match` compiles to
      -- (§3, option c)
      (vocab.contains "if" && ([``ite, ``dite, ``Decidable.decide, ``Decidable].contains k ||
        (c.graded.find? k).any fun ci => (resultOf ci.type).getAppFn.constName? == some ``Decidable)) ||
      (vocab.contains "match" && match k with | .str _ s => s.startsWith "match_" | _ => false)
    let own := fun (k : Name) => c.inGraded k && (!c.challenge.contains k || userDecl k == root) &&
      c.partOf? k != some .appended
    let some rootCi := c.graded.find? root | continue
    -- a definition with an elaboration error is reported by that error (and its `sorry`), not
    -- judged here (as check 9 does)
    let hasErr := match (c.gradedOut.decls.find? (·.name == (userDecl root).toString)).bind (·.range) with
      | some r => c.gradedOut.messages.any fun m => m.severity == "error" && r.line ≤ m.range.line && m.range.line ≤ r.endLine
      | none => false
    if hasErr then continue
    let mut seen : NameSet := {}
    -- (constant, the learner declaration it was reached through)
    let mut todo : Array (Name × Name) := ((rootCi.value? (allowOpaque := true)).map constantsNoSorry).getD #[] |>.map (·, root)
    let mut bad : Array (Name × Name × String) := #[]
    while h : todo.size > 0 do
      let (k, via) := todo.back
      todo := todo.pop
      if seen.contains k then continue
      seen := seen.insert k
      if forbidden vocab k then
        let why := if objects.contains k then "one of the objects the locked theorems name: a definition that lists the objects says nothing about the property"
          else "the implementation it is meant to judge (or a wrong version of it): say what the result must satisfy, not how it is computed"
        bad := bad.push (k, via, why); continue
      -- a matcher or sparse `casesOn` of a supplied definition, reached through the learner's own
      -- `match` when the vocabulary has `"match"`: plumbing, not followed (open-capstone-stack-vm-
      -- requests §1); any other generated auxiliary is followed as part of the definition
      -- the definition's own matcher too: its body is the match compiler's (`casesOn`, `HEq`,
      -- `Eq.ndrec`), the arms are arguments in the definition itself (open-40-engine-requests §5)
      let plumbing := vocab.contains "match" && match k with
        | .str _ s => s.startsWith "match_" || s.startsWith "_sparseCasesOn_"
        | _ => false
      if plumbing then continue
      if own k || isAuxDecl k then
        if let some ci := c.graded.find? k then
          let more := ci.type.getUsedConstants ++
            (if ci matches .thmInfo _ then #[] else ((ci.value? (allowOpaque := true)).map constantsNoSorry).getD #[])
          todo := todo ++ more.map (·, if userDecl k == root || isAuxDecl k then via else userDecl k)
        continue
      -- a matcher or sparse `casesOn` of a supplied definition, reached through the learner's
      -- own `match` (Lean reuses one of the same shape): plumbing, not a notion
      -- (open-capstone-stack-vm-requests §1)
      let auxMatcher := vocab.contains "match" && match k with
        | .str _ s => s.startsWith "match_" || s.startsWith "_sparseCasesOn_"
        | _ => false
      if c.inChallenge k then
        unless vocabAllows vocab k || auxMatcher do bad := bad.push (k, via, "a definition the exercise supplies that its vocabulary does not include")
        continue
      let isThm := (c.graded.find? k) matches some (.thmInfo _)
      let core := logicalCore.contains k && !c.req.vocabularyDeny.any (nameMatches · k.toString)
      -- the structural-recursion plumbing (`PProd`, `PUnit`, `Unit`) is no notion (open-11-01 §3)
      unless vocabAllows vocab k || core || instanceLike k || coreClassInstance c.graded k || isThm || sigConsts.contains k || special k ||
          matchPlumbing.contains k do
        bad := bad.push (k, via, "not in this exercise's vocabulary")
    for (k, via, why) in bad do
      let through := if via == root then "" else s!" (through your `{privateToUserName via}`)"
      let allowed := if vocab.isEmpty then "logic and arithmetic only" else
        s!"{", ".intercalate ((vocab.filter (!["match", "constructors", "if"].contains ·)).toList.map (s!"`{·}`"))}, logic and arithmetic"
      fs := fs.push (Finding.mk' .vocabulary .fail
        s!"`{header}` uses `{privateToUserName k}`{through}, {why} (allowed: {allowed})"
        (decl := some header) (line := lineOf c.gradedOut root))
  if fs.isEmpty then
    fs := #[Finding.mk' .vocabulary .pass "your statements and definitions use only the item's vocabulary"]
  return fs

end Grade
