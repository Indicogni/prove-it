-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
import Common.Text
import Common.Regex
/-!
# Common.Gap
GAP regions and the overlay rule (AUTHORING §7.6), and the reconstruction of the challenge
from the protected solution (§8.3 step 2). Pure functions, tested with `#guard`.

Marker grammar (exactly the regexes of §7.6; the hand-written scanners below are checked
against them with the regex engine):

* open:        `^\s*--\s*>>>\s*GAP\s+([a-z]+\d*)\s*\(([a-z-]+)\):\s*(.+)$`
* close:       `^\s*--\s*<<<\s*GAP\s+([a-z]+\d*)\s*$`
* placeholder: `--\s*GAP\s*$`

Ids: `g1`, `g2`, … (proof gaps), `s1`, `s2`, … (statement or definition gaps), `helpers`.
Line numbers are 1-based everywhere. FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common.Gap
open Common.Text

def openRegex : String := "^\\s*--\\s*>>>\\s*GAP\\s+([a-z]+\\d*)\\s*\\(([a-z-]+)\\):\\s*(.+)$"
def closeRegex : String := "^\\s*--\\s*<<<\\s*GAP\\s+([a-z]+\\d*)\\s*$"
def placeholderRegex : String := "--\\s*GAP\\s*$"

/-- The placeholder text a starter carries in a gap (proof or definition). -/
def placeholderText : String := "sorry -- GAP"

inductive GapKind where
  | proof
  | statement
  | helpers
  deriving Repr, BEq, Inhabited

structure GapRegion where
  id : String
  /-- The word in parentheses: `warm-up`, `core`, `stretch`, `optional`, … -/
  tier : String
  /-- The task text after the colon. -/
  task : String
  /-- Line of the `>>>` marker. -/
  openLine : Nat
  /-- Line of the `<<<` marker. The body is the lines strictly between. -/
  closeLine : Nat
  /-- The open marker ends with `-- @shipped`: the starter ships content in this region (a
  review's flawed proof, an AI item's proof), so the authoring lint takes the region's body from
  the starter instead of `sorry -- GAP` (review and AI items only). -/
  shipped : Bool := false
  /-- The open marker ends with `-- @header-extras`: the doc comment and attribute lines before the
  region's declaration header are the learner's (a docstring, a `@[deprecated …]` alias), so the
  starter and the challenge leave them out (open-46-requests §1, open-42-engine-requests §9 (a)). -/
  headerExtras : Bool := false
  deriving Repr, BEq, Inhabited

def GapRegion.kind (r : GapRegion) : GapKind :=
  if r.id == "helpers" then .helpers else if r.id.startsWith "s" then .statement else .proof

/-- A scanned file: its lines (after normalizing line endings) and its regions in order. -/
structure GapScan where
  lines : Array String
  regions : Array GapRegion
  deriving Repr, Inhabited

/-- A malformed marker structure, with the line it was found on. -/
structure GapError where
  line : Nat
  msg : String
  deriving Repr, BEq, Inhabited

instance : ToString GapError := ⟨fun e => s!"line {e.line}: {e.msg}"⟩

/-! ## Marker scanners -/

private def skipWs (cs : List Char) : List Char := cs.dropWhile isWs

private def expectStr (cs : List Char) (p : String) : Option (List Char) :=
  if cs.take p.length == p.toList then some (cs.drop p.length) else none

/-- `[a-z]+\d*` -/
private def scanId (cs : List Char) : Option (String × List Char) :=
  let letters := cs.takeWhile (fun c => 'a' ≤ c && c ≤ 'z')
  if letters.isEmpty then none else
  let rest := cs.drop letters.length
  let digits := rest.takeWhile Char.isDigit
  some (String.ofList (letters ++ digits), rest.drop digits.length)

/-- Parse an open marker into `(id, tier, task)`. -/
def parseOpen? (line : String) : Option (String × String × String) := do
  let cs ← expectStr (skipWs line.toList) "--"
  let cs ← expectStr (skipWs cs) ">>>"
  let cs ← expectStr (skipWs cs) "GAP"
  guard (cs.head?.map isWs == some true)
  let (id, cs) ← scanId (skipWs cs)
  let cs ← expectStr (skipWs cs) "("
  let tier := cs.takeWhile (fun c => ('a' ≤ c && c ≤ 'z') || c == '-')
  guard !tier.isEmpty
  let cs ← expectStr (cs.drop tier.length) "):"
  guard !cs.isEmpty
  return (id, String.ofList tier, trim (String.ofList cs))

/-- Parse a close marker into its id. -/
def parseClose? (line : String) : Option String := do
  let cs ← expectStr (skipWs line.toList) "--"
  let cs ← expectStr (skipWs cs) "<<<"
  let cs ← expectStr (skipWs cs) "GAP"
  guard (cs.head?.map isWs == some true)
  let (id, cs) ← scanId (skipWs cs)
  guard (cs.all isWs)
  return id

/-- Does this line carry the `-- GAP` placeholder marker? -/
def isPlaceholder (line : String) : Bool :=
  let t := trimRight line
  t.endsWith "GAP" && (trimRight (String.ofList (t.toList.take (t.length - 3)))).endsWith "--"

def isValidId (id : String) : Bool :=
  id == "helpers" ||
  ((id.startsWith "g" || id.startsWith "s") && id.length ≥ 2 &&
    (id.toList.drop 1).all Char.isDigit)

-- The hand-written scanners agree with the spec's regexes on these lines.
private def sampleLines : List String := [
  "-- >>> GAP g1 (warm-up): split the conjunction, then use each hypothesis.",
  "  --   >>>GAP   s12(core):x",
  "-- >>> GAP helpers (optional): your own lemmas",
  "-- >>> GAP g1 (warm-up):",
  "-- >>> GAP g1 (Warm): no",
  "-- >>> GAPg1 (core): no space",
  "-- >>> GAP 1g (core): bad id",
  "-- <<< GAP g1",
  "   --<<< GAP   helpers   ",
  "-- <<< GAP g1 trailing",
  "  sorry -- GAP",
  "  sorry --GAP  ",
  "  exact h -- GAP done",
  "theorem x : True := trivial"]

#guard sampleLines.all fun l => (parseOpen? l).isSome == Regex.findStr openRegex l
#guard sampleLines.all fun l => (parseClose? l).isSome == Regex.findStr closeRegex l
#guard sampleLines.all fun l => isPlaceholder l == Regex.findStr placeholderRegex l
#guard parseOpen? "-- >>> GAP g1 (warm-up): split it." == some ("g1", "warm-up", "split it.")
#guard parseClose? "-- <<< GAP g1" == some "g1"
#guard isValidId "g1" && isValidId "s12" && isValidId "helpers" && !isValidId "g" && !isValidId "x1"

/-! ## Scanning a file -/

/-- The marker that ends a region's open line in a review or AI item whose starter ships content
in the region. -/
def shippedMarker : String := "-- @shipped"

/-- A task text without a trailing `-- @shipped`, and whether it had one. -/
def splitShipped (task : String) : String × Bool :=
  let t := trimRight task
  if t.endsWith shippedMarker then (trimRight (String.ofList (t.toList.take (t.length - shippedMarker.length))), true)
  else (task, false)

#guard splitShipped "fix the proof. -- @shipped" == ("fix the proof.", true)
#guard splitShipped "fix the proof." == ("fix the proof.", false)

/-- Find every region; reject unclosed, nested, mismatched, duplicate or invalid ids. -/
def scan (text : String) : Except GapError GapScan := do
  let lines := splitLines text
  let mut regions : Array GapRegion := #[]
  let mut cur : Option (String × String × String × Nat) := none
  for h : i in [0:lines.size] do
    let ln := i + 1
    let line := lines[i]
    if let some (id, tier, task) := parseOpen? line then
      if let some (outer, _, _, _) := cur then
        throw { line := ln, msg := s!"GAP {id} opens inside GAP {outer}; regions never nest" }
      unless isValidId id do
        throw { line := ln, msg := s!"`{id}` is not a GAP id (use g1, g2, … s1, s2, … or helpers)" }
      if regions.any (·.id == id) then
        throw { line := ln, msg := s!"GAP {id} appears twice in this file" }
      cur := some (id, tier, task, ln)
    else if let some id := parseClose? line then
      match cur with
      | none => throw { line := ln, msg := s!"GAP {id} closes but was never opened" }
      | some (oid, tier, task, oln) =>
        unless oid == id do
          throw { line := ln, msg := s!"GAP {id} closes, but the open region is GAP {oid}" }
        let (task, shipped) := splitShipped task
        let extras := trimRight task |>.endsWith "-- @header-extras"
        let task := if extras then trimRight ((trimRight task).dropEnd "-- @header-extras".length).toString else task
        regions := regions.push { id, tier, task, openLine := oln, closeLine := ln, shipped, headerExtras := extras }
        cur := none
  if let some (id, _, _, oln) := cur then
    throw { line := oln, msg := s!"GAP {id} is never closed (add `-- <<< GAP {id}`)" }
  return { lines, regions }

namespace GapScan

/-- The body lines of a region (strictly between its markers). -/
def body (f : GapScan) (r : GapRegion) : Array String :=
  f.lines.extract r.openLine (r.closeLine - 1)

/-- Is line `ln` (1-based) strictly inside some region? -/
def regionAt? (f : GapScan) (ln : Nat) : Option GapRegion :=
  f.regions.find? fun r => r.openLine < ln && ln < r.closeLine

/-- Does the region still carry a `-- GAP` placeholder? -/
def hasMarker (f : GapScan) (r : GapRegion) : Bool :=
  (f.body r).any isPlaceholder

/-- Ids of regions that still carry their placeholder marker. -/
def markersLeft (f : GapScan) : Array String :=
  (f.regions.filter f.hasMarker).map (·.id)

/-- Placeholder markers outside every region (a solution must have none, §7.6). -/
def placeholdersOutside (f : GapScan) : Array Nat := Id.run do
  let mut out := #[]
  for h : i in [0:f.lines.size] do
    if isPlaceholder f.lines[i] && (f.regionAt? (i + 1)).isNone then out := out.push (i + 1)
  return out

/-- The lines outside every region body, with their line numbers (marker lines included). -/
def skeleton (f : GapScan) : Array (Nat × String) := Id.run do
  let mut out := #[]
  for h : i in [0:f.lines.size] do
    if (f.regionAt? (i + 1)).isNone then out := out.push (i + 1, f.lines[i])
  return out

end GapScan

/-- The message of §7.6 for a gap answered but not unmarked. -/
def markerLeftMessage (id : String) : String :=
  s!"{id} still has its GAP marker; delete it when you have written your answer."

/-! ## The overlay rule -/

/-- `s` without the blank lines at its end (one final newline kept): editors add or drop a final
newline, which the overlay rule ignores like line endings (red-team round 1). -/
def trimEndLines (s : String) : String :=
  let ls := (splitLines s).toList.reverse.dropWhile isBlank |>.reverse
  joinLines ls.toArray ++ "\n"

#guard trimEndLines "a\nb" == "a\nb\n" && trimEndLines "a\nb\n\n \n" == "a\nb\n"

/-- The message for one edited line outside the gaps: what changed when it is only spaces. -/
def editedMessage (ln : Nat) (expected found : String) : String :=
  let base := s!"you edited line {ln}, outside the gaps; only GAP regions are yours."
  if trimRight expected == trimRight found then
    s!"{base} Only spaces at the end of the line differ; remove them (or turn on your editor's display of trailing spaces)."
  else if trim expected == trim found then
    s!"{base} Only its indentation differs; restore it as `{expected}`."
  else if isBlank expected then s!"{base} The original line is blank."
  -- a ` by` added to a statement's last line (open-03-engine-requests §4)
  else if trimRight found == trimRight expected ++ " by" then
    s!"{base} The original line is `{trim expected}`: leave it as it is, and to write a tactic proof put `by` at the start of the GAP region below it."
  else s!"{base} The original line is `{trim expected}`."

/-- Outside GAP regions the learner file equals the solution file byte for byte, after
normalizing line endings and the blank lines at the end of the file (§7.6). On failure: the
learner line and the message to print. -/
def overlay (solution learner : String) : Except GapError Unit := do
  let solution := trimEndLines solution
  let learner := trimEndLines learner
  let s ← match scan solution with
    | .ok s => pure s
    | .error e => throw { e with msg := s!"course problem in the solution file: {e.msg}" }
  let l ← match scan learner with
    | .ok l => pure l
    | .error e => throw { e with msg := s!"the GAP markers are damaged: {e.msg}; restore them from the original file" }
  let sIds := s.regions.map (·.id)
  let lIds := l.regions.map (·.id)
  unless sIds == lIds do
    let ln := (l.regions.zip s.regions).find? (fun (a, b) => a.id != b.id) |>.map (·.1.openLine)
      |>.getD (l.regions.back?.map (·.closeLine) |>.getD 1)
    throw { line := ln, msg := s!"the GAP markers changed (expected {sIds.toList}, found {lIds.toList}); restore them from the original file" }
  -- the final empty "line" after the last newline is not a line of the file
  let sk := s.skeleton.filter fun (n, _) => n < s.lines.size
  let lk := l.skeleton.filter fun (n, _) => n < l.lines.size
  -- do `lk` from `i` and `sk` from `j` agree for the next few lines (or to the end)?
  let agree := fun (i j : Nat) => (List.range 4).all fun d =>
    match lk[i + d]?, sk[j + d]? with
    | some (_, a), some (_, b) => a == b
    | none, none => true
    | _, _ => false
  for h : i in [0:lk.size] do
    let (ln, text) := lk[i]
    match sk[i]? with
    | some (_, t) =>
      unless t == text do
        -- a line added or removed outside the gaps shifts every later line: name it as such
        -- (red-team round 2: an added blank line was reported as an edit of the next marker)
        if (trim text).startsWith "import " && agree (i + 1) i then
          throw { line := ln, msg := s!"line {ln} adds `{trim text}`; the file's header is fixed, so no `import` can be added here; delete the line" }
        if agree (i + 1) i then
          throw { line := ln, msg := if isBlank text then s!"line {ln} is an extra blank line outside the gaps; delete it"
            else s!"line {ln} (`{trim text}`) was added outside the gaps; only GAP regions are yours, so delete it" }
        if agree i (i + 1) then
          let prev := if i == 0 then "at the start of the file" else s!"after line {(lk[i - 1]!).1}"
          throw { line := ln, msg := if isBlank t then s!"a blank line is missing {prev}, outside the gaps; add it back"
            else s!"a line is missing {prev}: the original has `{trim t}` there; add it back" }
        throw { line := ln, msg := editedMessage ln t text }
    | none =>
      throw { line := ln, msg := s!"you added line {ln} after the end of the original file; only GAP regions are yours, so remove it." }
  if h : lk.size < sk.size then
    let ln := (lk.back?.map (·.1)).getD 1
    let next := ((sk.extract lk.size sk.size).find? (!isBlank ·.2)).map (trim ·.2) |>.getD (trim sk[lk.size].2)
    throw { line := ln, msg := s!"your file ends at line {ln}, but the original continues with `{next}`; restore the missing lines." }

#guard (overlay "a\n-- >>> GAP g1 (core): x\nb\n-- <<< GAP g1\n\nc\nd\n" "a\n-- >>> GAP g1 (core): x\nb\n-- <<< GAP g1\n\n\nc\nd\n" |>.toOption) == none
#guard (match overlay "a\n\nc\nd\n" "a\n\n\nc\nd\n" with | .error e => e.msg.startsWith "line 3 is an extra blank line" | _ => false)
#guard (match overlay "a\n\nc\nd\n" "a\nc\nd\n" with | .error e => e.msg.startsWith "a blank line is missing after line 1" | _ => false)
#guard (match overlay "-- x\nb\nc\n" "import Lean\n-- x\nb\nc\n" with | .error e => e.msg.startsWith "line 1 adds `import Lean`" | _ => false)
#guard (match overlay "a\nb\n\nend A\n" "a\nb\n" with | .error e => (e.msg.splitOn "continues with `end A`").length > 1 | _ => false)

/-! ## Reconstructing the challenge from the solution (§8.3 step 2)

Each region body of the solution is replaced by the starter's placeholder:

* `helpers`: the body becomes empty.
* A body that already holds a placeholder (the false slot of an `either` pair) is kept.
* A body whose first non-blank line starts a declaration (`theorem`, `lemma`, `def`, `abbrev`,
  `instance`, `example`, an attribute, a doc comment, `noncomputable`, `protected`): the lines up to and
  including the first line whose code ends with `:=` or `:= by` are kept (the header), and the
  rest becomes one line `<indent>sorry -- GAP`, with the indentation of the first line after the
  header (or the header's indentation plus two spaces).
* A body whose first non-blank line is a metaprogramming command (`macro`, `syntax`, `notation`,
  `elab`, …; `meta` items): one comment line `<indent>-- GAP`, a marker that elaborates.
* Any other body (a gap around a proof body only): one line `<indent>sorry -- GAP`, with the
  indentation of the body's first non-blank line.

CI asserts that the result equals the starter as shipped (`./prove dev gen --check`), so a
starter that this rule cannot produce is caught when it is authored. -/

private def declStarts : List String :=
  ["theorem ", "lemma ", "def ", "abbrev ", "instance", "example", "@[", "/--",
   "noncomputable ", "protected "]

private def startsDecl (line : String) : Bool :=
  let t := trimLeft line
  declStarts.any (fun p => t.startsWith p)

/-- Commands of the metaprogramming items (`meta`, §7.8): a gap that starts with one is a list of
commands, so its starter placeholder is a comment line `-- GAP` (a marker that elaborates). -/
private def metaStarts : List String :=
  ["macro ", "macro_rules", "syntax ", "notation", "infix", "prefix ", "postfix ", "elab ", "elab_rules",
   "declare_syntax_cat", "initialize ",
   -- with a level or a name (`syntax:25 …`, `macro (name := n) …`; open-43-engine-requests §5),
   -- and the 44-05 commands (open-44-requests §2 (b))
   "syntax:", "syntax(", "macro:", "macro(", "elab:", "elab(", "simproc ", "dsimproc ", "grind_pattern "]

private def endsHeader (line : String) : Bool :=
  let t := trimRight (blankCommentsAndStrings line)
  t.endsWith ":=" || t.endsWith ":= by"

/-- `body` without the doc comment and attribute lines before its first declaration line. -/
def dropHeaderExtras (body : Array String) : Array String := Id.run do
  let mut out := #[]
  let mut lead := true
  let mut inDoc := false
  for l in body do
    let t := trimLeft l
    if lead then
      if inDoc then
        if (t.splitOn "-/").length > 1 then inDoc := false
        continue
      if t.startsWith "/--" then inDoc := (t.splitOn "-/").length == 1; continue
      if t.startsWith "@[" then continue
      if !isBlank l then lead := false
    out := out.push l
  return out

#guard dropHeaderExtras #["/-- The old name. -/", "@[deprecated t (since := \"x\")]", "theorem u : True :=", "  t"] ==
  #["theorem u : True :=", "  t"]

/-- The starter body for one solution region body. -/
def placeholderBody (r : GapRegion) (body : Array String) : Except GapError (Array String) := do
  if r.kind == .helpers then return #[]
  let body := if r.headerExtras then dropHeaderExtras body else body
  if body.any isPlaceholder then return body
  let some start := body.findIdx? (!isBlank ·) | return #["  " ++ placeholderText]
  -- a doc comment above a command (`/-- … -/` then `elab "taut" …`) is part of the command
  -- (reflect capstone §4)
  let cmd := if (trimLeft body[start]!).startsWith "/--" then
      ((body.extract start body.size).findIdx? (fun l => (l.splitOn "-/").length > 1)).bind fun e =>
        (body.extract (start + e + 1) body.size).findIdx? (!isBlank ·) |>.map (· + start + e + 1)
    else some start
  if (cmd.bind (body[·]?)).any fun l => metaStarts.any (fun (p : String) => (trimLeft l).startsWith p) then
    return #[indentOf body[start]! ++ "-- GAP"]
  if startsDecl body[start]! then
    -- a definition by equations (`def f : A → B` then `| … => …` lines, open-CP2-requests §4.1):
    -- its header is kept and the alternatives become `:= sorry`
    if let some eq := (body.extract start body.size).findIdx? (fun l => (trimLeft l).startsWith "| ") then
      if !((body.extract start (start + eq)).any endsHeader) && eq > 0 then
        return (body.extract 0 (start + eq)).push (indentOf body[start]! ++ "  := " ++ placeholderText)
    let some h := (body.extract start body.size).findIdx? endsHeader
      | throw { line := r.openLine + 1 + start,
                msg := s!"GAP {r.id}: no line of the declaration header ends with `:=` or `:= by`, so the starter cannot be reconstructed" }
    let h := start + h
    let indent := match body[h + 1]? with
      | some next => if isBlank next then indentOf body[start]! ++ "  " else indentOf next
      | none => indentOf body[start]! ++ "  "
    return (body.extract 0 (h + 1)).push (indent ++ placeholderText)
  else
    return #[indentOf body[start]! ++ placeholderText]

/-- Replace every region body of the solution by its placeholder body; with `shipped`, a region
marked `-- @shipped` takes the body `shipped` gives for its id instead. -/
def reconstructWith (solution : String) (shipped : String → Option (Array String)) :
    Except GapError String := do
  let f ← scan solution
  let mut out : Array String := #[]
  let mut next := 0   -- 0-based index of the next line to copy
  for r in f.regions do
    out := out ++ f.lines.extract next r.openLine         -- up to and including the open marker
    out := out ++ (← match (if r.shipped then shipped r.id else none) with
      | some body => pure body
      | none => placeholderBody r (f.body r))
    next := r.closeLine - 1                               -- the close marker line
  out := out ++ f.lines.extract next f.lines.size
  return joinLines out

/-- Replace every region body of the solution by its placeholder body (§8.3 step 2). A
`-- @shipped` region also becomes its placeholder here: the challenge needs only the statements. -/
def reconstructChallenge (solution : String) : Except GapError String :=
  reconstructWith solution fun _ => none

/-- The challenge of a file still in its starter state: `reconstructChallenge`, except that a
`-- @shipped` region holding a declaration header takes that header from `starter` (a review
whose flaw is the statement itself). The starter is then judged against the header it ships, and
the solution's statement becomes the lock once the region's marker is gone; the first run never
prints the fixed statement (open-20-review-statement-lock, open-32-integrator-requests §9). -/
def reconstructShippedHeaders (solution starter : String) : Except GapError String := do
  let st ← scan starter
  reconstructWith solution fun id => do
    let r ← st.regions.find? (·.id == id)
    let body := st.body r
    let i ← body.findIdx? (!isBlank ·)
    guard (startsDecl body[i]!)
    let h ← (body.extract i body.size).findIdx? endsHeader
    return (body.extract 0 (i + h + 1)).push (indentOf body[i]! ++ "  " ++ placeholderText)

#guard (reconstructShippedHeaders
    "-- >>> GAP g1 (review): fix it. -- @shipped\ntheorem t : 1 = 1 := by\n  rfl\n-- <<< GAP g1\n"
    "-- >>> GAP g1 (review): fix it. -- @shipped\ntheorem t : 2 = 2 := by\n  rfl -- GAP\n-- <<< GAP g1\n").toOption ==
  some "-- >>> GAP g1 (review): fix it. -- @shipped\ntheorem t : 2 = 2 := by\n  sorry -- GAP\n-- <<< GAP g1\n"

/-- The starter as shipped, rebuilt from the solution: `reconstructChallenge`, except that each
`-- @shipped` region keeps the starter's own body (the content a review or AI item ships). The
authoring lint compares the starter with this. -/
def expectedStarter (solution starter : String) : Except GapError String := do
  let st ← scan starter
  reconstructWith solution fun id => (st.regions.find? (·.id == id)).map st.body

/-! ## Tests -/

#guard (reconstructChallenge "-- >>> GAP s1 (core): x\ndef f : Nat → Nat\n  | 0 => 1\n  | n + 1 => n\n-- <<< GAP s1\n").toOption ==
  some "-- >>> GAP s1 (core): x\ndef f : Nat → Nat\n  := sorry -- GAP\n-- <<< GAP s1\n"

private def solA : String := "namespace AndSwap
-- >>> GAP g1 (warm-up): split the conjunction, then use each hypothesis.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩
-- <<< GAP g1
-- >>> GAP helpers (optional): your own lemmas go here.
theorem helper : True := trivial
-- <<< GAP helpers
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  -- >>> GAP g2 (core): case on the hypothesis.
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq
  -- <<< GAP g2
end AndSwap
"

private def starterA : String := "namespace AndSwap
-- >>> GAP g1 (warm-up): split the conjunction, then use each hypothesis.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  sorry -- GAP
-- <<< GAP g1
-- >>> GAP helpers (optional): your own lemmas go here.
-- <<< GAP helpers
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  -- >>> GAP g2 (core): case on the hypothesis.
  sorry -- GAP
  -- <<< GAP g2
end AndSwap
"

#guard reconstructChallenge solA == .ok starterA
#guard (scan starterA).toOption.map (·.markersLeft) == some #["g1", "g2"]
#guard (scan solA).toOption.map (·.markersLeft) == some #[]
#guard (scan solA).toOption.map (·.placeholdersOutside) == some #[]
#guard overlay solA starterA == .ok ()
#guard overlay solA solA == .ok ()
-- a learner answer of a different length inside g1 is fine
#guard overlay solA (starterA.replace "  sorry -- GAP\n-- <<< GAP g1" "  exact ⟨h.2, h.1⟩\n  -- done\n-- <<< GAP g1") == .ok ()
-- editing a line outside the gaps is refused with that line
#guard overlay solA (starterA.replace "theorem or_swap (p q : Prop)" "theorem or_swap (q p : Prop)") ==
  .error { line := 8, msg := "you edited line 8, outside the gaps; only GAP regions are yours. The original line is `theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by`." }
-- a missing or extra final newline is not an edit; trailing spaces are named as such
#guard overlay solA (String.ofList starterA.toList.dropLast) == .ok ()
#guard overlay solA (starterA ++ "\n\n") == .ok ()
#guard (overlay solA (starterA.replace "namespace AndSwap\n" "namespace AndSwap \n")).toOption.isNone
#guard match overlay solA (starterA.replace "namespace AndSwap\n" "namespace AndSwap \n") with
  | .error e => e.line == 1 && (e.msg.splitOn "Only spaces at the end").length == 2 | _ => false
#guard match overlay solA (starterA.replace "end AndSwap\n" "") with
  | .error e => e.line == 11 && (e.msg.splitOn "continues with `end AndSwap`").length == 2 | _ => false
-- removing a marker is refused
#guard (overlay solA (starterA.replace "-- <<< GAP g1\n" "")).toBool == false
-- CRLF line endings are normalized
#guard overlay solA (starterA.replace "\n" "\r\n") == .ok ()
-- structural errors
#guard (scan "-- >>> GAP g1 (core): a\n-- >>> GAP g2 (core): b\n").toBool == false
#guard (scan "-- <<< GAP g1\n").toBool == false
#guard (scan "-- >>> GAP g1 (core): a\n-- <<< GAP g2\n").toBool == false
#guard (scan "-- >>> GAP x1 (core): a\n-- <<< GAP x1\n").toBool == false
-- term-mode header and a definition gap
#guard reconstructChallenge "-- >>> GAP s1 (core): define it.\ndef twice (n : Nat) : Nat :=\n  2 * n\n-- <<< GAP s1\n" ==
  .ok "-- >>> GAP s1 (core): define it.\ndef twice (n : Nat) : Nat :=\n  sorry -- GAP\n-- <<< GAP s1\n"
-- a multi-line header
#guard reconstructChallenge "-- >>> GAP g1 (core): x\ntheorem t (xs : List Nat) :\n    xs ++ [] = xs := by\n  simp\n-- <<< GAP g1" ==
  .ok "-- >>> GAP g1 (core): x\ntheorem t (xs : List Nat) :\n    xs ++ [] = xs := by\n  sorry -- GAP\n-- <<< GAP g1"
-- an `either` false slot keeps its placeholder
#guard reconstructChallenge "-- >>> GAP s2 (core): x\ntheorem t : False := by\n  sorry -- GAP\n-- <<< GAP s2" ==
  .ok "-- >>> GAP s2 (core): x\ntheorem t : False := by\n  sorry -- GAP\n-- <<< GAP s2"
-- a declaration without a `:=` header and without equations is an authoring error
#guard (reconstructChallenge "-- >>> GAP s1 (core): x\ndef f : Nat → Nat\n-- <<< GAP s1").toBool == false
#guard (reconstructChallenge "-- >>> GAP s1 (core): x\nmacro \"t\" : tactic => `(tactic| rfl)\n-- <<< GAP s1").toOption ==
  some "-- >>> GAP s1 (core): x\n-- GAP\n-- <<< GAP s1"
-- a `-- @shipped` region: the challenge gets the placeholder, the expected starter keeps the
-- starter's body, and the marker is not part of the task
private def solR : String := "theorem t (p : Prop) (hp : p) : p ∧ p := by\n  -- >>> GAP g1 (review): fix it. -- @shipped\n  exact ⟨hp, hp⟩\n  -- <<< GAP g1\n"
private def startR : String := "theorem t (p : Prop) (hp : p) : p ∧ p := by\n  -- >>> GAP g1 (review): fix it. -- @shipped\n  constructor\n  exact hp -- GAP\n  -- <<< GAP g1\n"
#guard reconstructChallenge solR == .ok "theorem t (p : Prop) (hp : p) : p ∧ p := by\n  -- >>> GAP g1 (review): fix it. -- @shipped\n  sorry -- GAP\n  -- <<< GAP g1\n"
#guard expectedStarter solR startR == .ok startR
#guard (scan startR).toOption.map (·.regions.map fun r => (r.task, r.shipped)) == some #[("fix it.", true)]
#guard overlay solR startR == .ok ()

end Common.Gap
