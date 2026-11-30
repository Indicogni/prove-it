-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
/-!
# Common.Regex
A small backtracking regular-expression engine, because Lean core has none. It serves the
outcome grammar (`error <kind> [<regex>]`, `parse-error [<regex>]`, `policy <regex>`, §7.8)
and lets the `#guard` tests check hand-written scanners against the regexes the spec states
(GAP markers, §7.6).

Supported: literals; `.`; classes `[a-z_]`, `[^…]`; escapes `\d \w \s \D \W \S \n \t` and
escaped metacharacters; anchors `^ $`; groups `( … )` and `(?: … )` (no captures);
alternation `|`; quantifiers `* + ? {m} {m,} {m,n}`, each optionally lazy with `?`.
Search semantics (`find`), like Java's `Matcher.find`. FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common.Regex

inductive ClassItem where
  | single (c : Char)
  | range (lo hi : Char)
  | digit (neg : Bool)
  | word (neg : Bool)
  | space (neg : Bool)
  deriving Repr, BEq, Inhabited

inductive Node where
  | char (c : Char)
  | any
  | cls (neg : Bool) (items : Array ClassItem)
  | bol
  | eol
  | alt (branches : Array (Array Node))
  | rep (n : Node) (min : Nat) (max : Option Nat) (greedy : Bool)
  deriving Repr, Inhabited

/-- A compiled regex: one alternation at the top. -/
structure Regex where
  source : String
  root : Node
  deriving Repr, Inhabited

private def isWordChar (c : Char) : Bool := c.isAlphanum || c == '_'
private def isSpaceChar (c : Char) : Bool :=
  c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\x0C' || c == '\x0B'

def ClassItem.matches (c : Char) : ClassItem → Bool
  | .single d => c == d
  | .range lo hi => lo ≤ c && c ≤ hi
  | .digit neg => c.isDigit != neg
  | .word neg => isWordChar c != neg
  | .space neg => isSpaceChar c != neg

/-! ## Parser (recursive descent over `List Char`) -/

private abbrev P := StateT (List Char) (Except String)

private def peek : P (Option Char) := do return (← get).head?
private def advance : P Unit := modify List.tail

private def escapeItem (c : Char) : ClassItem :=
  match c with
  | 'd' => .digit false | 'D' => .digit true
  | 'w' => .word false  | 'W' => .word true
  | 's' => .space false | 'S' => .space true
  | 'n' => .single '\n' | 't' => .single '\t' | 'r' => .single '\r'
  | c => .single c

private partial def parseClassItems (acc : Array ClassItem) : P (Array ClassItem) := do
  match (← get) with
  | [] => throw "unterminated character class"
  | ']' :: rest => set rest; return acc
  | '\\' :: e :: rest => set rest; parseClassItems (acc.push (escapeItem e))
  | lo :: '-' :: hi :: rest =>
    if hi == ']' then
      set (']' :: rest); parseClassItems ((acc.push (.single lo)).push (.single '-'))
    else
      set rest; parseClassItems (acc.push (.range lo hi))
  | c :: rest => set rest; parseClassItems (acc.push (.single c))

private def parseNat : P (Option Nat) := do
  let ds := (← get).takeWhile Char.isDigit
  if ds.isEmpty then return none
  modify (List.drop ds.length)
  return some (ds.foldl (fun n d => n * 10 + (d.toNat - '0'.toNat)) 0)

mutual
private partial def parseAlt : P (Array (Array Node)) := do
  let mut branches : Array (Array Node) := #[]
  let mut cur ← parseSeq #[]
  branches := branches.push cur
  while (← peek) == some '|' do
    advance
    cur ← parseSeq #[]
    branches := branches.push cur
  return branches

private partial def parseSeq (acc : Array Node) : P (Array Node) := do
  match (← peek) with
  | none | some '|' | some ')' => return acc
  | _ =>
    let atom ← parseAtom
    let node ← parseQuant atom
    parseSeq (acc.push node)

private partial def parseAtom : P Node := do
  match (← get) with
  | [] => throw "unexpected end of pattern"
  | '(' :: '?' :: ':' :: rest =>
    set rest
    let bs ← parseAlt
    unless (← peek) == some ')' do throw "missing ')'"
    advance; return .alt bs
  | '(' :: rest =>
    set rest
    let bs ← parseAlt
    unless (← peek) == some ')' do throw "missing ')'"
    advance; return .alt bs
  | '[' :: '^' :: rest => set rest; return .cls true (← parseClassItems #[])
  | '[' :: rest => set rest; return .cls false (← parseClassItems #[])
  | '.' :: rest => set rest; return .any
  | '^' :: rest => set rest; return .bol
  | '$' :: rest => set rest; return .eol
  | '\\' :: e :: rest =>
    set rest
    return match escapeItem e with
      | .single c => .char c
      | item => .cls false #[item]
  | '\\' :: [] => throw "trailing backslash"
  | c :: rest =>
    if c == '*' || c == '+' || c == '?' then throw s!"nothing to repeat before '{c}'"
    set rest; return .char c

private partial def parseQuant (atom : Node) : P Node := do
  let lazy? : P Bool := do
    if (← peek) == some '?' then advance; return false else return true
  match (← get) with
  | '*' :: rest => set rest; return .rep atom 0 none (← lazy?)
  | '+' :: rest => set rest; return .rep atom 1 none (← lazy?)
  | '?' :: rest => set rest; return .rep atom 0 (some 1) (← lazy?)
  | '{' :: rest =>
    let saved := (← get)
    set rest
    match (← parseNat) with
    | none => set saved.tail; return .char '{'  -- a literal `{`
    | some m =>
      match (← get) with
      | '}' :: r => set r; return .rep atom m (some m) (← lazy?)
      | ',' :: '}' :: r => set r; return .rep atom m none (← lazy?)
      | ',' :: r =>
        set r
        let some n ← parseNat | throw "bad {m,n} quantifier"
        unless (← peek) == some '}' do throw "missing '}'"
        advance
        if n < m then throw "bad {m,n} quantifier: n < m"
        return .rep atom m (some n) (← lazy?)
      | _ => throw "bad quantifier"
  | _ => return atom
end

/-- Compile a pattern. -/
def parse (pat : String) : Except String Regex := do
  let (bs, rest) ← parseAlt.run pat.toList
  unless rest.isEmpty do throw s!"unexpected '{rest.head!}' in pattern"
  return { source := pat, root := .alt bs }

/-! ## Matcher: continuation-passing backtracking over an `Array Char` -/

mutual
private partial def matchNode (s : Array Char) (n : Node) (i : Nat) (k : Nat → Bool) : Bool :=
  match n with
  | .char c => if h : i < s.size then s[i] == c && k (i + 1) else false
  | .any => if h : i < s.size then s[i] != '\n' && k (i + 1) else false
  | .cls neg items =>
    if h : i < s.size then (items.any (·.matches s[i]) != neg) && k (i + 1) else false
  | .bol => (i == 0 || s[i - 1]! == '\n') && k i
  | .eol => (i == s.size || s[i]! == '\n') && k i
  | .alt bs => bs.any fun seq => matchSeq s seq.toList i k
  | .rep m lo hi greedy => matchRep s m lo hi greedy i k

private partial def matchSeq (s : Array Char) (ns : List Node) (i : Nat) (k : Nat → Bool) : Bool :=
  match ns with
  | [] => k i
  | n :: rest => matchNode s n i fun j => matchSeq s rest j k

/-- Repetition; an iteration that consumes nothing stops the loop (no infinite recursion). -/
private partial def matchRep (s : Array Char) (m : Node) (lo : Nat) (hi : Option Nat)
    (greedy : Bool) (i : Nat) (k : Nat → Bool) : Bool :=
  let canStop := lo == 0
  let canMore := hi != some 0
  let more : Unit → Bool := fun _ =>
    canMore && matchNode s m i fun j =>
      (j != i || lo > 0) && matchRep s m (lo - 1) (hi.map (· - 1)) greedy j k
  if greedy then more () || (canStop && k i)
  else (canStop && k i) || more ()
end

/-- Does the regex match somewhere in `s`? -/
def find (r : Regex) (s : String) : Bool :=
  let cs := s.toList.toArray
  (List.range (cs.size + 1)).any fun start => matchNode cs r.root start fun _ => true

/-- Does the regex match the whole of `s`? -/
def matchesAll (r : Regex) (s : String) : Bool :=
  let cs := s.toList.toArray
  matchNode cs r.root 0 fun j => j == cs.size

/-- Compile and search; a malformed pattern never matches (callers validate patterns when
they parse a `check.toml`, so this case is an authoring bug caught earlier). -/
def findStr (pat s : String) : Bool :=
  match parse pat with
  | .ok r => find r s
  | .error _ => false

#guard findStr "unsolved goals" "error: unsolved goals\ncase h"
#guard findStr "^b" "a\nb"
#guard !findStr "^b$" "a\nbc"
#guard findStr "x{2,3}y" "axxy" && !findStr "^x{2,3}y" "xy"
#guard findStr "(ab|cd)+e" "zzcdabe"
#guard findStr "[A-Z][a-z_]*\\d?" "the Name1"
#guard !findStr "[^a-z]" "abc"
#guard findStr "a.c" "abc" && !findStr "a.c" "a\nc"
#guard findStr "(a*)*b" "aaab"
#guard !findStr "(a*)*b" "aaaa"
#guard findStr "\\(warm-up\\)" "(warm-up)"
#guard (parse "a(b").toBool == false
#guard (parse "*a").toBool == false
#guard matchesAll (parse "a+?b" |>.toOption.get!) "aaab"

end Common.Regex
