-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
/-!
# Common.Text
Line handling and a comment-and-string blanker for text-level rules (GAP regions, the overlay
rule, syntax lints). Everything works on `List Char` so it does not depend on the string API,
which changes between Lean releases. FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common.Text

def isWs (c : Char) : Bool := c == ' ' || c == '\t' || c == '\r' || c == '\n'

/-- Replace `\r\n` and lone `\r` by `\n`. The overlay rule compares files after this (§7.6). -/
def normalizeNewlines (s : String) : String :=
  let rec go : List Char → List Char → List Char
    | [], acc => acc.reverse
    | '\r' :: '\n' :: rest, acc => go rest ('\n' :: acc)
    | '\r' :: rest, acc => go rest ('\n' :: acc)
    | c :: rest, acc => go rest (c :: acc)
  String.ofList (go s.toList [])

#guard normalizeNewlines "a\r\nb\rc\n" == "a\nb\nc\n"

/-- Split into lines after normalizing line endings. `joinLines (splitLines s)` equals
`normalizeNewlines s`; a trailing newline gives a final empty line. -/
def splitLines (s : String) : Array String :=
  ((normalizeNewlines s).splitOn "\n").toArray

def joinLines (ls : Array String) : String :=
  "\n".intercalate ls.toList

#guard splitLines "a\nb\n" == #["a", "b", ""]
#guard joinLines (splitLines "x\r\ny\n") == "x\ny\n"

def trimLeft (s : String) : String := String.ofList (s.toList.dropWhile isWs)
def trimRight (s : String) : String := String.ofList (s.toList.reverse.dropWhile isWs).reverse
def trim (s : String) : String := trimLeft (trimRight s)

#guard trim "  a b \t" == "a b"

/-- Leading spaces and tabs of a line. -/
def indentOf (line : String) : String :=
  String.ofList (line.toList.takeWhile (fun c => c == ' ' || c == '\t'))

#guard indentOf "    sorry -- GAP" == "    "

def isBlank (line : String) : Bool := line.toList.all isWs

/-- `s` with prefix `p` removed, if it starts with `p`. -/
def dropPrefix? (s p : String) : Option String :=
  if s.startsWith p then some (String.ofList (s.toList.drop p.length)) else none

#guard dropPrefix? "-- >>> GAP" "--" == some " >>> GAP"

/-- Characters that may appear inside a Lean identifier (ASCII approximation plus any
non-ASCII letter, which covers Greek and subscripts). -/
def isIdentChar (c : Char) : Bool :=
  c.isAlphanum || c == '_' || c == '\'' || c == '!' || c == '?' || c.val > 127

/-- Lexer states of the blanker. `guill` is inside a `«…»` identifier (kept as code); `str true`
is an interpolated string (`s!"…{…}…"`), whose `{…}` parts are code. -/
private inductive LexState where
  | code | line | block (depth : Nat) | str (interp : Bool) | raw (hashes : Nat) | guill

/-- Does the code emitted last (reversed in `acc`) open an interpolated string with the next `"`?
True after `<ident>!` (`s!`, `m!`, `f!`) and after `dbg_trace` or `throwError`. -/
private def opensInterp (acc : List Char) : Bool :=
  match acc with
  | '!' :: c :: _ => isIdentChar c
  | _ =>
    let back := acc.dropWhile (· == ' ')
    acc.head? == some ' ' && (["dbg_trace", "throwError"].any fun w =>
      back.take w.length == w.toList.reverse &&
        !((back.drop w.length).head?.map isIdentChar |>.getD false))

/-- One step of the blanker. `prev` is the last code character emitted (for the char-literal
rule); `stk` holds, for each interpolated string we are inside of, the `{` depth of its code.
Each call consumes at least one character. -/
private partial def blankGo : List Char → LexState → Char → List Nat → List Char →
    List Char × LexState × List Nat
  | [], st, _, k, acc => (acc.reverse, st, k)
  -- code
  | '«' :: rest, .code, _, k, acc => blankGo rest .guill '«' k ('«' :: acc)
  | '-' :: '-' :: rest, .code, _, k, acc => blankGo rest .line ' ' k (' ' :: ' ' :: acc)
  | '/' :: '-' :: rest, .code, _, k, acc => blankGo rest (.block 1) ' ' k (' ' :: ' ' :: acc)
  | 'r' :: '"' :: rest, .code, prev, k, acc =>
    if isIdentChar prev then blankGo ('"' :: rest) .code 'r' k ('r' :: acc)
    else blankGo rest (.raw 0) ' ' k (' ' :: ' ' :: acc)
  | 'r' :: '#' :: rest, .code, prev, k, acc =>
    let hashes := 1 + (rest.takeWhile (· == '#')).length
    match isIdentChar prev, rest.dropWhile (· == '#') with
    | false, '"' :: body => blankGo body (.raw hashes) ' ' k ((List.replicate (hashes + 2) ' ') ++ acc)
    | _, _ => blankGo ('#' :: rest) .code 'r' k ('r' :: acc)
  | '"' :: rest, .code, _, k, acc => blankGo rest (.str (opensInterp acc)) ' ' k (' ' :: acc)
  | '{' :: rest, .code, _, d :: k, acc => blankGo rest .code '{' ((d + 1) :: k) ('{' :: acc)
  | '}' :: rest, .code, _, d :: k, acc =>
    if d == 0 then blankGo rest (.str true) ' ' k (' ' :: acc)
    else blankGo rest .code '}' ((d - 1) :: k) ('}' :: acc)
  | '\'' :: '\\' :: e :: '\'' :: rest, .code, prev, k, acc =>
    if isIdentChar prev then blankGo ('\\' :: e :: '\'' :: rest) .code '\'' k ('\'' :: acc)
    else blankGo rest .code ' ' k (' ' :: ' ' :: ' ' :: ' ' :: acc)
  | '\'' :: c :: '\'' :: rest, .code, prev, k, acc =>
    if isIdentChar prev || c == '\n' then blankGo (c :: '\'' :: rest) .code '\'' k ('\'' :: acc)
    else blankGo rest .code ' ' k (' ' :: ' ' :: ' ' :: acc)
  | c :: rest, .code, _, k, acc => blankGo rest .code c k (c :: acc)
  -- `«…»` identifier: its text is code, whatever it holds (a quote, `--`, a comment opener)
  | '»' :: rest, .guill, _, k, acc => blankGo rest .code '»' k ('»' :: acc)
  | c :: rest, .guill, _, k, acc => blankGo rest .guill c k (c :: acc)
  -- line comment
  | '\n' :: rest, .line, _, k, acc => blankGo rest .code '\n' k ('\n' :: acc)
  | _ :: rest, .line, _, k, acc => blankGo rest .line ' ' k (' ' :: acc)
  -- block comment (nested)
  | '-' :: '/' :: rest, .block d, _, k, acc =>
    if d ≤ 1 then blankGo rest .code ' ' k (' ' :: ' ' :: acc)
    else blankGo rest (.block (d - 1)) ' ' k (' ' :: ' ' :: acc)
  | '/' :: '-' :: rest, .block d, _, k, acc => blankGo rest (.block (d + 1)) ' ' k (' ' :: ' ' :: acc)
  | c :: rest, .block d, _, k, acc => blankGo rest (.block d) ' ' k ((if c == '\n' then '\n' else ' ') :: acc)
  -- string literal (an interpolated one switches to code at `{`)
  | '\\' :: c :: rest, .str i, _, k, acc =>
    blankGo rest (.str i) ' ' k ((if c == '\n' then '\n' else ' ') :: ' ' :: acc)
  | '"' :: rest, .str _, _, k, acc => blankGo rest .code '"' k (' ' :: acc)
  | '{' :: rest, .str true, _, k, acc => blankGo rest .code ' ' (0 :: k) (' ' :: acc)
  | c :: rest, .str i, _, k, acc => blankGo rest (.str i) ' ' k ((if c == '\n' then '\n' else ' ') :: acc)
  -- raw string with `hashes` closing hashes
  | '"' :: rest, .raw n, _, k, acc =>
    if rest.length ≥ n && (rest.take n).all (· == '#') then
      blankGo (rest.drop n) .code '"' k ((List.replicate (n + 1) ' ') ++ acc)
    else blankGo rest (.raw n) ' ' k (' ' :: acc)
  | c :: rest, .raw n, _, k, acc => blankGo rest (.raw n) ' ' k ((if c == '\n' then '\n' else ' ') :: acc)

/-- Replace the contents of comments, string literals and character literals with spaces,
keeping every newline, so line and column numbers stay valid. Handles nested `/- -/`,
`--` line comments, `"…"` with escapes, raw strings `r"…"` and `r#"…"#`, char literals
`'a'` / `'\n'` (a `'` right after an identifier character is part of the identifier, as in `h'`),
`«…»` identifiers (their text stays code, so a comment opener or a quote inside one opens nothing) and the `{…}` code
parts of interpolated strings (`s!"…"`, `m!"…"`, `f!"…"`, `dbg_trace "…"`). -/
def blankCommentsAndStrings (s : String) : String :=
  String.ofList (blankGo s.toList .code ' ' [] []).1

/-- Does `s` end outside every block comment, string, `«…»` identifier and interpolation (a
trailing `--` comment counts as closed)? False means Lean reads what follows `s` as part of
something `s` left open. -/
def closesEverything (s : String) : Bool :=
  match (blankGo s.toList .code ' ' [] []).2 with
  | (.code, []) | (.line, []) => true
  | _ => false

#guard blankCommentsAndStrings "private def x -- private\n" == "private def x           \n"
#guard blankCommentsAndStrings "a /- b /- c -/ d -/ e" == "a                   e"
#guard blankCommentsAndStrings "s := \"private\" ++ h'" == "s :=           ++ h'"
#guard blankCommentsAndStrings "c := 'x' -- \nd" == "c :=        \nd"
#guard (blankCommentsAndStrings "/-- doc\nline -/\ndef f").length == "/-- doc\nline -/\ndef f".length
#guard (splitLines (blankCommentsAndStrings "/-- doc\nline -/\ndef f")).size == 3
-- `«…»` identifiers are code: no comment or string opens inside them
#guard blankCommentsAndStrings "theorem «/-» : True\nset_option x 0\ntheorem «-/» : True" ==
  "theorem «/-» : True\nset_option x 0\ntheorem «-/» : True"
#guard blankCommentsAndStrings "def «\"» := 0\nset_option x 0 -- \"" == "def «\"» := 0\nset_option x 0     "
#guard blankCommentsAndStrings "def «a--b» := 0\nprivate" == "def «a--b» := 0\nprivate"
-- interpolated strings: the `{…}` parts are code, so a quote in a char literal there closes nothing
#guard blankCommentsAndStrings "def a := s!\"x{'\"'}y\"\nset_option x 0" == "def a := s!         \nset_option x 0"
#guard blankCommentsAndStrings "def b := s!\"{ \"}\" }\"\nprivate" == "def b := s!         \nprivate"
#guard blankCommentsAndStrings "def c := \"{\" -- x\nprivate" == "def c :=         \nprivate"
#guard blankCommentsAndStrings "def e := dbg_trace \"{'\"'}\"; 1\nprivate" == "def e := dbg_trace        ; 1\nprivate"
#guard closesEverything "def a := 1 -- x" && closesEverything "def «x» := s!\"{1}\""
#guard !closesEverything "def «x := 1" && !closesEverything "/- a" && !closesEverything "s!\"{"

end Common.Text
