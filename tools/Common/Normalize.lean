-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
import Common.Text
/-!
# Common.Normalize
The normaliser of AUTHORING §8.10, applied to every message and every output text before it is
compared or committed: absolute paths, toolchain and Mathlib package paths, `/tmp` paths,
metavariable numbers, heartbeat numbers in "maximum heartbeats" messages, PIDs, timings,
toolchain banner lines and native backtrace blocks. Pure, tested with `#guard`. FROZEN.

Hostnames are not rewritten: no engine output contains one (record a request if that changes).
-/

namespace Common.Normalize
open Common.Text

/-- Paths specific to this run, replaced by fixed words. -/
structure Context where
  /-- The course root, printed as `<root>`. -/
  root : Option String := none
  /-- The scratch workspace of this check, printed as `<ws>`. -/
  ws : Option String := none
  deriving Repr, Inhabited

private def isPathChar (c : Char) : Bool :=
  c.isAlphanum || c == '/' || c == '.' || c == '_' || c == '-' || c == '~' || c == '+' || c == '@'

private def afterSub? (tok sub : String) : Option String :=
  match tok.splitOn sub with
  | _ :: rest@(_ :: _) => some (sub.intercalate rest)
  | _ => none

/-- Rewrite one path-like token. -/
def rewriteToken (ctx : Context) (tok : String) : String := Id.run do
  if !tok.contains '/' then return tok
  if let some rest := afterSub? tok ".lake/packages/mathlib/" then return rest
  if let some rest := afterSub? tok "/.elan/toolchains/" then
    return "<toolchain>/" ++ String.ofList ((rest.toList.dropWhile (· != '/')).drop 1)
  if let some ws := ctx.ws then
    if let some rest := dropPrefix? tok ws then return "<ws>" ++ rest
  if let some root := ctx.root then
    if let some rest := dropPrefix? tok root then return "<root>" ++ rest
  if tok.startsWith "/tmp/" || tok == "/tmp" then return "<tmp>"
  for home in ["/home/", "/Users/"] do
    if let some rest := dropPrefix? tok home then
      return "~/" ++ String.ofList ((rest.toList.dropWhile (· != '/')).drop 1)
  return tok

/-- `?m.123` → `?m.1`, `?m.2`, … numbered by first appearance in the text, so two different holes
stay different (open-04-engine-messages §4; also `?u.`); `_uniq.123` → `_uniq`. -/
private partial def stripMVarGo (seen : Array (Char × String)) : List Char → List Char → List Char
  | [], acc => acc.reverse
  | '?' :: c :: '.' :: d :: rest, acc =>
    if (c == 'm' || c == 'u') && d.isDigit then
      let num := String.ofList (d :: rest.takeWhile Char.isDigit)
      let seen := if seen.contains (c, num) then seen else seen.push (c, num)
      let k := ((seen.filter (·.1 == c)).findIdx? (·.2 == num)).getD 0 + 1
      stripMVarGo seen (rest.dropWhile Char.isDigit) ((toString k).toList.reverse ++ '.' :: c :: '?' :: acc)
    else stripMVarGo seen (c :: '.' :: d :: rest) ('?' :: acc)
  | '_' :: 'u' :: 'n' :: 'i' :: 'q' :: '.' :: d :: rest, acc =>
    if d.isDigit then stripMVarGo seen (rest.dropWhile Char.isDigit) ("_uniq".toList.reverse ++ acc)
    else stripMVarGo seen ('.' :: d :: rest) ("_uniq".toList.reverse ++ acc)
  | c :: rest, acc => stripMVarGo seen rest (c :: acc)

private def stripMVarNumbers (cs : List Char) : List Char := stripMVarGo #[] cs []

/-- Replace the digits right after each occurrence of `marker` by `<n>`. -/
private def numberAfter (marker : String) (s : String) : String :=
  match s.splitOn marker with
  | [] => s
  | first :: rest =>
    first ++ String.join (rest.map fun part =>
      let digits := part.toList.takeWhile Char.isDigit
      if digits.isEmpty then marker ++ part
      else marker ++ "<n>" ++ String.ofList (part.toList.drop digits.length))

/-- A number with an `ms` or `s` unit right after `took ` → `took <t>`. -/
private def timingAfter (marker : String) (s : String) : String :=
  match s.splitOn marker with
  | [] => s
  | first :: rest =>
    first ++ String.join (rest.map fun part =>
      let cs := part.toList
      let num := cs.takeWhile (fun c => c.isDigit || c == '.')
      let afterNum := cs.drop num.length
      let unit := afterNum.takeWhile Char.isAlpha
      if !num.isEmpty && (unit == ['m', 's'] || unit == ['s']) then
        marker ++ "<t>" ++ String.ofList (afterNum.drop unit.length)
      else marker ++ part)

private def isFrameLine (l : String) : Bool :=
  let t := trimLeft l
  !t.isEmpty && (l.startsWith " " || l.startsWith "\t" || t.startsWith "0x" ||
    (t.toList.head?.map Char.isDigit).getD false || (t.splitOn "(+0x").length > 1)

/-- Drop each `backtrace:` line and the frame lines after it; drop toolchain banner lines. -/
private def dropBlocks (ls : Array String) : Array String := Id.run do
  let mut out := #[]
  let mut inTrace := false
  for l in ls do
    if inTrace && isFrameLine l then continue
    inTrace := false
    if (trimLeft l).startsWith "backtrace:" then inTrace := true; continue
    if l.startsWith "Lean (version " then continue
    out := out.push l
  return out

/-- Normalise one text. -/
def normalize (ctx : Context) (s : String) : String :=
  let ls := dropBlocks (splitLines s)
  let s := joinLines ls
  -- path tokens
  let rec tokens : List Char → List Char → List Char → List Char
    | [], tok, acc => (acc.reverse ++ (rewriteToken ctx (String.ofList tok.reverse)).toList)
    | c :: rest, tok, acc =>
      if isPathChar c then tokens rest (c :: tok) acc
      else
        let done := (rewriteToken ctx (String.ofList tok.reverse)).toList.reverse
        tokens rest [] (c :: (done ++ acc))
  let cs := stripMVarNumbers (tokens s.toList [] [])
  let s := String.ofList cs
  let s := numberAfter "heartbeats (" s
  let s := numberAfter "pid " s
  let s := numberAfter "PID " s
  let s := timingAfter "took " s
  let s := timingAfter "elapsed " s
  s

private def ctx : Context := { root := "/home/u/code/prove-it", ws := "/home/u/code/prove-it/.prove-out/ws/05-02-ex1-7-1-9" }

#guard normalize ctx "error at /home/u/code/prove-it/.prove-out/ws/05-02-ex1-7-1-9/Graded.lean:3:2" ==
  "error at <ws>/Graded.lean:3:2"
#guard normalize ctx "see /home/u/code/prove-it/chapters/05-c/A.lean" == "see <root>/chapters/05-c/A.lean"
#guard normalize ctx "/home/u/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Init/Prelude.lean" ==
  "<toolchain>/src/lean/Init/Prelude.lean"
#guard normalize ctx "/x/math/.lake/packages/mathlib/Mathlib/Order/Basic.lean:1:0" == "Mathlib/Order/Basic.lean:1:0"
#guard normalize ctx "wrote /tmp/abc123/x.json" == "wrote <tmp>"
#guard normalize ctx "in /home/other/file.txt" == "in ~/file.txt"
#guard normalize ctx "?m.42 = ?u.7 + _uniq.991" == "?m.1 = ?u.1 + _uniq"
#guard normalize ctx "?m.18 ∣ d in Nat.dvd_trans ?m.20 hab, ?m.18" == "?m.1 ∣ d in Nat.dvd_trans ?m.2 hab, ?m.1"
#guard normalize ctx "maximum number of heartbeats (200000) has been reached" ==
  "maximum number of heartbeats (<n>) has been reached"
#guard normalize ctx "PANIC at f\nbacktrace:\n  0x7f00 lean::foo\n  /usr/lib/x.so(+0x12)\nnext line" ==
  "PANIC at f\nnext line"
#guard normalize ctx "Lean (version 4.36.0, x86_64)\nok" == "ok"
#guard normalize ctx "build took 12.5ms; pid 4242" == "build took <t>; pid <n>"
#guard normalize ctx "a ∧ b → c" == "a ∧ b → c"

end Common.Normalize
