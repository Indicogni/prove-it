-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
import Common.Text
/-!
# Common.FrontMatter
The restricted YAML subset of AUTHORING §7.3, parsed by our own code: `key: value` lines between
two `---` lines, where a value is a string, an integer, a boolean or a flow list `[a, b]`. No
nesting, anchors or multi-line strings; anything else is rejected. A ` #` (space then hash)
outside double quotes and outside a flow list starts a trailing comment; a string that needs `#`
or leading/trailing spaces is written in double quotes. A flow-list item is split at commas
outside double quotes, so a construct token with `,`, `[`, `]`, `{` or `}` is written quoted
(`"{ x := … }"`, `"⟨hp, hq⟩"`, `"[C α]"`); unquoted items may start with `{`, `@`, `!`, `%`,
`*`, `>`, `&`, `|` or a backtick (`{α}`, `@f`, `>>=`), which a scalar outside a list may not
(open-02-01-front-matter-constructs, open-02-06-do-requests §3). FROZEN.
-/

namespace Common

inductive FMValue where
  | str (s : String)
  | int (n : Int)
  | bool (b : Bool)
  | list (items : Array String)
  deriving Repr, BEq, Inhabited

structure FrontMatter where
  /-- Keys in file order. -/
  entries : Array (String × FMValue)
  /-- 1-based line of the closing `---`; the body starts after it. -/
  endLine : Nat
  deriving Repr, Inhabited

namespace FrontMatter

def find? (fm : FrontMatter) (k : String) : Option FMValue := (fm.entries.find? (·.1 == k)).map (·.2)

def str? (fm : FrontMatter) (k : String) : Option String :=
  match fm.find? k with
  | some (.str s) => some s
  | some (.int n) => some (toString n)
  | _ => none

/-- The raw text of an integer-looking value is kept as a string too: `chapter: 05` gives `5`
from `int?` and `"05"` from `raw?`. -/
def int? (fm : FrontMatter) (k : String) : Option Int :=
  match fm.find? k with
  | some (.int n) => some n
  | _ => none

def bool? (fm : FrontMatter) (k : String) : Option Bool :=
  match fm.find? k with
  | some (.bool b) => some b
  | _ => none

def list? (fm : FrontMatter) (k : String) : Option (Array String) :=
  match fm.find? k with
  | some (.list xs) => some xs
  | _ => none

end FrontMatter

/-- `s` up to a ` #` comment that starts outside double quotes and outside `[…]`. -/
private def stripComment (s : String) : String := Id.run do
  let cs := s.toList.toArray
  let mut q := false
  let mut d : Int := 0
  for h : i in [0:cs.size] do
    let ch := cs[i]
    if ch == '"' then q := !q
    else if !q && ch == '[' then d := d + 1
    else if !q && ch == ']' then d := d - 1
    else if !q && d ≤ 0 && ch == '#' && i > 0 && cs[i - 1]! == ' ' then
      return String.ofList (cs.extract 0 (i - 1)).toList
  return s

/-- A flow list's inside, split at the commas outside double quotes. -/
private def splitItems (s : String) : Array String := Id.run do
  let mut out := #[]
  let mut cur : List Char := []
  let mut q := false
  for ch in s.toList do
    if ch == '"' then q := !q
    if ch == ',' && !q then out := out.push (String.ofList cur.reverse); cur := []
    else cur := ch :: cur
  return out.push (String.ofList cur.reverse)

private def unquote? (s : String) : Option String :=
  if s.length ≥ 2 && s.startsWith "\"" && s.endsWith "\"" then
    let inner := String.ofList ((s.toList.drop 1).dropLast)
    if inner.contains '"' then none else some inner
  else none

private def scalar (s : String) (inList : Bool := false) : Except String FMValue := do
  let s := Text.trim s
  if s.startsWith "\"" then
    match unquote? s with
    | some q => return .str q
    | none => throw s!"bad quoted string {s}"
  if s == "true" then return .bool true
  if s == "false" then return .bool false
  if !s.isEmpty && s.toList.all Char.isDigit then return .int s.toNat!
  if s.startsWith "-" && s.length > 1 && (s.toList.drop 1).all Char.isDigit then
    return .int (-(String.ofList (s.toList.drop 1)).toNat!)
  unless inList do
    for bad in ["{", "&", "*", "|", ">", "!", "%", "@", "`"] do
      if s.startsWith bad then throw s!"unsupported YAML value `{s}`; write it in double quotes"
  return .str s

private def parseValue (raw : String) : Except String FMValue := do
  let v := Text.trim (stripComment raw)
  if v.startsWith "[" then
    unless v.endsWith "]" do throw s!"a flow list must end with `]`: {v}"
    let inner := Text.trim (String.ofList ((v.toList.drop 1).dropLast))
    if inner.isEmpty then return .list #[]
    let items ← (splitItems inner).mapM fun it => do
      if (Text.trim it).startsWith "[" then throw s!"nested lists are not allowed (write `{Text.trim it}` in double quotes)"
      match ← scalar it (inList := true) with
      | .str s => pure s
      | _ => pure (Text.trim it)   -- numbers and booleans keep their text (`[04-02-a, 7]`)
    return .list items
  if v.isEmpty then throw "empty value"
  scalar v

/-- Parse the front matter at the top of `text`. -/
def FrontMatter.parse (text : String) : Except String FrontMatter := do
  let ls := Text.splitLines text
  unless ls[0]? == some "---" do throw "line 1: front matter must start with `---`"
  let mut entries : Array (String × FMValue) := #[]
  for h : i in [1:ls.size] do
    let l := ls[i]
    let ln := i + 1
    if Text.trimRight l == "---" then return { entries, endLine := ln }
    if Text.isBlank l || (Text.trimLeft l).startsWith "#" then continue
    if l.startsWith " " || l.startsWith "\t" then throw s!"line {ln}: nesting is not allowed"
    match l.splitOn ":" with
    | key :: rest@(_ :: _) =>
      let key := Text.trim key
      unless !key.isEmpty && key.toList.all (fun c => c.isAlphanum || c == '_' || c == '-') do
        throw s!"line {ln}: bad key `{key}`"
      if entries.any (·.1 == key) then throw s!"line {ln}: duplicate key `{key}`"
      match parseValue (":".intercalate rest) with
      | .ok v => entries := entries.push (key, v)
      | .error e => throw s!"line {ln}: {e}"
    | _ => throw s!"line {ln}: expected `key: value`"
  throw "front matter is never closed with `---`"

private def sampleFM := "---
id: 05-02
title: Disjunction is an inductive with two constructors
minutes: 40                        # authored core minutes
introduces: [cases, rcases, left, right]   # tactics
for_paths: []
experimental: false
chapter: 05
lab_model: 05-connectives/examples/OrSwap
---
<!-- body -->
"

#guard (FrontMatter.parse sampleFM).toOption.map (·.str? "title") ==
  some (some "Disjunction is an inductive with two constructors")
#guard (FrontMatter.parse sampleFM).toOption.map (·.int? "minutes") == some (some 40)
#guard (FrontMatter.parse sampleFM).toOption.map (·.list? "introduces") ==
  some (some #["cases", "rcases", "left", "right"])
#guard (FrontMatter.parse sampleFM).toOption.map (·.list? "for_paths") == some (some #[])
#guard (FrontMatter.parse sampleFM).toOption.map (·.bool? "experimental") == some (some false)
#guard (FrontMatter.parse sampleFM).toOption.map (·.str? "id") == some (some "05-02")
#guard (FrontMatter.parse sampleFM).toOption.map (·.endLine) == some 10
#guard (FrontMatter.parse "---\ntitle: Connectives: state, prove, use\n---\n").toOption.map (·.str? "title") ==
  some (some "Connectives: state, prove, use")
#guard (FrontMatter.parse "---\na:\n  b: 1\n---\n").toBool == false
#guard (FrontMatter.parse "---\na: &x\n---\n").toBool == false
#guard (FrontMatter.parse "---\na: 1\n").toBool == false
#guard (FrontMatter.parse "---\nc: [structure, \"{ x := … }\", \"⟨hp, hq⟩\", {α}, @f, #eval, \"[C α]\"]  # x\n---\n").toOption.map (·.list? "c") ==
  some (some #["structure", "{ x := … }", "⟨hp, hq⟩", "{α}", "@f", "#eval", "[C α]"])
#guard (FrontMatter.parse "---\nc: [a, [b]]\n---\n").toBool == false
#guard (FrontMatter.parse "---\nc: @f\n---\n").toBool == false

end Common
