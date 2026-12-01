-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Grade.Lint
/-!
# Prove.Either
`either` slots (AUTHORING §7.8 "`either` slots", §8.5 check 18). A pair `[P, P_neg]` names two
locked theorems: a statement and its negation. Exactly one is true; the protected solution proves
it and keeps the other as `sorry -- GAP` (the listed exception to "no marker in a solution",
§7.6). Which one is true is read from the solution only, never inferred, and never from the order
of the pair (the learner can read `check.toml`).

* A slot's region is the GAP region that holds its theorem's proof (`slotRegion?`): the region
  that encloses the `theorem` line, or the first region after it with no other declaration in
  between.
* Per pair the learner is in one of four states (`Choice`): neither slot answered (both keep
  their markers: the starter state for that pair), one slot answered, or both.
* With one slot answered, the other is *exempt*: its marker, its `sorry` and its axioms are not
  findings (checks 2 and 9). It must keep its placeholder exactly as shipped.
* Check 18 (`findings`): the answered slot must be the one the solution proves and pass every
  check; a wrong choice is reported as "this statement is provable" or "refutable" by comparison
  with the solution; both answered fails naming the false one. Fail closed: a slot the solution
  leaves unproved never passes, whatever the other checks say.
Owner: engine owner.
-/

namespace Prove.Either
open Common

/-- One pair as the course file lays it out. -/
structure Pair where
  /-- The statement slot and the negation slot, as `check.toml` names them. -/
  first : String
  second : String
  /-- GAP region ids of the two slots. -/
  firstRegion : String
  secondRegion : String
  /-- The slot the protected solution proves (its region has no marker there). -/
  trueSlot : String
  deriving Repr, BEq, Inhabited

def Pair.falseSlot (p : Pair) : String := if p.trueSlot == p.first then p.second else p.first
def Pair.regionOf (p : Pair) (slot : String) : String :=
  if slot == p.first then p.firstRegion else p.secondRegion
def Pair.other (p : Pair) (slot : String) : String := if slot == p.first then p.second else p.first

/-- Does a code token name theorem `n` (header names match by suffix, `Common.nameMatches`)? -/
def tokNames (tok n : String) : Bool := tok == n || nameMatches n tok || nameMatches tok n

private def declHeads : List String :=
  ["theorem", "lemma", "def", "abbrev", "example", "instance", "structure", "inductive", "end",
   "namespace", "section", "opaque", "axiom"]

/-- The first code token of a line, after declaration modifiers. -/
private def headToken (line : String) : Option (String × Array String) := do
  let toks := Grade.codeTokens (Text.blankCommentsAndStrings line)
  let toks := toks.toList.dropWhile fun t =>
    ["protected", "noncomputable", "nonrec", "partial", "unsafe", "private", "@"].contains t
  let h ← toks.head?
  return (h, toks.toArray)

/-- The line (1-based) of the `theorem` that declares `n`, in a file's lines. -/
def declLine? (lines : Array String) (n : String) : Option Nat := Id.run do
  for h : i in [0:lines.size] do
    if let some (hd, toks) := headToken lines[i] then
      if (hd == "theorem" || hd == "lemma") && (toks[1]?.map (tokNames · n)).getD false then
        return some (i + 1)
  return none

/-- The GAP region that holds the proof of theorem `n` (see the module doc). -/
def slotRegion? (scan : Gap.GapScan) (n : String) : Option Gap.GapRegion := do
  let l ← declLine? scan.lines n
  if let some r := scan.regions.find? (fun r => r.openLine < l && l < r.closeLine) then return r
  let r ← scan.regions.find? (·.openLine > l)
  -- no other declaration between the theorem line and the region
  let between := (List.range (r.openLine - l - 1)).map (l + ·)   -- 0-based indices l .. open-2
  if between.any (fun i => ((headToken (scan.lines[i]?.getD "")).map (declHeads.contains ·.1)).getD false) then none
  else some r

/-- The pairs of an item, laid out from its protected solution. `.error` names an authoring
problem (a slot with no region, a pair whose solution proves both or neither). -/
def pairs (either : Array (String × String)) (solution : String) : Except String (Array Pair) := do
  if either.isEmpty then return #[]
  let scan ← match Gap.scan solution with
    | .ok s => pure s
    | .error e => throw s!"the solution's GAP markers do not scan ({e})"
  either.mapM fun (a, b) => do
    let some ra := slotRegion? scan a | throw s!"`either` slot `{a}`: no GAP region holds its proof in the solution"
    let some rb := slotRegion? scan b | throw s!"`either` slot `{b}`: no GAP region holds its proof in the solution"
    if ra.id == rb.id then throw s!"`either` slots `{a}` and `{b}` share GAP {ra.id}; each needs its own region"
    let (ma, mb) := (scan.hasMarker ra, scan.hasMarker rb)
    let t ← match ma, mb with
      | false, true => pure a
      | true, false => pure b
      | false, false => throw s!"`either` pair `{a}`/`{b}`: the solution proves both; it must keep the false one as `sorry -- GAP`"
      | true, true => throw s!"`either` pair `{a}`/`{b}`: the solution proves neither; it must prove the true one"
    return { first := a, second := b, firstRegion := ra.id, secondRegion := rb.id, trueSlot := t }

inductive Choice where
  | neither
  | one (slot : String)
  | both
  deriving Repr, BEq, Inhabited

/-- The learner's state of one pair, and whether the slot left alone still holds exactly the
starter's placeholder (`kept`). -/
structure State where
  pair : Pair
  choice : Choice
  kept : Bool := true
  deriving Repr, Inhabited

def State.exemptSlot? (s : State) : Option String :=
  match s.choice with
  | .one c => some (s.pair.other c)
  | _ => none

def State.exemptRegion? (s : State) : Option String := s.exemptSlot?.map s.pair.regionOf

/-- The learner's state of every pair. `challenge` is the starter rebuilt from the solution. -/
def states (ps : Array Pair) (learner challenge : Gap.GapScan) : Array State :=
  ps.map fun p =>
    let reg := fun (sc : Gap.GapScan) (id : String) => sc.regions.find? (·.id == id)
    let marked := fun id => ((reg learner id).map learner.hasMarker).getD true
    let choice := match marked p.firstRegion, marked p.secondRegion with
      | true, true => Choice.neither
      | false, true => .one p.first
      | true, false => .one p.second
      | false, false => .both
    let same := fun id => match reg learner id, reg challenge id with
      | some a, some b => (learner.body a).map Text.trimRight == (challenge.body b).map Text.trimRight
      | _, _ => false
    let kept := match choice with
      | .one c => same (p.regionOf (p.other c))
      | _ => true
    { pair := p, choice, kept }

/-- GAP region ids whose marker is exempt (the slot left alone in a pair with one answer). -/
def exemptRegions (ss : Array State) : Array String := ss.filterMap (·.exemptRegion?)

/-- Theorem names whose `sorry` and axioms are exempt. -/
def exemptSlots (ss : Array State) : Array String := ss.filterMap (·.exemptSlot?)

/-- Check 18 for each pair with an answer. `passes slot`: no failing finding, error or `sorry`
belongs to the slot's theorem. -/
def findings (ss : Array State) (passes : String → Bool) (line : String → Option Nat) : Array Finding :=
  ss.flatMap fun s =>
    let p := s.pair
    let t := p.trueSlot
    let f := p.falseSlot
    match s.choice with
    | .neither => #[]
    | .both =>
      #[Finding.mk' .eitherSlots .fail
        s!"both `{p.first}` and `{p.second}` are answered, but only one statement of each pair is true: `{f}` cannot be proved. Restore its GAP marker (its proof back to `sorry -- GAP`) and keep your proof of `{t}`"
        (decl := some f) (line := line f)]
    | .one c =>
      let keptFs := if s.kept then #[] else
        #[Finding.mk' .eitherSlots .fail
          s!"`{p.other c}` keeps its GAP marker but its text changed; leave it exactly as shipped (`sorry -- GAP`) while you answer `{c}`"
          (decl := some (p.other c)) (line := line (p.other c))]
      if c == t then
        keptFs ++ (if passes c then
          #[Finding.mk' .eitherSlots .pass s!"`{c}` is proved; `{p.other c}` stays as shipped (one statement of each pair is true)" (decl := some c)]
        else #[])
      else
        -- a wrong choice, said by comparison with the solution (§7.8), even if it seemed to pass
        let msg := if c == p.second then
            s!"`{c}` cannot be proved: the statement it negates, `{p.first}`, is provable. Restore the GAP marker in `{c}` (its proof back to `sorry -- GAP`) and prove `{p.first}`"
          else
            s!"`{c}` cannot be proved: it is refutable, and `{p.second}` (its negation) is the true statement of the pair. Restore the GAP marker in `{c}` (its proof back to `sorry -- GAP`) and prove `{p.second}`"
        keptFs.push (Finding.mk' .eitherSlots .fail msg (decl := some c) (line := line c))

/-- The negation slots answered and passing (`Observed.refutedSlots`; `refuted <Name>` accepts
either name of the pair). -/
def refuted (ss : Array State) (passes : String → Bool) : Array String :=
  ss.flatMap fun s => match s.choice with
    | .one c => if c == s.pair.second && c == s.pair.trueSlot && s.kept && passes c then #[s.pair.second, s.pair.first] else #[]
    | _ => #[]

private def solE : String := "namespace Q
theorem a1 : ∀ n : Nat, ∃ m, m > n := by
  -- >>> GAP g1 (gate): prove it, or refute it below.
  intro n
  exact ⟨n + 1, Nat.lt_succ_self n⟩
  -- <<< GAP g1
theorem a1_neg : ¬ (∀ n : Nat, ∃ m, m > n) := by
  -- >>> GAP g2 (gate): refute it, or prove it above.
  sorry -- GAP
  -- <<< GAP g2
-- >>> GAP g3 (gate): x
theorem b1 : ∃ m : Nat, ∀ n, m > n := by
  sorry -- GAP
-- <<< GAP g3
-- >>> GAP g4 (gate): y
theorem b1_neg : ¬ ∃ m : Nat, ∀ n, m > n := by
  intro ⟨m, h⟩
  exact Nat.lt_irrefl m (h m)
-- <<< GAP g4
end Q
"

#guard (pairs #[("a1", "a1_neg"), ("b1", "b1_neg")] solE).toOption.map (·.map fun p => (p.firstRegion, p.secondRegion, p.trueSlot)) ==
  some #[("g1", "g2", "a1"), ("g3", "g4", "b1_neg")]
#guard (pairs #[("b1", "a1_neg")] solE).toBool == false   -- the solution proves neither
#guard (pairs #[("a1", "zz")] solE).toBool == false

end Prove.Either
