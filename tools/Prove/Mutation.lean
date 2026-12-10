-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
/-!
# Prove.Mutation
Systematic mutants (AUTHORING §8.8) and the text of the mutation probes (§8.3 step 4, §8.5
check 17). Pure functions over course text; the CLI runs them (`Prove.Check`, `./prove mutate`,
`./prove dev labs` for the Mutation Arena).

* `implBlock?` finds an implementation's `def` in a file: the `def` line and every line after it
  that is indented or starts with `|` (blank lines inside kept, trailing ones dropped).
* `candidates` applies the operators of §8.8 to the block's body (after its first `:=`, or from
  its first `|` arm), in the fixed order: 1 `<`↔`≤`, `>`↔`≥`, `==`↔`!=`; 2 a numeric literal ±1;
  3 the `then` and `else` branches swapped; 4 one `match` arm's right-hand side replaced by
  another's; 5 one element of a list literal dropped, or the head of `a :: rest`; 6 the result
  replaced by a constant (`[]`, `0`, `none`, `false`, `#[]`); 7 `+ 1`↔`- 1`, a `reverse` removed,
  `max`↔`min`. Comments and strings are never mutated. Duplicates and the original are dropped.
  Which candidates elaborate is decided by Lean (the CLI's reference run); at most `max` of those
  are used, in this order.
* `fragment` writes the probes: each mutant as a definition under a fresh name in
  `<File>.Hidden.Mutation` (a namespace the learner cannot declare into, §7.10), and for each a
  theorem `kill_<m> : ¬ <spec> <m>` proved by `decide` over the hidden inputs. The kernel checks
  it, so a kill is a proof, not a test run.
Owner: engine owner.
-/

namespace Prove.Mutation
open Common

/-- Characters that are operators or punctuation, never part of an identifier. -/
def isSymChar (ch : Char) : Bool :=
  "!#$%&*+-/:;<=>?@\\^`|~".toList.contains ch || "≤≥≠→←↔∧∨¬∀∃⟨⟩×∈∉∣·∘▸⁻".toList.contains ch

def isBracket (ch : Char) : Bool := "()[]{},".toList.contains ch

def isIdChar (ch : Char) : Bool :=
  ch.isAlphanum || ch == '_' || ch == '\'' ||
  (ch.toNat > 127 && !isSymChar ch && ch != '«' && ch != '»' && !ch.isWhitespace)

inductive TokKind where
  | ident | num | sym | bracket
  deriving Repr, BEq, Inhabited

/-- A token of the block text: its codepoint offsets `[start, stop)` and text. -/
structure Tok where
  start : Nat
  stop : Nat
  text : String
  kind : TokKind
  deriving Repr, BEq, Inhabited

/-- Tokens of `s` (comments and strings blanked first, so they yield none). Multi-character ASCII
operators (`<=`, `::`, `=>`, `|>`) are one token; a Unicode operator is one token. -/
def tokens (s : String) : Array Tok := Id.run do
  let cs := (Text.blankCommentsAndStrings s).toList.toArray
  let mut out := #[]
  let mut i := 0
  while h : i < cs.size do
    let ch := cs[i]
    if ch.isWhitespace then i := i + 1; continue
    if ch.isDigit then
      let mut j := i
      while h' : j < cs.size do
        if cs[j].isDigit then j := j + 1 else break
      out := out.push { start := i, stop := j, text := String.ofList (cs.extract i j).toList, kind := .num }
      i := j; continue
    if isIdChar ch then
      -- an identifier, with dotted components (`List.length`, `xs.reverse`, `h.1`)
      let mut j := i
      while h' : j < cs.size do
        let c := cs[j]
        if isIdChar c then j := j + 1
        else if c == '.' && j + 1 < cs.size && (isIdChar cs[j + 1]! || cs[j + 1]!.isDigit) then j := j + 1
        else break
      out := out.push { start := i, stop := j, text := String.ofList (cs.extract i j).toList, kind := .ident }
      i := j; continue
    if isBracket ch then
      out := out.push { start := i, stop := i + 1, text := ch.toString, kind := .bracket }
      i := i + 1; continue
    if ch.toNat < 128 && isSymChar ch then
      let mut j := i
      while h' : j < cs.size do
        if cs[j].toNat < 128 && isSymChar cs[j] then j := j + 1 else break
      out := out.push { start := i, stop := j, text := String.ofList (cs.extract i j).toList, kind := .sym }
      i := j; continue
    out := out.push { start := i, stop := i + 1, text := ch.toString, kind := .sym }
    i := i + 1
  return out

#guard (tokens "if x ≤ y then x :: ys else [a, 2] -- c < d").map (·.text) ==
  #["if", "x", "≤", "y", "then", "x", "::", "ys", "else", "[", "a", ",", "2", "]"]
#guard (tokens "xs.reverse ++ h.1").map (·.text) == #["xs.reverse", "++", "h.1"]

/-- `s` with `[a, b)` (codepoints) replaced by `r`. -/
def splice (s : String) (a b : Nat) (r : String) : String :=
  String.ofList (s.toList.take a) ++ r ++ String.ofList (s.toList.drop b)

#guard splice "x < y" 2 3 "≤" == "x ≤ y"

/-- The `def` block of `impl` in a file's lines: `(first, last)` 0-based line indices. The block
runs to the last indented (or `|`) line after the `def`, and takes in a `termination_by` or
`decreasing_by` clause written at column 0 with its indented lines (lesson 09's style), so that
the copy keeps its termination proof. -/
def implBlock? (lines : Array String) (impl : String) : Option (Nat × Nat) := Id.run do
  let short := (impl.splitOn ".").getLastD impl
  let mut start : Option Nat := none
  for h : i in [0:lines.size] do
    let toks := (tokens lines[i]).map (·.text)
    let toks := toks.toList.dropWhile fun t => ["@[", "protected", "noncomputable", "partial", "nonrec", "unsafe"].contains t ||
      t.startsWith "@" || t == "[" || t == "]"
    match toks with
    | "def" :: n :: _ =>
      if n == impl || n == short || n.endsWith ("." ++ short) then start := some i; break
    | _ => pure ()
  let some s := start | return none
  let mut last := s
  let mut j := s + 1
  while j < lines.size do
    let l := lines[j]!
    if Text.isBlank l then j := j + 1; continue
    let t := Text.trim l
    if l.startsWith " " || l.startsWith "\t" || t.startsWith "|" ||
        t.startsWith "termination_by" || t.startsWith "decreasing_by" then last := j; j := j + 1
    else break
  return some (s, last)

/-- One systematic mutant candidate: the operator (its §8.8 number), the mutated block, and the
first changed line (0-based in the block) before and after. -/
structure Candidate where
  op : Nat
  text : String
  line : Nat
  before : String
  after : String
  deriving Repr, BEq, Inhabited

/-- The line (0-based) of codepoint offset `p` in `s`. -/
def lineOfOffset (s : String) (p : Nat) : Nat := (s.toList.take p).count '\n'

/-- The body's first offset: after the block's first `:=` token, else the start of its first `|`
arm. -/
def bodyStart (s : String) (ts : Array Tok) : Nat :=
  match ts.find? (·.text == ":=") with
  | some t => t.stop
  | none => match ts.find? (fun t => t.text == "|" || t.text.startsWith "|") with
    | some t => t.start
    | none => s.length

/-- `s` without trailing newlines. -/
def stripNl (s : String) : String := String.ofList (s.toList.reverse.dropWhile (· == '\n')).reverse

/-- Every candidate of §8.8 for a block, in the fixed order, without duplicates or the original. -/
def candidates (block : String) : Array Candidate := Id.run do
  let ts := tokens block
  let body := bodyStart block ts
  let bt := ts.filter (·.start ≥ body)
  let mut raw : Array (Nat × String) := #[]
  -- 1 relational flips
  for t in bt do
    let r? := match t.text with
      | "<" => some "≤" | "≤" => some "<" | ">" => some "≥" | "≥" => some ">"
      | "<=" => some "<" | ">=" => some ">" | "==" => some "!=" | "!=" => some "=="
      | _ => none
    if let some r := r? then raw := raw.push (1, splice block t.start t.stop r)
  -- 2 numeric literals ±1
  for t in bt do
    if t.kind == .num then
      let n := t.text.toNat!
      raw := raw.push (2, splice block t.start t.stop (toString (n + 1)))
      if n > 0 then raw := raw.push (2, splice block t.start t.stop (toString (n - 1)))
  -- 3 `then`/`else` swapped (the `else` branch runs to the end of its line)
  for h : i in [0:bt.size] do
    unless bt[i].text == "then" do continue
    let mut depth : Int := 0
    let mut nested := 0
    let mut els : Option Tok := none
    for t in bt.extract (i + 1) bt.size do
      if ["(", "[", "{"].contains t.text then depth := depth + 1
      else if [")", "]", "}"].contains t.text then depth := depth - 1
      if depth < 0 then break
      if depth == 0 && t.text == "then" then nested := nested + 1
      if depth == 0 && t.text == "else" then
        if nested == 0 then els := some t; break
        nested := nested - 1
    let some e := els | continue
    let thenTxt := Text.trim (String.ofList ((block.toList.drop bt[i].stop).take (e.start - bt[i].stop)))
    let eol := (block.toList.drop e.stop).takeWhile (· != '\n')
    let elseTxt := Text.trim (String.ofList eol)
    if thenTxt.isEmpty || elseTxt.isEmpty || (thenTxt.splitOn "\n").length > 1 then continue
    -- spans of the two branches, trimmed
    let lead := fun (from_ : Nat) => (block.toList.drop from_).takeWhile Char.isWhitespace |>.length
    let a1 := bt[i].stop + lead bt[i].stop
    let a2 := a1 + thenTxt.length
    let b1 := e.stop + lead e.stop
    let b2 := b1 + elseTxt.length
    raw := raw.push (3, splice (splice block b1 b2 thenTxt) a1 a2 elseTxt)
  -- 4 one match arm's right-hand side replaced by another's (arms of one indentation)
  let ls := Text.splitLines block
  let arms := (List.range ls.size).toArray.filterMap fun k =>
    let l := ls[k]!
    let t := Text.trim l
    if t.startsWith "|" && (t.splitOn "=>").length > 1 then
      let ind := l.length - (Text.trimLeft l).length
      let rhs := Text.trim ("=>".intercalate ((t.splitOn "=>").drop 1))
      -- an arm whose right side starts on the next line is left alone: swapping it in or out
      -- wrote a mutant that does not parse and failed every hidden check (open-drills-engine-requests §5)
      if rhs.isEmpty then none else some (k, ind, rhs)
    else none
  for (k, ind, _) in arms do
    for (k', ind', rhs') in arms do
      if k == k' || ind != ind' then continue
      let l := ls[k]!
      let lhs := ((l.splitOn "=>").headD l)
      raw := raw.push (4, stripNl (Text.joinLines (ls.set! k s!"{lhs}=> {rhs'}")))
  -- 5 one element of a list literal dropped; the head of `a :: rest` dropped (never in a pattern)
  let patterns := Id.run do
    let mut out : Array (Nat × Nat) := #[]
    let mut open_ : Option Nat := none
    for t in ts do
      if t.text == "|" then open_ := some t.start
      else if t.text == "=>" then
        if let some a := open_ then out := out.push (a, t.start)
        open_ := none
    return out
  let inPattern := fun (p : Nat) => patterns.any fun (a, b) => a ≤ p && p < b
  for h : i in [0:bt.size] do
    if bt[i].text == "[" then
      -- the elements at depth 0 up to the matching `]`
      let mut depth := 0
      let mut elems : Array (Nat × Nat) := #[]
      let mut cur := bt[i].stop
      let mut closed := false
      for t in bt.extract (i + 1) bt.size do
        if ["(", "[", "{"].contains t.text then depth := depth + 1
        else if [")", "}"].contains t.text then depth := depth - 1
        else if t.text == "]" then
          if depth == 0 then elems := elems.push (cur, t.start); closed := true; break
          depth := depth - 1
        else if t.text == "," && depth == 0 then elems := elems.push (cur, t.start); cur := t.stop
      if closed && elems.size ≥ 2 then
        for h' : k in [0:elems.size] do
          let (a, b) := elems[k]
          -- drop the element and one comma next to it
          let (a, b) := if k + 1 < elems.size then (a, (elems[k + 1]!).1) else ((elems[k - 1]!).2, b)
          raw := raw.push (5, splice block a b "")
    if bt[i].text == "::" && i > 0 && (bt[i - 1]!.kind == .ident || bt[i - 1]!.kind == .num) && bt[i - 1]!.start ≥ body &&
        !inPattern bt[i].start then
      let after := (block.toList.drop bt[i].stop).takeWhile Char.isWhitespace |>.length
      raw := raw.push (5, splice block bt[i - 1]!.start (bt[i].stop + after) "")
  -- 6 the result replaced by a constant
  for k in ["[]", "0", "none", "false", "#[]"] do
    if arms.isEmpty then
      if body < block.length then raw := raw.push (6, String.ofList (block.toList.take body) ++ " " ++ k)
    else
      let ls' := arms.foldl (fun (acc : Array String) (j, _, _) =>
        acc.set! j s!"{(acc[j]!.splitOn "=>").headD ""}=> {k}") ls
      raw := raw.push (6, stripNl (Text.joinLines ls'))
  -- 7 `+ 1` ↔ `- 1`, `reverse` removed, `max` ↔ `min`
  for h : i in [0:bt.size] do
    let t := bt[i]
    if (t.text == "+" || t.text == "-") && ((bt[i + 1]?).map (·.text)) == some "1" then
      raw := raw.push (7, splice block t.start t.stop (if t.text == "+" then "-" else "+"))
    if t.kind == .ident && t.text.endsWith ".reverse" && t.text != "List.reverse" then
      raw := raw.push (7, splice block t.start t.stop (t.text.dropSuffix ".reverse").toString)
    if t.text == "List.reverse" then
      let after := (block.toList.drop t.stop).takeWhile Char.isWhitespace |>.length
      raw := raw.push (7, splice block t.start (t.stop + after) "")
    let mm? := match t.text with
      | "max" => some "min" | "min" => some "max" | "Nat.max" => some "Nat.min" | "Nat.min" => some "Nat.max"
      | _ => none
    if let some r := mm? then raw := raw.push (7, splice block t.start t.stop r)
  -- describe each by its first changed line
  let orig := Text.splitLines block
  let mut seen : Array String := #[block]
  let mut out := #[]
  for (op, txt) in raw do
    if seen.contains txt then continue
    seen := seen.push txt
    let new := Text.splitLines txt
    let k := ((List.range (max orig.size new.size)).find? fun j => orig[j]? != new[j]?).getD 0
    out := out.push { op, text := txt, line := k, before := Text.trim (orig[k]?.getD ""), after := Text.trim (new[k]?.getD "") }
  return out

/-- `text` with every identifier token naming `old` (`old`, or qualified `X.old`) replaced by
`new`. -/
def rename (text old new : String) : String := Id.run do
  let short := (old.splitOn ".").getLastD old
  let ts := (tokens text).reverse   -- right to left, so offsets stay valid
  let mut s := text
  for t in ts do
    if t.kind == .ident && (t.text == old || t.text == short || t.text.endsWith ("." ++ short)) then
      s := splice s t.start t.stop new
  return s

#guard rename "def insertImpl (x : Nat) : List Nat → List Nat\n  | y :: ys => insertImpl x ys" "insertImpl" "sm1" ==
  "def sm1 (x : Nat) : List Nat → List Nat\n  | y :: ys => sm1 x ys"

/-- The namespace a course file opens first (its file namespace, §7.5), or `""`. Comments are
blanked first: a doc comment line that starts with the word "namespace" is not a command. -/
def fileNamespace (text : String) : String :=
  ((Text.splitLines (Text.blankCommentsAndStrings text)).findSome? fun l =>
    match (tokens l).map (·.text) |>.toList with
    | "namespace" :: n :: _ => some n
    | _ => none).getD ""

/-- The kill probe of mutant `m`: `¬ spec m`, decided over `inputs` (or over the whole domain
when `inputs` is empty: finite domains only). -/
def probe (specFull m inputs : String) : String :=
  if inputs.isEmpty then s!"theorem kill_{m} : ¬ {specFull} {m} := by decide"
  else s!"theorem kill_{m} : ¬ {specFull} {m} := fun h =>\n  absurd (fun x (_ : x ∈ {inputs}) => h x) (by decide)"

/-- The probe fragment: the mutants as definitions (each the implementation's block with its
name replaced) and, with `spec`, one kill probe each. -/
def fragment (ns impl : String) (muts : Array (String × String)) (spec : Option String) (inputs : String) : String :=
  let space := if ns.isEmpty then "Hidden.Mutation" else s!"{ns}.Hidden.Mutation"
  let specFull := spec.map fun s => if ns.isEmpty then s else s!"{ns}.{s}"
  let defs := muts.toList.map fun (m, block) => rename block impl m
  let probes := match specFull with
    | some sf => muts.toList.map fun (m, _) => probe sf m inputs
    | none => []
  s!"-- @fragment (mutation probes, written by ./prove)\nnamespace {space}\n\n" ++
    "\n\n".intercalate (defs ++ probes) ++ s!"\n\nend {space}\n"

private def blockI : String := "def insertImpl (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertImpl x ys"

#guard ((candidates blockI).map (fun c => (c.op, c.after))).toList ==
  [(1, "| y :: ys => if x < y then x :: y :: ys else y :: insertImpl x ys"),
   (3, "| y :: ys => if x ≤ y then y :: insertImpl x ys else x :: y :: ys"),
   (4, "| [] => if x ≤ y then x :: y :: ys else y :: insertImpl x ys"), (4, "| y :: ys => [x]"),
   (5, "| y :: ys => if x ≤ y then y :: ys else y :: insertImpl x ys"),
   (5, "| y :: ys => if x ≤ y then x :: ys else y :: insertImpl x ys"),
   (5, "| y :: ys => if x ≤ y then x :: y :: ys else insertImpl x ys"), (6, "| [] => []"), (6, "| [] => 0"),
   (6, "| [] => none"), (6, "| [] => false"), (6, "| [] => #[]")]
#guard implBlock? #["namespace A", "/-- doc -/", "def insertImpl (x : Nat) : List Nat → List Nat", "  | [] => [x]", "", "  | _ => []", "", "theorem t : True := trivial"] "insertImpl" == some (2, 5)
#guard implBlock? #["def pages (k : Nat) (xs : List Nat) : List (List Nat) :=", "  if h : 0 < k then xs :: pages k (xs.drop k) else []",
  "termination_by xs.length", "decreasing_by", "  omega", "", "def inputs := 1"] "pages" == some (0, 4)
#guard fileNamespace "-- x\nnamespace Sorting\ndef f := 1\n" == "Sorting"
#guard fileNamespace "/-! The\nnamespace is the file's own. -/\nnamespace Sorting\n" == "Sorting"

end Prove.Mutation
