-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
/-!
# Worker.Anchors
End-of-line tags in course files (AUTHORING §7.5): an anchor `-- @at s1` and a SAFE/CHOICE label
`-- @safe` / `-- @choice` after it. Both `x -- @at s1 -- @safe` and `x -- @at s1 @safe` are read.
Pure, tested with `#guard`. Owner: WORKER builder.
-/

namespace Worker
open Common

structure LineTags where
  anchor : Option String := none
  label : Option String := none
  deriving Repr, BEq, Inhabited

/-- Index of the `--` that starts the line comment, skipping strings and `/- -/` blocks. -/
private partial def commentStart : List Char → Nat → Bool → Nat → Option Nat
  | [], _, _, _ => none
  | '\\' :: _ :: rest, i, true, d => commentStart rest (i + 2) true d
  | '"' :: rest, i, inStr, 0 => commentStart rest (i + 1) (!inStr) 0
  | c :: rest, i, true, d => let _ := c; commentStart rest (i + 1) true d
  | '/' :: '-' :: rest, i, false, d => commentStart rest (i + 2) false (d + 1)
  | '-' :: '/' :: rest, i, false, d + 1 => commentStart rest (i + 2) false d
  | '-' :: '-' :: _, i, false, 0 => some i
  | _ :: rest, i, false, d => commentStart rest (i + 1) false d

/-- The text of the line comment on `line`, if any (a `--` outside strings). -/
def commentOf? (line : String) : Option String :=
  (commentStart line.toList 0 false 0).map fun i => String.ofList (line.toList.drop i)

/-- A line without its line comment and the spaces before it. -/
def stripComment (line : String) : String :=
  match commentStart line.toList 0 false 0 with
  | some i => (String.ofList (line.toList.take i)).trimAsciiEnd.toString
  | none => line

def tagsOf (line : String) : LineTags := Id.run do
  let some c := commentOf? line | return default
  let words := (c.replace "--" " ").splitOn " " |>.filter (· != "")
  let mut t : LineTags := default
  let mut prev := ""
  for w in words do
    if prev == "@at" then t := { t with anchor := some w }
    if w == "@safe" then t := { t with label := some "safe" }
    if w == "@choice" then t := { t with label := some "choice" }
    prev := w
  return t

/-- Tags for every line of a file, indexed by 1-based line number (index 0 unused). -/
def tagsByLine (input : String) : Array LineTags :=
  #[default] ++ (Text.splitLines input).map tagsOf

#guard tagsOf "  intro h -- @at s1 -- @safe" == { anchor := some "s1", label := some "safe" }
#guard tagsOf "  left -- @choice" == { label := some "choice" }
#guard tagsOf "  exact h -- @at s2 @choice" == { anchor := some "s2", label := some "choice" }
#guard tagsOf "  exact \"-- @at s9\"" == default
#guard tagsOf "  rfl" == default
#guard stripComment "  intro h -- @at s1" == "  intro h"
#guard stripComment "  exact \"--\"" == "  exact \"--\""

end Worker
