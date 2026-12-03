-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
import Std.Data.HashSet
import Common
/-!
# Prove.LiveLink
live.lean-lang.org links (AUTHORING §10.6), built exactly as `site/lib/livelink.mjs` builds them,
so `./prove live` and the site agree: `#codez=` is lz-string's `compressToBase64` (a port of
lz-string 1.5.0 by pieroxy, MIT, the routine `site/lib/vendor/lz-string.mjs` vendors) with the
trailing `=` removed, and every value passes through `encodeURIComponent` with `(` and `)` escaped.
lz-string works on UTF-16 code units, so the source is converted to them first (a character
outside the Basic Multilingual Plane becomes a surrogate pair, as in JavaScript). `liveSource` is
the port of the site's `liveSource`: the whole file, or one declaration with the file's imports
and namespace. The `#guard`s pin the link the R5 prototype built with the npm package (the same
vector as `site/test/lib.test.mjs`). Owner: engine owner.
-/

namespace Prove.Live
open Common

def liveBase : String := "https://live.lean-lang.org/"
def project : String := "mathlib-stable"
/-- Above this many characters of source a link is too long to share (`MAX_CODE` in the site). -/
def maxCode : Nat := 6000
def caveat : String :=
  "Runs the playground’s current stable Lean; messages may differ from this page. Verdicts come from ./prove."

/-- A string as UTF-16 code units. -/
def utf16 (s : String) : Array Nat := s.toList.foldl (fun acc c =>
  let n := c.toNat
  if n < 0x10000 then acc.push n
  else let m := n - 0x10000; acc.push (0xD800 + m / 1024) |>.push (0xDC00 + m % 1024)) #[]

def base64Chars : Array Char := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=".toList.toArray

structure Bits where
  val : Nat := 0
  pos : Nat := 0
  out : Array Char := #[]

/-- Write `n` bits of `value`, lowest first (lz-string's inner loops), `bitsPerChar` = 6. -/
def Bits.write (b : Bits) (n value : Nat) : Bits := Id.run do
  let mut b := b
  let mut v := value
  for _ in [0:n] do
    b := { b with val := b.val * 2 + v % 2 }
    v := v / 2
    if b.pos == 5 then b := { val := 0, pos := 0, out := b.out.push base64Chars[b.val]! }
    else b := { b with pos := b.pos + 1 }
  return b

/-- lz-string's `_compress` with 6 bits per character and the Base64 alphabet. -/
def compress (input : Array Nat) : String := Id.run do
  let mut dict : Std.HashMap (Array Nat) Nat := {}
  let mut toCreate : Std.HashSet (Array Nat) := {}
  let mut w : Array Nat := #[]
  let mut enlargeIn := 2
  let mut dictSize := 3
  let mut numBits := 2
  let mut b : Bits := {}
  for c in input do
    let cs := #[c]
    if !dict.contains cs then
      dict := dict.insert cs dictSize
      dictSize := dictSize + 1
      toCreate := toCreate.insert cs
    let wc := w.push c
    if dict.contains wc then w := wc
    else
      if toCreate.contains w then
        if w[0]! < 256 then b := (b.write numBits 0).write 8 w[0]!
        else b := (b.write numBits 1).write 16 w[0]!
        enlargeIn := enlargeIn - 1
        if enlargeIn == 0 then enlargeIn := 2 ^ numBits; numBits := numBits + 1
        toCreate := toCreate.erase w
      else b := b.write numBits (dict.getD w 0)
      enlargeIn := enlargeIn - 1
      if enlargeIn == 0 then enlargeIn := 2 ^ numBits; numBits := numBits + 1
      dict := dict.insert wc dictSize
      dictSize := dictSize + 1
      w := cs
  if !w.isEmpty then
    if toCreate.contains w then
      if w[0]! < 256 then b := (b.write numBits 0).write 8 w[0]!
      else b := (b.write numBits 1).write 16 w[0]!
      enlargeIn := enlargeIn - 1
      if enlargeIn == 0 then enlargeIn := 2 ^ numBits; numBits := numBits + 1
      toCreate := toCreate.erase w
    else b := b.write numBits (dict.getD w 0)
    enlargeIn := enlargeIn - 1
    if enlargeIn == 0 then enlargeIn := 2 ^ numBits; numBits := numBits + 1
  -- mark the end of the stream, then flush the last character
  b := b.write numBits 2
  repeat
    b := { b with val := b.val * 2 }
    if b.pos == 5 then
      b := { b with out := b.out.push base64Chars[b.val]! }
      break
    else b := { b with pos := b.pos + 1 }
  return String.ofList b.out.toList

/-- `compressToBase64` without its `=` padding (the link drops it anyway). -/
def compressToBase64 (s : String) : String := compress (utf16 s)

/-- `encodeURIComponent`, with `(` and `)` escaped too. -/
def encodeComponent (s : String) : String :=
  let hex := "0123456789ABCDEF".toList.toArray
  s.toUTF8.foldl (fun acc (byte : UInt8) =>
    let c := Char.ofNat byte.toNat
    if byte < 128 && (c.isAlphanum || "-_.!~*'".toList.contains c) then acc.push c
    else acc ++ s!"%{hex[byte.toNat / 16]!}{hex[byte.toNat % 16]!}") ""

/-- The link for a piece of Lean source. -/
def link (code : String) (proj : String := project) : String :=
  let args := (if proj.isEmpty then [] else [("project", proj)]) ++ [("codez", compressToBase64 code)]
  liveBase ++ "#" ++ "&".intercalate (args.map fun (k, v) => s!"{k}={encodeComponent v}")

/-- The link that loads a raw file by its URL (`#url=`, §10.6), for a source too long to carry. -/
def urlLink (rawUrl : String) (proj : String := project) : String :=
  let args := (if proj.isEmpty then [] else [("project", proj)]) ++ [("url", rawUrl)]
  liveBase ++ "#" ++ "&".intercalate (args.map fun (k, v) => s!"{k}={encodeComponent v}")

#guard urlLink "https://r.example/a/B.lean" "" == "https://live.lean-lang.org/#url=https%3A%2F%2Fr.example%2Fa%2FB.lean"

#guard link "theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by\n  intro ⟨hp, hq⟩\n  exact ⟨hq, hp⟩\n\n#eval Lean.versionString\n" "Stable" ==
  "https://live.lean-lang.org/#project=Stable&codez=C4Cwpg9gTmC2AEBDAdgEwPoGcDuiAO8AFAQI7wBc8AClBHgJQXwGDkRPGYEmE78bB5AvPABGATwBQ8eAEtkwWvEAX5CDwAaeCBKBL8gnwwAD0QBjYIo1rl2sQGIwAN0QAbeABkwKAHS2wUTFIjIAZTkZAHMxIA"
#guard encodeComponent "a+b/(c) é" == "a%2Bb%2F%28c%29%20%C3%A9"

/-- Does a line start declaration `decl` (`theorem`, `def`, … with an optional attribute)? -/
def startsDecl (line decl : String) : Bool :=
  let t := (if line.startsWith "@[" then Text.trim ((line.splitOn "]").drop 1 |> "]".intercalate) else line)
  ["theorem", "lemma", "def", "abbrev", "example", "instance", "structure", "inductive"].any fun k =>
    match Text.dropPrefix? t (k ++ " ") with
    | some rest =>
      let r := Text.trimLeft rest
      r.startsWith decl && (r.drop decl.length |>.toString |>.toList.head?.all fun ch => !(ch.isAlphanum || ch == '_'))
    | none => false

/-- The source a link carries: the whole file, or one declaration (from its keyword line to the
next blank line followed by a top-level line), with the file's imports and namespace kept so the
snippet elaborates on its own (`liveSource` of `site/lib/livelink.mjs`). -/
def liveSource (text : String) (decl : Option String) : Option String := do
  let src := Text.trimRight (Text.normalizeNewlines text) ++ "\n"
  let some d := decl | return src
  let lines := Text.splitLines src
  let start ← lines.findIdx? (startsDecl · d)
  let mut stop := start + 1
  while stop < lines.size && !(Text.isBlank lines[stop]! &&
      ((lines[stop + 1]?.getD "").toList.head?.any (!·.isWhitespace))) do
    stop := stop + 1
  let head := lines.filter (·.startsWith "import ")
  let ns := (lines.find? (·.startsWith "namespace ")).map fun l => ((l.splitOn " ").getD 1 "")
  let body := lines.extract start stop
  let parts := head.toList ++ (if head.isEmpty then [] else [""]) ++
    (match ns with | some n => [s!"namespace {n}", ""] | none => []) ++ body.toList ++
    (match ns with | some n => ["", s!"end {n}"] | none => []) ++ [""]
  return "\n".intercalate parts

#guard liveSource "namespace A\n\ntheorem t : True := by\n  trivial\n\ntheorem u : True := trivial\n\nend A\n" (some "t") ==
  some "namespace A\n\ntheorem t : True := by\n  trivial\n\nend A\n"
#guard liveSource "theorem t : True := trivial\n" (some "nope") == none

end Prove.Live
