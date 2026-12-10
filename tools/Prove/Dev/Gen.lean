-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.Dev.Registry
import Prove.Cmd.Live
/-!
# Prove.Dev.Gen
Generated course files (AUTHORING §3.2, §7.7, §10.1) and the authoring lints that compare files
with rules. From each chapter's `lessons/*.md`: `PREDICT.md` (every `commit` block without answers),
`solutions/…/PREDICT-ANSWERS.md`, and `drills/CARDS.md` (every `card` block); from `chapter.json`
and the item folders: `generated/short-urls.json`. Lints: lesson front matter parses and agrees
with `chapter.json` (id, `introduces`, `constructs`); every starter equals
`Gap.reconstructChallenge` of its solution; no solution has a placeholder outside an `either` slot;
every `check.toml` passes `CheckConfig.authoringProblems`; every ```` ```text ```` fence of
`CONCEPTS.md` and `HINTS.md` that quotes Lean output is a substring of a file under
`generated/out/` (`lintOutputFences`); `generated/live.json` holds the browser versions of the
Warm-up and Core items of the core package (`Prove.browserVersions`). `--check` writes nothing and fails when a
file is stale or a lint fails. NOTES.md templates are written by `./prove notes NN`;
`chapter.json` keeps being the source until the lessons exist (integrator's split).
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- The ```` ```<kind> ```` blocks of a markdown text, as `key: value` lists. -/
def fencedBlocks (text kind : String) : Array (Array (String × String)) := Id.run do
  let mut out := #[]
  let mut cur : Option (Array (String × String)) := none
  for l in Text.splitLines text do
    let t := Text.trim l
    match cur with
    | none => if t == "```" ++ kind then cur := some #[]
    | some b =>
      if t == "```" then out := out.push b; cur := none
      else match t.splitOn ": " with
        | k :: rest@(_ :: _) => cur := some (b.push (k, ": ".intercalate rest))
        | _ => pure ()
  return out

#guard fencedBlocks "x\n```commit\nid: a\nprompt: P: q\n```\n" "commit" == #[#[("id", "a"), ("prompt", "P: q")]]

def field (b : Array (String × String)) (k : String) : String := ((b.find? (·.1 == k)).map (·.2)).getD ""
def fields (b : Array (String × String)) (k : String) : Array String := (b.filter (·.1 == k)).map (·.2)
def cells (s : String) : Array String := ((s.splitOn " | ").map Text.trim).toArray

/-- A `key | text` line split on its first ` | ` only, so the text may hold a bar
(open-32-integrator-requests §13). -/
def firstCell (s : String) : String × String :=
  match s.splitOn " | " with
  | k :: rest@(_ :: _) => (Text.trim k, Text.trim (" | ".intercalate rest))
  | _ => (Text.trim s, "")

/-- A `key | text | tag` choice split on its first and last ` | `. -/
def choiceCells (s : String) : Array String :=
  match s.splitOn " | " with
  | k :: rest@(_ :: _ :: _) => #[Text.trim k, Text.trim (" | ".intercalate rest.dropLast), Text.trim (rest.getLastD "")]
  | xs => (xs.map Text.trim).toArray

#guard firstCell "a | `p ∨ q` | as text" == ("a", "`p ∨ q` | as text")
#guard choiceCells "a | `x | y` text | correct" == #["a", "`x | y` text", "correct"]

/-- `{{name X}}` and `{{tactic X}}` as the code `X`, and `{{fact <key> <field>}}` as the value the
site shows, for the terminal files (open-21-predict-answers-directives). An unknown fact stays as
it is, and `dev gen --check` reports the `{{` left. -/
def resolveDirectives (factOf : String → String → Option String) (t : String) : String := Id.run do
  let parts := t.splitOn "{{"
  let mut out := parts.headD ""
  for part in parts.drop 1 do
    match part.splitOn "}}" with
    | inner :: rest@(_ :: _) =>
      let ws := ((Text.trim inner).splitOn " ").filter (· != "")
      let repl := match ws with
        | ["name", x] | ["tactic", x] => some s!"`{x}`"
        | ["fact", key, fld] => factOf key fld
        | ["fact", key] => factOf key "verdict"
        | _ => none
      match repl with
      | some r => out := out ++ r ++ "}}".intercalate rest
      | none => out := out ++ "{{" ++ part
    | _ => out := out ++ "{{" ++ part
  return out

#guard resolveDirectives (fun _ _ => some "3") "use {{name Fin.ext}} and {{fact k#a goals_after}} goals" == "use `Fin.ext` and 3 goals"
#guard resolveDirectives (fun _ _ => none) "x {{fact k f}} y" == "x {{fact k f}} y"

structure GenOut where
  files : Array (FilePath × String) := #[]
  problems : Array String := #[]

/-- PREDICT, PREDICT-ANSWERS and cards of one chapter's lessons, and its front-matter lints. -/
def genChapter (c : Ctx) (k : Course) (dir : FilePath) (pkg : Package) (g : GenOut) : IO (GenOut × Array String) := do
  let mut g := g
  -- the facts the lessons quote, read once per chapter
  let factsJ ← do
    let f := c.layout.factsFile ((dir.fileName.getD "").take 2).toString
    if ← f.pathExists then pure ((← readJson f).getObjValD "facts") else pure Json.null
  let factOf := fun (key fld : String) => do
    let v ← (factsJ.getObjVal? key).toOption >>= fun o => (o.getObjVal? fld).toOption
    match v with
    | .str s => some s
    | .arr xs => some (if xs.isEmpty then "none" else ", ".intercalate (xs.toList.map fun x => (x.getStr?.toOption.getD x.compress)))
    | .null => none
    | x => some x.compress
  let mut cards := #[]
  let mut predict := #[]
  let mut answers := #[]
  for n in (← listDir (dir / "lessons")).filter (·.endsWith ".md") do
    let text ← IO.FS.readFile (dir / "lessons" / n)
    let rel := relOf c (dir / "lessons" / n)
    let .ok fm := FrontMatter.parse text | g := { g with problems := g.problems.push s!"{rel}: front matter does not parse" }; continue
    let id := (fm.str? "id").getD ""
    let title := (fm.str? "title").getD ""
    match k.lesson? id with
    | none => g := { g with problems := g.problems.push s!"{rel}: lesson {id} is not in chapter.json" }
    | some l =>
      for (key, want) in [("introduces", l.introduces), ("constructs", l.constructs)] do
        if (fm.list? key).getD #[] != want then
          g := { g with problems := g.problems.push s!"{rel}: `{key}` differs from chapter.json ({want.toList})" }
    let commits := fencedBlocks text "commit"
    unless commits.isEmpty do
      predict := predict.push s!"## {id} · {title}\n"
      answers := answers.push s!"## {id} · {title}\n"
    -- `{{lesson NN-LL}}` is a site link; the terminal files read "NN-LL Title" (open-08-predict-lesson-macro)
    let lessonRefs := fun (t : String) => (t.splitOn "{{lesson ").foldl (fun (acc : Option String) part =>
      match acc with
      | none => some part
      | some a => match part.splitOn "}}" with
        | ref :: rest@(_ :: _) =>
          let r := Text.trim ref
          some (a ++ r ++ ((k.lesson? r).map (" " ++ ·.title)).getD "" ++ "}}".intercalate rest)
        | _ => some (a ++ "{{lesson " ++ part)) none |>.getD t
    for b in commits do
      let b := b.map fun (k, v) => (k, resolveDirectives factOf (lessonRefs v))
      let q := s!"**{id}-{field b "id"}.** {field b "prompt"}"
      let choices := (fields b "choice").map choiceCells
      predict := predict.push (q ++ "\n" ++ (if choices.isEmpty then "(a number)" else
        "\n".intercalate (choices.toList.map fun cs => s!"- {cs.getD 0 ""}) {cs.getD 1 ""}")) ++ "\n")
      let right := (choices.find? (·.contains "correct")).map (fun cs => s!"{cs.getD 0 ""}) {cs.getD 1 ""}") |>.getD (field b "answer")
      answers := answers.push (q ++ s!"\nanswer: {right}\n" ++ "\n".intercalate
        ((fields b "feedback").toList.map fun f => let (k, v) := firstCell f; s!"- {k}: {v}") ++ "\n")
    for b in fencedBlocks text "card" do
      -- a card's `id` already names its lesson (`00-01-a`; open-site-mastery-preflight §4.3)
      let cid := field b "id"
      cards := cards.push s!"### {if cid.startsWith (id ++ "-") then cid else s!"{id}-{cid}"}\n**Q:** {field b "q"}\n**A:** {field b "a"}\n"
  -- a directive the terminal files cannot resolve would print raw (open-21-predict-answers-directives)
  for (what, xs) in [("PREDICT.md", predict), ("PREDICT-ANSWERS.md", answers)] do
    for x in xs do
      if (x.splitOn "{{").length > 1 then
        let at_ := ((x.splitOn "{{").getD 1 "").takeWhile (· != '}')
        g := { g with problems := g.problems.push s!"{relOf c dir}: {what} would print `\{\{{at_}}}` raw; quote a registered name or a generated fact" }
  unless predict.isEmpty do
    let head := "<!-- Generated by ./prove dev gen from the COMMIT blocks; do not edit. -->\n"
    let ch := dir.fileName.getD ""
    g := { g with files := g.files.push (dir / "PREDICT.md", head ++ s!"# Predictions, chapter {ch.take 2}\n\nWrite your answer and how sure you are before you open the lesson.\n\n" ++ "\n".intercalate predict.toList) }
    let solDir := c.layout.solutionsDir pkg / "chapters" / ch
    g := { g with files := g.files.push (solDir / "PREDICT-ANSWERS.md", head ++ s!"# Prediction answers, chapter {ch.take 2}\n\n" ++ "\n".intercalate answers.toList) }
  return (g, cards)

/-- The bodies of the ```` ```<kind> ```` fences of a markdown text, with the line each starts on. -/
def fenceBodies (text kind : String) : Array (Nat × String) := Id.run do
  let mut out := #[]
  let mut cur : Option (Nat × Array String) := none
  let ls := Text.splitLines text
  for h : i in [0:ls.size] do
    let t := Text.trim ls[i]
    match cur with
    | none => if t == "```" ++ kind then cur := some (i + 1, #[])
    | some (start, b) =>
      if t == "```" then out := out.push (start, "\n".intercalate b.toList); cur := none
      else cur := some (start, b.push ls[i])
  return out

#guard fenceBodies "a\n```text\nerror: x\n  y\n```\n" "text" == #[(2, "error: x\n  y")]

/-- Does a fence hold Lean output (a message header, a goal)? -/
def looksLikeLeanOutput (body : String) : Bool :=
  (Text.splitLines body).any fun l =>
    let t := Text.trim l
    t.startsWith "⊢ " || ["error: ", "warning: ", "info: "].any fun h =>
      t.startsWith h || (t.splitOn s!": {h}").length > 1

/-- Every `.txt` file under a folder (`generated/out/<chapter>/`). -/
partial def outFilesUnder (d : FilePath) : IO (Array FilePath) := do
  if !(← d.isDir) then return #[]
  let mut out := #[]
  for n in ← listDir d do
    if ← (d / n).isDir then out := out ++ (← outFilesUnder (d / n))
    else if n.endsWith ".txt" then out := out.push (d / n)
  return out

/-- `CONCEPTS.md` and `HINTS.md` are not rendered with substitutions, so a ```` ```text ```` fence
that quotes Lean output there must be a substring of one file under `generated/out/<chapter>/`
(§9.7: never hand-typed; chapter 05 checked its six by script). -/
def lintOutputFences (c : Ctx) (dir : FilePath) : IO (Array String) := do
  let ch := dir.fileName.getD ""
  let outs ← (← outFilesUnder (c.layout.generatedDir / "out" / ch)).mapM fun f => IO.FS.readFile f
  let mut ps := #[]
  for n in ["CONCEPTS.md", "HINTS.md"] do
    let p := dir / n
    unless ← p.pathExists do continue
    for (line, body) in fenceBodies (Text.normalizeNewlines (← IO.FS.readFile p)) "text" do
      if looksLikeLeanOutput body && !outs.any (fun o => (o.splitOn (Text.trim body)).length > 1) then
        ps := ps.push s!"{relOf c p}:{line}: this text block quotes Lean output that is in no file under generated/out/{ch}/; quote it from there (run ./prove dev facts after changing a demo)"
  return ps

/-- The names a by-name skill check gives that the solution declares nowhere (`theorem`, `lemma`,
`def`, `abbrev`, `instance`), for `dev gen`. -/
def byNameProblems (cfg : CheckConfig) (solution : String) : Array String := Id.run do
  let decls := (Text.splitLines (Text.blankCommentsAndStrings solution)).filterMap fun l =>
    match (Grade.codeTokens l).toList.dropWhile (["private", "protected", "noncomputable", "partial"].contains ·) with
    | k :: n :: _ => if ["theorem", "lemma", "def", "abbrev", "instance"].contains k then some n else none
    | _ => none
  let mut ps := #[]
  for (k, ns) in [("constructs_deny_by_name", cfg.constructsDenyByName.map (·.1)), ("tactics_require", cfg.tacticsRequire.map (·.1)),
      ("term_only", cfg.termOnly), ("forbid_local", cfg.forbidLocal.map (·.1)), ("names_used", cfg.namesUsed.map (·.1)),
      ("one_tactic", cfg.oneTactic), ("tactics_deny_by_name", cfg.tacticsDenyByName.map (·.1))] do
    for n in ns do
      unless decls.any (nameMatches n ·) do ps := ps.push s!"`{k}` names `{n}`, which the solution does not declare"
  return ps

/-- Commands of a `meta` item's hidden fragment that check 16 cannot lock: it compares each named
hidden declaration with the course's compile, so an `example` or a `#guard` a learner
`macro_rules` rewrites would pass unnoticed (regression red team, open item 3). Gate 43, Gate 44
and `reflect` state each check as a named theorem. -/
def metaHiddenProblems (fragment : String) : Array String :=
  ((Text.splitLines (Text.blankCommentsAndStrings fragment)).zipIdx.filterMap fun (l, i) =>
    let t := Text.trim l
    if ["example", "#guard", "#eval", "#check", "#print"].any (fun k => t == k || t.startsWith (k ++ " ") || t.startsWith (k ++ "_"))
    then some s!"hidden fragment line {i + 1}: `{(t.splitOn " ").headD t}` in a `meta` item is not locked by check 16 (a learner `macro_rules` can rewrite it); state the check as a named `theorem`"
    else none)

#guard (metaHiddenProblems "-- @fragment\ntheorem a : True := by trivial\nexample : True := by trivial\n#guard_msgs in #print axioms a").size == 2

/-- Authoring lints on every item under a chapter folder. -/
def lintItems (c : Ctx) (dir : FilePath) : IO (Array String) := do
  let mut ps := #[]
  for j in ← jobsUnder c dir do
    if let .skipped why := j then ps := ps.push s!"a folder holds check.toml but is not an item folder: {why}"
    let .item f := j | continue
    match ← CheckConfig.load f.checkToml with
    | .error e => ps := ps.push s!"{f.relDir}/check.toml: {e}"
    | .ok cfg =>
      ps := ps ++ cfg.authoringProblems.map (s!"{f.relDir}/check.toml: " ++ ·)
      if cfg.metaMode != .none then
        if let some h := cfg.hidden then
          let hp := f.solutionDir / h
          if ← hp.pathExists then ps := ps ++ (metaHiddenProblems (← IO.FS.readFile hp)).map (s!"{relOf c hp}: " ++ ·)
    for p in f.leanFiles do
      let sol := f.solutionFor p
      unless ← sol.pathExists do ps := ps.push s!"{relOf c p}: no solution at {relOf c sol}"; continue
      let solText ← IO.FS.readFile sol
      if let .ok cfg := ← CheckConfig.load f.checkToml then
        ps := ps ++ (byNameProblems cfg solText).map (s!"{f.relDir}/check.toml: " ++ ·)
      let starter := Text.normalizeNewlines (← IO.FS.readFile p)
      -- a `-- @shipped` region keeps the starter's body (a review's flawed proof, an AI item's
      -- proof); every other region must be the placeholder the solution rebuilds to
      match Gap.expectedStarter solText starter with
      | .error e => ps := ps.push s!"{relOf c sol}: {e.msg} (line {e.line})"
      | .ok ch => if ch != starter then
          ps := ps.push s!"{relOf c p}: the starter differs from the challenge rebuilt from its solution"
      if let .ok scan := Gap.scan starter then
        let cfgDefs := ((← CheckConfig.load f.checkToml).toOption.map (·.learnerDefs)).getD #[]
        for r in scan.regions.filter (·.shipped) do
          -- a fix-the-code exercise ships the buggy body of a `learner_defs` definition
          -- (open-11-01-fix-the-code-items §1)
          let holdsDef := (scan.body r).any fun l => cfgDefs.any fun d =>
            ((Grade.codeTokens l).toList.take 3).contains ((d.splitOn ".").getLastD d) && (Grade.codeTokens l).contains "def"
          unless f.id.kind matches .review | .ai _ | .part _ "review" || holdsDef do
            ps := ps.push s!"{relOf c p}:{r.openLine}: `-- @shipped` is for review and AI items only (GAP {r.id})"
          -- a shipped `helpers` region is the teammate's helper; the item's other regions carry
          -- the markers that make the starter state
          unless scan.hasMarker r || r.kind == .helpers do
            ps := ps.push s!"{relOf c p}:{r.openLine}: the shipped region GAP {r.id} needs a `-- GAP` marker on one of its lines, so the item starts in its starter state"
          if (scan.body r).all Text.isBlank then
            ps := ps.push s!"{relOf c p}:{r.openLine}: the shipped region GAP {r.id} ships nothing; drop `-- @shipped`"
      if let .ok scan := Gap.scan solText then
        for ln in scan.placeholdersOutside do ps := ps.push s!"{relOf c sol}:{ln}: a GAP placeholder in a solution"
        -- a solution has no marker, except the false slot of an `either` pair (§7.6, §7.8)
        let cfg? := (← CheckConfig.load f.checkToml).toOption
        let falseRegions ← match Either.pairs ((cfg?.map (·.either)).getD #[]) solText with
          | .ok pairs => pure (pairs.map fun p => p.regionOf p.falseSlot)
          | .error e => ps := ps.push s!"{relOf c sol}: {e}"; pure #[]
        for r in scan.regions do
          if scan.hasMarker r && !falseRegions.contains r.id then
            ps := ps.push s!"{relOf c sol}:{r.openLine}: GAP {r.id} keeps a `-- GAP` marker in the solution; only the false slot of an `either` pair may"
  return ps

/-- `./prove dev gen [--check]`. -/
def cmdDevGen (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let k ← loadCourse c
  let mut g : GenOut := {}
  let mut cards := #[]
  let mut urls : Array (String × Json) := #[]
  for l in k.lessons do
    let page := s!"/learn/prove-it/{(l.folder.splitOn "/").getLastD ""}/{String.ofList (l.id.toList.drop 3)}-{l.slug}/"
    urls := urls.push (l.id, toJson page)
  for pkg in [Package.core, .math] do
    for n in ← listDir (c.layout.chaptersDir pkg) do
      let dir := c.layout.chaptersDir pkg / n
      let (g', cs) ← genChapter c k dir pkg g
      g := { g' with problems := g'.problems ++ (← lintItems c dir) ++ (← lintOutputFences c dir) }
      cards := cards ++ cs
      for j in ← jobsUnder c dir do
        if let .item f := j then
          let page := match f.id.lessonId? >>= k.lesson? with
            | some l => ((urls.find? fun (u : String × Json) => u.1 == l.id).map fun (u : String × Json) => u.2).getD (toJson "")
            | none => toJson s!"/learn/prove-it/{n}/"
          urls := urls.push (s!"x/{f.id}", toJson s!"{page.getStr?.toOption.getD ""}#{f.id}")
  -- checkpoints, capstones and drills: the same item lints (open-CP1-engine-requests §1.5)
  for d in ← setFolders c do
    g := { g with problems := g.problems ++ (← lintItems c d) }
    -- every part the protected mirror holds is a part of the learner's set folder (the set's rule
    -- counts the mirror's parts, so a mirror folder that is not a part would never pass)
    for n in ← mirrorParts c d do
      unless ← ((← partDir d (n.splitOn "-")) / "check.toml").pathExists do
        g := { g with problems := g.problems.push s!"{relOf c d}: the solution mirror holds part `{n}` (a graded file without a `.check.toml` sidecar), but {relOf c d} has no part folder with a check.toml for it; `./prove check` on the set would report it missing" }
  unless cards.isEmpty do
    g := { g with files := g.files.push (c.layout.root / "drills" / "CARDS.md",
      "<!-- Generated by ./prove dev gen from the card blocks; do not edit. -->\n# Review cards\n\n" ++ "\n".intercalate cards.toList) }
  let mut ok := true
  for (p, t) in g.files do
    let rel := relOf c p
    if check then
      let same ← if ← p.pathExists then pure ((← IO.FS.readFile p) == t) else pure false
      unless same do IO.println s!"STALE: {rel}"; ok := false
    else
      if let some d := p.parent then IO.FS.createDirAll d
      IO.FS.writeFile p t; IO.println s!"wrote {rel}"
  ok := (← writeOrCheck c (c.layout.generatedDir / "short-urls.json") (Json.mkObj urls.toList) check) && ok
  -- browser versions of Warm-up and Core practice (§10.6)
  let (live, liveProblems) ← browserVersions c k
  g := { g with problems := g.problems ++ liveProblems }
  ok := (← writeOrCheck c (c.layout.generatedDir / "live.json") (Json.mkObj [
    ("_comment", "Generated by ./prove dev gen: a live.lean-lang.org link to the starter of every Warm-up and Core exercise of a lesson on a path, core package (AUTHORING 10.6). Never edited by hand."),
    ("caveat", Live.caveat), ("items", Json.mkObj live.toList)]) check) && ok
  for p in g.problems do IO.eprintln s!"problem: {p}"
  return if ok && g.problems.isEmpty then exitPass else exitFail

end Prove
