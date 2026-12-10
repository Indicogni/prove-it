<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 Chapter 00: site, engine and integrator requests

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); engine items §5, §14, §15, §16 and §29 resolved 2026-12-01 by the engine owner (below); §8 resolved 2026-12-01 by the owner (DECISIONS/0006 #2); otherwise open (site owner: §1 to §4, §10 to §13, §19 to §22, §27, §30; engine owner: §5, §6, §14 to §16, §23, §29; integrator: §7 to §9, §17, §24 to §26, §28). **Blocking for chapter 00's definition of done (§16.2), marked by the round-1 fixer: §2, §3, §4, §5 and §14**, unless the owner records a deferral per AUTHORING §16.3. The others are not blocking: chapter 00 ships the workaround named in each section. Recorded 2026-11-30 by the chapter 00 lead; round-1 fixer additions dated below. Site requests resolved 2026-12-01 by the site owner (1, 2, 3, 4, 10, 11, 12, 13, 19, 20, 21, 22, 27, 30; a note under each). Chapter 00 applied the landed fixes 2026-12-01 (round-3 fixer, a note under each): §3, §4, §5, §7, §11, §12, §14, §15, §19, §22, §23, §28; §14 is no longer blocking. §10 waits on the integrator's M1 and M8 texts for 00-04.

## 1. Proof Theater: a plain-English gloss beside each step (site)

**Evidence.** CURRICULUM §4.4, 00-03: "Proof Theater on a three-step proof of `p ∧ q → q ∧ p`, with a plain-English gloss beside each generated state ("you may assume p and q; you must show q and p")"; 00-02 shows the `clamp` proof "read-only in Proof Theater". `site/assets/labs/proof-theater.js` shows the source, Lean's state and the goal-count prediction; it has no per-step text from the course. `:::lab` accepts a body, but that body is one intro paragraph above the lab, not text tied to a step.

**What the chapter does now.** The lab runs in predict mode on `00-the-claim-that-held/examples/FirstProof` (00-03) and `00-the-claim-that-held/demos/ClampNoGuard` (00-02). The glosses sit in REASON, one short paragraph beside each `:::state <key>@<anchor> after` block.

**Request.** An optional gloss per anchor that the theater shows under the state after that step, for example a model file `labs/models/proof-theater/<key>.json` holding `{ "v": 1, "glosses": { "s1": "You may assume h: p and q. You must show: q and p." } }`, rendered with `textContent` and listed in the static fallback. The build should refuse a gloss for an anchor the states file lacks, and a gloss that contains `⊢` (a gloss is prose, never a hand-typed state).

**Site owner, 2026-12-01: resolved.** An optional `labs/models/proof-theater/<key>.json`, `{ "v": 1, "glosses": { "<anchor>": "<sentence>" } }`, puts a gloss ("In words") under the state after that step, in the lab and in its static view. The build refuses a gloss for an anchor the states file lacks, one that holds `⊢`, or one the prose lint refuses.

## 2. The spoken-reading card on every page (site)

**Blocking** for chapter 00's definition of done (round-1 fixer, 2026-11-30), unless the owner defers it (§16.3).

**Evidence.** AUTHORING §2.8: "The spoken-reading card (I41) first appears in 00-03 (reading only) and the input card in 01-01; both are a sticky reference on every page from then on." The site has the readings in `site/lib/lean-highlight.mjs` (`UNICODE`), uses them for screen readers and the reference page's Unicode table, and has no sticky card.

**What the chapter does now.** 00-03 shows figure I41 and links the reference page's Unicode table.

**Request.** A collapsible card in the sticky repo strip on every lesson page from 00-03 on, generated from `UNICODE`: glyph and spoken reading from 00-03, plus the input abbreviation from 01-01 (per path).

**Site owner, 2026-12-01: resolved.** Every lesson from 00-03 on has a "Glyphs so far" card in its strip, generated from `UNICODE`: each glyph the course has shown up to that lesson, with its spoken reading, and the editor input from chapter 01 on (01-00 and 01-01). It folds like "Tactics so far" and links the reference table.

## 3. Generated figures I38 (course map) and I39 (spine and branches) (site)

**Blocking** for chapter 00's definition of done (round-1 fixer, 2026-11-30), unless the owner defers it (§16.3). Until it lands, 00-05 "How this course works" carries a hand-made table of the spine, the branches and Mastery (no counts), so the section has a picture; replace that table with the two directives below when the figures exist.

**Evidence.** `chapters/00-the-claim-that-held/figures/figures.json`: I38 has form `L`, `G` ("the course map (generated from front matter)"), I39 has form `G` ("generated from `course.json`"); both are placed in 00-05. `renderFigure` in `site/build.mjs` inlines only hand-drawn `figures/I<n>-<slug>.svg` files, and §3.6 rule 5 forbids hand-drawing what the build can generate.

**What the chapter does now.** 00-05 links the home page's course map and the `/paths/` pages instead. The directives the lesson will use once the figures exist, placed after the paragraph that introduces paths and the lens switch:

```text
:::figure I38 caption="What you're looking at: every lesson of the course, grouped by part, with the Essentials lessons marked; the filter shows one path at a time." misread="the order is fixed for everyone"
:::figure I39 caption="What you're looking at: the spine every learner takes, the two branches after it, and Mastery after a branch." misread="the branches are separate courses"
```

**Request.** `:::figure I38` and `:::figure I39` rendered by `site/lib/figgen.mjs` from `course.json` and `paths.json` at build time (static SVG, both themes, readable at 360 px, no counts unless generated).

**Site owner, 2026-12-01: resolved.** `:::figure I38` and `:::figure I39` are generated from `chapter.json` and `site/paths.json` (`courseMapSvg`, `spineSvg` in `site/lib/figgen.mjs`): theme-aware SVG, readable at 360 px, with counts only from the data. I38 draws one dot per planned lesson, Essentials filled, and a "Show one path" control dims the lessons off a path; I39 draws the spine, the two branches with their capstones, and Mastery. Both are on the home page (their `home` placements); a hand-drawn file for either fails the build. 00-05 and 12-06 can place the directives now.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** The hand-made spine and branches table in 00-05 "How this course works" is gone; the two directives of this section follow the paragraph on paths, which keeps one sentence naming Essentials. The built page carries both generated figures (`fig-map`, `fig-spine`).

## 4. The editor workbench card on the reference page (site)

**Blocking** for chapter 00's definition of done (round-1 fixer, 2026-11-30), unless the owner defers it (§16.3). Round 1 cut the lesson's card to three rows (Infoview, hover, Restart File); the full card is in `CONCEPTS.md` 00-05, which is the source to move to the reference page.

**Evidence.** CURRICULUM §4.4, 00-05: "An editor workbench card, also on the reference page"; AUTHORING §10.1 lists "the editor workbench card (00-05)" among the reference page's sections. The reference page has no such section.

**What the chapter does now.** 00-05 holds the card as a table in REASON.

**Request.** A reference-page section rendered from one source, so 00-05 and the reference page cannot drift (for example a `site/pages/workbench.md` that the lesson embeds and the reference page includes).

**Site owner, 2026-12-01: resolved.** One source, `site/pages/workbench.md` (the full card of `CONCEPTS.md` 00-05, with `{{lesson}}` links): the reference page shows it under "Workbench", and a lesson embeds it with the self-closing directive `:::workbench`. 00-05 can replace its table with the directive.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** 00-05 keeps its three-row card for chapter 01 and now links the full card on the [reference page](/learn/prove-it/reference/#workbench) (section `#workbench`), which the site renders from `site/pages/workbench.md`. The full card in `CONCEPTS.md` stays for terminal readers.

## 5. Hidden-check wording for value items (engine)

**Blocking** for chapter 00's definition of done (round-1 fixer, 2026-11-30). Extended below ("Round-1 extension").

**Evidence.** Chapter 00's exercises ask for values, never proofs: a GAP holds a number, and a hidden fragment checks it with `#guard` (spike on a scratch copy, `./prove --root <scratch> check 00-01-ex1` with the answer 28):

```text
  hidden-checks: a hidden check failed at line 4 of the hidden checks: Expression isPrime (poly firstFailure) == false did not evaluate to `true`. The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given
```

The last sentence is advice for theorem items; here there is no theorem, and it sends the learner looking for a statement they changed.

**What the chapter does now.** Each exercise README says what the hidden check evaluates, in plain words, so the learner can read the `Expression … did not evaluate to true` part.

**Request.** For a failing `#guard` (or any hidden failure that is not a theorem), print the expression line and the remediation lesson without the "keep each statement and its binders" sentence.

**Round-1 extension (2026-11-30).** The value READMEs no longer tell learners to ignore part of the message (that advice moved to hint 1 of each item, without the word "binders"). Two more pass-line words mislead on value items:

- `00-ai1 --reference` prints "goal met: pass, checked by the kernel against the locked statement  (no sorry; axioms: none; statement matches; definitions unchanged; every hypothesis used; hidden checks pass; tactics within the 00-05 policy)". "every hypothesis used" should be left out when the locked statement has no hypothesis binders (round 2: `decide +kernel` builds one closed auxiliary proof, so the check has nothing to inspect; the README now says the phrase "says nothing here"), and the policy named should be the item's own lesson (`lesson: 00-04` in the README front matter), not the chapter's last lesson. `ai/1-forty-tests/check.toml` records why 00-05 is harmless here.
- For the four value exercises the line says "tactics within the 00-0N policy" although nothing the learner writes is a tactic; "constructs within the 00-0N policy" would be accurate.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** Checked on a scratch copy: a wrong answer in 00-01-ex1 prints "a hidden check failed: `isPrime (secondPoly firstFailure) == false` is false for your answer", with no sentence about statements. Hint 1 of 00-01-ex1, 00-02-ex1, 00-03-ex1 and 00-05-ex1 now ends "If the check fails, its message names the hidden check that is false for your answer."

## 6. `./prove doctor` output for 00-05 (engine)

**Evidence.** 00-05 teaches `./prove doctor`; its output names the machine's disk space and sandbox support, so it cannot be a committed `generated/out/` file, and §9.7 forbids hand-typing it.

**What the chapter does now.** 00-05 describes the output in words (one line per check, a last line saying the workbench is ready) and quotes no line of it.

**Request.** A normalised sample, for example `generated/out/engine/doctor.txt` written by `./prove dev facts --only engine` with the disk and sandbox lines replaced by placeholders, which `:::expected engine/doctor` could show with a caption saying the numbers differ per machine.

**Round-1 addition (2026-11-30).** Before chapter 30 the Mathlib line reports that the build cache is not downloaded, which reads as a problem and may start a large download nobody needs yet. Print "not needed until 30-01" first on that line. 00-05 now says: "Before chapter 30 the Mathlib line says its cache is not downloaded; that is expected, leave it."

## 7. Negative numerals before 01-02 (integrator)

**Evidence.** A value GAP in chapter 00 that holds `-1` fails check 12 (spike, 00-02-ex1): "`-1` is not part of the course yet, so it cannot be used here (construct `«term-_»`)". Unary minus is introduced in 01-02 with `Int`.

**What the chapter does now.** Every chapter 00 item asks for whole numbers from 0 up and says so in its GAP comment and README; every reference answer is non-negative.

**Request.** None unless the integrator prefers to register negative integer literals with the numerals; then the READMEs can drop the sentence.

**Round-2 extension (integrator, 2026-11-30).** «term-_» (unary minus) is in no registry entry: 01-02 introduces only binary subtraction, so the check names no lesson for `-5`, and the round-1 sentence "a minus sign in your files is taught in 01-02" was false. Register «term-_» at the lesson that teaches negative literals, so the policy message can name it. Meanwhile 00-02 PRACTICE and the READMEs of 00-02-ex1 and 00-03-ex1 say "negative numbers in your files come in a later lesson, so the check refuses `-1` here", with no lesson number; add the number when the registry has one.

**Round-1 addition (engine, 2026-11-30).** The policy message shows learners the engine's syntax-kind name: "`-1` is not part of the course yet, so it cannot be used here (construct `«term-_»`)". Print a readable construct name from the registry instead, for example "(unary minus, taught in NN-LL)". The round-2 wording in the value READMEs and 00-02 is in the round-2 extension above; the old sentence "the course has not introduced negative numbers yet" stays gone: 00-02 introduces `Int` with its negatives.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** The 00-02 PRACTICE line and the READMEs of 00-02-ex1 and 00-03-ex1 say "negative numbers in your files come in lesson 01-02"; "the check refuses `-1` here" stays.

## 8. Where the long form of the sentence sits in 00-04 (integrator, ruling)

**Evidence.** CURRICULUM §4.4, 00-04 asks for "the sentence, both forms" and also says "The technical names (the de Bruijn criterion, the elaborator, the kernel, axioms) appear only in a `:::deeper` fold; the trunk uses no word the learner has not met." The long form (§2.2) uses "type", "value" and "kernel", which chapter 00 has not taught.

**What the chapter does now.** The trunk of 00-04 carries the short form verbatim and a plain paraphrase of the long form ("Lean's small checker confirms only that the proof proves the statement as written; whether the statement says what you meant is your job"). The `:::deeper` fold carries the long form verbatim with "kernel", "type" and "value" defined.

**Request.** Ratify, or rule that the long form goes in the trunk with each word defined in place.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #2).** Ratified as built: the short form and a plain paraphrase in the trunk, the long form verbatim in the `:::deeper` fold with its words defined. CURRICULUM §4.4, 00-04, now says so.

## 9. Register text changed for I1 (integrator, record)

`figures.json` row I1 had `misread: "\"covers\" means covers the statement as written"`, which states the truth rather than the wrong reading, so "Do not read this as: …" would have told readers the opposite. The row now reads "a proof covers every input you had in mind; it covers the inputs its statement, as written, allows". `scripts/ci/split-check.mjs` passes.

## 10. Misconception callouts print the register's technical "truth" in a chapter 00 trunk (site, from 00-04)

**Evidence.** `:::misconception M8 src=…` in `chapters/00-the-claim-that-held/lessons/04-who-checks-the-checker.md` renders the register text of `site/misconceptions/M8.json` under "What Lean does": "Tactics build a term; the kernel re-checks it. A buggy tactic fails; it cannot prove false things." (built page, `dist/learn/prove-it/00-the-claim-that-held/04-who-checks-the-checker/`). CURRICULUM §4.4 for 00-04 says the words kernel, elaborator, axiom, type and term appear only in a `:::deeper` fold. M1's register truth uses "vacuous", which chapter 00 has not taught. Both callouts are required in 00-04 (first placement on every path, §4.9).

**What the chapter does now.** The lesson's own M8 body adds one sentence that glosses the two words ("In the box above, the kernel is that small checker and a term is the finished proof; the fold at the end of REASON says more."), and the M1 body glosses "vacuous". The trunk itself still uses neither word anywhere else.

**Round-2 change (2026-11-30).** Round 2 found the callouts in LAB, between reveals: a reveal is hidden until its commit, a callout is not, so "If you picked …" answered the commits early. Every chapter 00 callout (M2 in 00-01, M1 and M8 in 00-04, M13 in 00-05) now sits at the start of REASON, with its glossing sentence, after LAB and its reveals; §4.9's "after the reveal" still holds. 00-01's gloss of "type" no longer tells readers to read the box differently ("a statement can narrow it further, as REASON shows"). **Site request (restated):** render a misconception callout only after the reveal it follows has opened, so a callout can sit next to its reveal again.

**Round-1 escalation (2026-11-30).** The round-1 review found the workaround itself harmful: positional glosses ("in the box above") and register truths that contradict the chapter. 00-04 now glosses "vacuous" and "kernel"/"term" in a sentence before each callout that names the callout, with no positional reference; 00-01 does the same for M2's "type". The suggested M8 text below is amended to the qualified form (a tactic's bug cannot make the checker accept a wrong proof; an added axiom shows in the axiom list). Second request: render a misconception callout only once its commit's reveal is open, since today the callout is visible while the reveal it follows is still hidden, and it answers the commit.

**Request.** An optional per-placement plain truth in `site/misconceptions/M<n>.json` (for example `"placements": [{ "lesson": "00-04", "note": "preview", "truth": "Tactics build the proof; a small checker re-checks it. A tactic with a bug produces an error, not a proved theorem; the only way round the checker is an added axiom, and the axiom list shows it." }]`), which the callout shows instead of the register truth on that lesson. Suggested M1 text for 00-04: "Lean checks the proof of the statement as written; a wrong or weak statement, proved, still proves nothing useful." Once it exists, 00-04 drops its two glossing sentences.

**Site owner, 2026-12-01: resolved.** Both requests. A placement in `site/misconceptions/M<n>.json` may carry `"truth"`, which the callout prints instead of the register truth on that lesson (the integrator adds the texts). With JavaScript, a callout stays hidden until a commit that tests it is answered, as that commit's reveal does; without JavaScript it shows. A callout can sit next to its reveal again.

**Chapter 00 fixer, round 3, 2026-12-01: not applied yet in 00-04.** `site/misconceptions/M1.json` and `M8.json` carry no 00-04 placement `truth` yet (checked 2026-12-01), so 00-04 keeps its two glossing sentences. Integrator: add the two texts suggested in the Request above; chapter 00 then deletes the sentences before the M1 and M8 callouts.

## 11. A middle dot in prose is read aloud as "focus on the next goal" (site)

Status: open, not blocking. Recorded 2026-11-30 by lesson builder 00-01.

**Evidence.** `site/lib/lean-highlight.mjs` lists `['·', '\\.', 'focus on the next goal']` in `UNICODE`, and the page renderer marks that glyph everywhere in prose, not only in Lean code. In the built 00-01 page, the arithmetic "41·41" in a reveal rendered with the hidden text "focus on the next goal \." between the two numbers (read with `innerText` in Chromium; a screen reader says the same). The multiplication sign `×` is in the same table, read "times (pairs)".

**What the chapter does now.** 00-01 (lesson, its exercise README and `EXPLAIN.md`, and its HINTS and CONCEPTS sections) writes products with U+22C5 DOT OPERATOR `⋅` (41 ⋅ 43), which is not in `UNICODE`. Other chapter 00 files that write `·` between numbers have the same problem.

**Request.** Give `·` its spoken reading only inside code (Lean fences, code spans, `:::state`), and read it as "times" or not at all between digits in prose; then the chapter can return to `·`.

**Site owner, 2026-12-01: resolved.** `·` gets a reading by context (`readingAt` in `site/lib/lean-highlight.mjs`): in prose it reads "times" between digits and nothing elsewhere; in code, "focus on the next goal" at the start of a tactic line and "the argument of this small function" inside parentheses. The chapter can return to `·` in products.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** Every product in chapter 00 prose (lessons, `CONCEPTS.md`, `HINTS.md`, a local tag's truth in `chapter.json`, and the solutions' `EXPLAIN.md` and `ANSWER.md`) is back to `·` (69 replacements of U+22C5); between digits it now reads "times".

## 12. M2's register truth says "type" in 00-01's trunk (site, same shape as §10)

Status: open, not blocking. Recorded 2026-11-30 by lesson builder 00-01.

**Evidence.** `:::misconception M2` in `lessons/01-forty-tests-and-a-counterexample.md` (required: first placement of M2 on every path) prints `site/misconceptions/M2.json`'s truth, "Tests check sample inputs; a proof covers every input of the type." Chapter 00 keeps "type" out of every trunk.

**What the chapter does now.** The callout's own body speaks of inputs only ("A passing test settles the input it ran and no other"), and the lesson defines nothing about types.

**Request.** With the per-placement truth of §10, M2's 00-01 placement could read: "Tests check the inputs they try; a proof covers every input its statement allows." Round 1 (2026-11-30): escalated with §10. The register truth "every input of the type" contradicts the chapter's thesis (the statement, not the type, draws the fence); 00-01 now glosses it in a sentence before the callout.

**Site owner, 2026-12-01: resolved.** Covered by §10: a per-placement `"truth"` on M2's 00-01 placement replaces the register text on that lesson.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** 00-01 REASON drops the gloss of "type"; one sentence still introduces the misconception register before the first callout of the course.

## 13. Proof Theater's step rail widens the page at phone width (site, from 00-03)

Status: open, not blocking. Recorded 2026-11-30 by lesson builder 00-03.

**Evidence.** Built page `00-the-claim-that-held/03-your-first-proof-step-by-step/` in Chromium at 390 px: after the lab loads, `document.documentElement.scrollWidth` is 571 and `window.scrollTo(300, 0)` moves the page sideways (before the lab loads it is 390). Hiding elements one by one points at the `.vh` spans inside the rail buttons (`.pt-rail .pt-go code.pt-a`), the spoken readings of `⟨` and `⟩` in `obtain ⟨hp, hq⟩ := h` and `exact ⟨hq, hp⟩`. `.vh` is `position: absolute` (`site/assets/course.css`), and `.pt-rail` has `overflow-x: auto` but no positioned ancestor inside it, so the absolute spans are laid out against an outer box and escape the rail's scroll area. 05-01's theater (`05-connectives/examples/AndSwap`, whose rail also holds `obtain ⟨hp, hq⟩ := h`) shows the same effect, smaller (scrollWidth 402 at 390 px).

**What the chapter does now.** Nothing: the lab model and its source are fixed by the brief, and the fix is in the site's CSS.

**Request.** `position: relative` on `.pt-rail` (or on `.pt-go`), so the visually hidden readings stay inside the scrolling rail; then a 390 px check of every page with a Proof Theater.

**Site owner, 2026-12-01: resolved.** Rechecked: every page at 390 px, with each Proof Theater stepped three times, has `scrollWidth` equal to the viewport (2026-12-01). `.pt-rail`, `.table-wrap`, `.fig-art` and the strip row are positioned, so visually hidden readings stay inside their scroll boxes.

## 14. `./prove notes` writes the proof prompts for `explain: program` lessons (engine, from 00-05)

**Blocking** for chapter 00's definition of done (round-1 fixer, 2026-11-30; still blocking after round 2: on 2026-11-30 `./prove --root <scratch> notes 00` still writes "What I proved, and why the statement says what I meant" under all five chapter 00 headings). Round 2 moved the workaround to 00-05, where `./prove notes` is first run: its EXPLAIN IT says "For now its headings are the ones meant for lessons that prove a theorem; write your three answers under them, in the order of the prompts, and do the same for the answers you wrote for 00-01 to 00-04." 00-01 to 00-04 say only "under 00-0N in your notes, in the order of the prompts". Delete the 00-05 sentence when this lands.

**Evidence.** On a scratch copy with every chapter 00 lesson written (`explain: program` in each front matter), `./prove --root <scratch> notes 00` prints "wrote chapters/00-the-claim-that-held/NOTES.md (5 lessons)", and the 00-05 section holds "What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it" and "What this proof does not establish". AUTHORING §3.1 gives lessons that prove nothing the program prompts: "What this code computes, in my own words." / "On which inputs it might surprise me." / "What a test of it can and cannot tell me."

**What the chapter does now.** Each EXPLAIN IT beat lists the three program prompts in full, and HINTS.md's "check your explanation" sections answer those prompts. The notes file shows the other headings.

**Request.** `./prove notes NN` reads each lesson's `explain` field and writes the matching prompt set (§7.7), with the optional fourth line for both.

Chapter applied (chapter 02 fixer, round 1, 2026-12-01): on a scratch copy, `./prove --root <scratch> notes 02` writes "What this code computes, in my own words", "On which inputs it might surprise me", "What a test of it can and cannot tell me" and the optional fourth line under every chapter 02 heading, so all seven chapter 02 EXPLAIN IT beats dropped their "the notes file may show the headings meant for lessons that prove a theorem" sentence. The notes file path is named once, in the chapter README.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** On a scratch copy, `./prove --root <scratch> notes 00` writes "What this code computes, in my own words", "On which inputs it might surprise me", "What a test of it can and cannot tell me" and the optional fourth line under all five chapter 00 headings. The 00-05 EXPLAIN IT sentence about "headings meant for lessons that prove a theorem" is deleted; in its place, one sentence asks the reader to copy the answers kept for 00-01 to 00-04 under their own headings. No longer blocking.

## 15. `./prove my-proofs init` fails; `export` is a stub (engine, from 00-05)

**Evidence.** On a scratch copy: `./prove --root <scratch> my-proofs init` exits 2 with "course problem: my-proofs-template/core is missing, so there is nothing to copy"; `./prove --root <scratch> my-proofs export <dir>` exits 2 with "not implemented yet: Prove.cmdMyProofs export (lands before 09-06)". The repository has no `my-proofs-template/`.

**What the chapter does now.** 00-05 describes `./prove my-proofs init` as AUTHORING §5.4 and START.md define it (a git-ignored `my-proofs/` folder) and says the learner first needs it at milestone 1, lesson 01-05. It does not mention `export`, and commit b's right answer names the template ("Use this template"), not the export command.

**Request.** Commit `my-proofs-template/core` (and `mathlib/`) before 01-05 ships, so `init` works on the first milestone. Not blocking for chapter 00. Round 1 (2026-11-30): 00-05 and `CONCEPTS.md` now say "from 01-05, `./prove my-proofs init` will give it …"; restore the present tense when this lands (AUDIT-LOG/00.md restore table).

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** On a scratch copy, `./prove --root <scratch> my-proofs init` exits 0 ("copied 5 files from my-proofs-template/core/ to my-proofs/ …"; `my-proofs/` is in `.gitignore`). 00-05 "Your own work" and `CONCEPTS.md` 00-05 now say, in the present tense, that `./prove my-proofs init` gives (adds) a git-ignored `my-proofs/` folder.

## 16. `./prove path math --lens math` leaves the path unchanged (engine, from 00-05)

**Evidence.** On a scratch copy whose path is `essentials`: `./prove --root <scratch> path math --lens math` prints "path: essentials  lens: math"; `./prove --root <scratch> path math` alone prints "path: math", and `./prove --root <scratch> path software --lens code` sets both. The path name seems to be dropped when it equals the lens value.

**What the chapter does now.** 00-05 shows the two settings as separate commands (`./prove path software`, `./prove path --lens math`).

**Request.** Parse the positional path and `--lens` independently.

## 17. Register figure I169 for 00-05 (integrator)

**Evidence.** 00-05's REASON ends with what the dev container does not isolate (AUTHORING §13.8), the lesson's most safety-relevant idea, and its register figures I38 and I39 are generated figures the site cannot draw yet (§3). A concept figure is drawn and validated: `chapters/00-the-claim-that-held/figures/I169-container-is-not-a-sandbox.svg` (2.6 KB; `validateFigure` and `figureWarnings` report nothing; checked through `inlineFigure` with `figures.css` at 358 px, light and dark). The number 169 is the next free one at the time of writing (highest registered: I168); renumber if it is taken.

**What the chapter does now.** No `:::figure` directive, because a figure must be in `figures.json` and in `chapter.json` (`figures_home` and the lesson's `figures`), which the lead owns.

**Round-1 addition (2026-11-30).** CURRICULUM.md's chapter 00 "Figures:" line still lists I1, I2, I3, I38, I39, I40, I41 only. Append I169, I41b (see §24) and I170 (§25) to it.

**Request.** Add the row to `figures/figures.json`, `I169` to `figures_home` and to 00-05's `figures` in `chapter.json`, then the builder adds `I169` to the lesson's front matter and this directive after the bullet list in "Your own work, and what the container does not isolate":

```text
{ "id": "I169", "title": "What the dev container does not isolate (network, repository, forwarded credentials)", "form": ["S"], "placements": [{ "lesson": "00-05" }], "misread": "the dev container is a sandbox for untrusted code" }

:::figure I169 caption="What you're looking at: a Lean file you did not write, running inside the dev container; three arrows cross its edge to what it can still reach, and only your other files stay out of reach." misread="the dev container is a sandbox for untrusted code"
```

## 18. START.md names the Restart File command without its category (record, for the START owner)

**Evidence.** START.md, "If something goes wrong": "use **Lean 4: Restart File** from the command palette". The extension release the dev container pins (`leanprover.lean4@0.0.242`) declares `lean4.restartFile` with category "Lean 4: Server" and title "Restart File" (its `package.json` at tag v0.0.242), so the palette shows **Lean 4: Server: Restart File**. The Lean server's own notice (`src/lean/Lean/Server/FileWorker.lean` in the pinned toolchain) asks for the "Restart File" command.

**What the chapter does now.** 00-05 writes **Lean 4: Server: Restart File** and paraphrases the notice.

**Request.** Use the full palette name in START.md.

## Chapter integration, 2026-11-30 (integrator)

- §7: no change. Negative literals stay unregistered before 01-02; every item asks for whole numbers from 0 up.
- §8: not ruled here (owner ruling). The 00-04 layout stays as built: short form and plain paraphrase in the trunk, long form in `:::deeper`.
- §9 and figure misreads: a `misread` is printed after "Do not read this as", so it now holds the wrong reading only. Register row I1 reads "a proof covers every input you had in mind, whatever its statement says" (the text 00-01 already passed). The directives of I2, I3 (00-04) and I40 (00-02) lost their second, truth-stating clause; the truth is in each figure and its caption.
- §13: resolved on the current site. Every chapter 00 page with a Proof Theater (00-02, 00-03, 00-05), after three Next presses at 390 px, has `scrollWidth` equal to the viewport.
- §14 workaround, to undo when the engine fix lands: each EXPLAIN IT beat of 00-01 to 00-05 carries the sentence "The `NOTES.md` that `./prove notes 00` writes still carries the headings meant for lessons that prove a theorem; write your three answers under them, in order." (00-05: "For now its headings are the ones meant for lessons that prove a theorem; …"). Delete it from all five lessons once `./prove notes 00` writes the program prompts.
- §17: applied. Row I169 added to `figures/figures.json`, `I169` to `figures_home` and to 00-05's `figures` in `chapter.json`, to 00-05's front matter, and the directive placed after the bullet list in "Your own work, and what the container does not isolate". `split-check` passes.

## 19. Number commits with small answers: per-value bands (site, round 1)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer.

**Evidence.** 00-02 commit b (answer 2) and 00-03 commit b (answer 1): the bands are percentages (§3.2), so `close` (within 10 %) can never fire, `low` catches only 0, `high` only values above double, and the likeliest wrong answers (3 and 1 for clamp; 2 for the swap) all fall in `other`, which carries one `misc=` tag for several beliefs.

**What the chapter does now.** `other` is tagged with the likeliest wrong answer's belief and its text names the others; `close` is reworded so it is true whenever shown; `low` and `high` carry the belief of the values that reach them (`split-closes`, `facts-are-goals`, new local tags).

**Request.** Optional per-value bands for number commits, for example `band: =3 | … | misc=split-all-branches`, matched before the percentage bands.

**Round-2 addition (2026-11-30).** The review asked to drop the `misc=` tag from 00-02 commit b's `other` band (answer 2: a guess of 1 was recorded under `split-all-branches`) and to delete the `close` band, which can never fire. `site/lib/lint.mjs` refuses both ("number commit needs a \"close\" band with feedback"; "band \"other\" must name a misconception tag"). The chapter keeps `close` (its text is true whenever shown) and tags `other` with a new local tag, `split-count-off`, whose belief covers both wrong counts (one case for the branch that applies, or one per branch of the function). Second request: let `other` carry no tag when its feedback covers several beliefs, and let `close` be omitted when 10 % of the answer is below 1.

**Site owner, 2026-12-01: resolved.** Both requests. `band: =3 | … | misc=<tag>` catches one value before the percentage bands; `other` may carry no tag; `close` may be left out when 10 % of the answer is below 1 (or the commit says `exact: true`).

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** 00-02 commit b: `band: =1 | … | misc=split-picks-branch` and `band: =3 | … | misc=split-all-branches`; `other` carries no tag; `close` is gone (the answer is 2). 00-03 commit b (answer 1) also drops its `close` band, which could never fire. The local tag `split-count-off` is removed from `chapter.json`.

## 20. "Time" on every lens, and the empty HINTS block (site, round 1)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer.

**Evidence.** The README's old line "{{time 00 code}} (Code lens), … ; in a terminal, the chapter page shows them" read as nonsense in a browser. Chapter 00's lens times are equal (no lesson is lens-specific). The built chapter page also ends with an empty hints block for the chapter.

**What the chapter does now.** Round 2: the page shows one total and no per-lens figure, so the README says "the chapter page shows the generated total for the five lessons."

**Request.** Print "Time: X on every lens" when the three lens times are equal, and omit the chapter-level HINTS block when it has no entries.

**Site owner, 2026-12-01: resolved.** The chapter page prints "Time: X of core lessons on every lens" when the three lens times are equal, and the three times otherwise. A hint block with no entries is left out.

## 21. Strip header comments in the Proof Theater source pane (site, round 1)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer.

**Evidence.** The theater's source pane for `examples/FirstProof` shows the SPDX and copyright lines and the `-- @readonly` marker above the learner's first proof; the step labels `-- @at s1` are stripped from copied code but the header is not.

**What the chapter does now.** 00-03 says twice (REASON's preview and IN YOUR EDITOR): "comments that start with `-- @` are labels the course's tools use; ignore them."

**Request.** Strip the SPDX, copyright and `-- @…` header lines from the theater's source pane (keep the module docstring).

**Site owner, 2026-12-01: resolved.** The source pane leaves out the file's leading SPDX, copyright and `-- @…` lines (and the blank lines among them); the module docstring stays, and line numbers stay those of the file.

## 22. `{{lesson NN-LL}}` for planned lessons (site, round 1)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer.

**Evidence.** CURRICULUM asks 00-04 for "a teaser link to 45-05". `{{lesson 45-05}}` fails the build ("unknown lesson") because 45-05 is not built; the same holds for 12-01, 12-05, 41-05 and 45-04, which 00-04 names in plain text.

**Request.** Resolve a planned lesson (one in `course.json` but not built) to a non-link span with its id and title, or to its future URL, so chapters can write the teaser now.

**Site owner, 2026-12-01: resolved.** `{{lesson NN-LL}}` for a lesson in a `chapter.json` that is not written yet renders its ID and title, marked "in preparation", without a link.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** 00-04 writes `{{lesson 45-05}}`; the built page shows "45-05 What large AI-assisted formalizations show, in preparation" without a link.

## 23. AI items grade under the chapter's last lesson (engine, round 1)

See the round-1 extension of §5: the pass line of `00-ai1` names "the 00-05 policy" for an item whose README says `lesson: 00-04`.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** `ai/1-forty-tests/README.md` front matter gains `lesson: 00-04`; `./prove check 00-ai1 --reference` now ends "constructs within the 00-04 policy".

## 24. I41's register row and the reading-only variant I41b (integrator, round 1)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer.

**Evidence.** I41's register placement at 00-03 is "reading only", but `figures/I41-spoken-reading-card.svg` draws a "type it" column. Round 1 drew `figures/I41b-spoken-reading-card-reading-only.svg` and registered row I41b (placement 00-03) in `figures/figures.json`, `figures_home` and 00-03's `figures` in `chapter.json`; 00-03 renders I41b. I41 keeps its 00-03 placement because `scripts/ci/split-check.mjs` requires a row's first placement to be in the chapter whose register holds it.

**Request.** Move row I41 to chapter 01's register (first placement 01-01, input), drop its 00-03 placement, and remove I41 from 00-03's front matter and `chapter.json` entry. CURRICULUM's chapter 00 figure line can then name I41b instead of I41.

## 25. Register rows changed or added in chapter 00 (integrator, record, round 1)

- I2's `misread` was "the kernel is bug-free / axioms are not trusted", which prints "kernel" and "axioms" in the 00-04 trunk, where CURRICULUM allows those words only in `:::deeper`, and "bug-free" fails the overclaim lint. It now reads "the small checker cannot have bugs / nothing else is trusted"; 00-04's directive copies it exactly.
- New row I170, "The swap in three moves", form S, placement 00-03 (the concept figure the round-1 review asked for). Renumber if 170 is taken elsewhere.
- New local tags in `chapter.json`: `boundary-breaks`, `split-closes` (00-02), `and-same-moment`, `facts-are-goals` (00-03), `sorry-unused-name` (00-04). The review suggested `sorry-blocks-build` for 00-04's new distractor; its belief is about an unused placeholder name, so the tag is named for that.
- `must-evaluate`'s truth wrote products with `·`; now `⋅` (§11).

## 26. Library constants named in 00-04's deeper fold (integrator, round 1)

**Evidence.** The 00-04 `:::deeper` fold now says what each standard axiom is: `propext`, `Quot.sound`, `Classical.choice`. None is in `generated/constructs.core.json`, so `{{name …}}` cannot link them; they are written as code spans.

**Request.** Register the three (introducing lesson 41-05, read-only mention in 00-04 and 05-06), so later chapters can use `{{name}}` with the reference entry and `#check` card.

## 27. Show a second commit only after the first is answered (site, round 2)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

**Evidence.** 00-01 shows commits a and b together. Round 1's commit b prompt held the factorised value at n = 41, which refuted commit a's M2 distractor before the learner answered a. Any lesson whose commit b builds on the answer to commit a has the same leak.

**What the chapter does now.** Commit b's prompt is "At n = 41, is n² + n + 41 prime?"; the factorisation appears only in its feedback and reveal.

**Request.** Render commit b (and any later commit) only after commit a is answered, or keep it collapsed until then; without JS, show both.

**Site owner, 2026-12-01: resolved.** With JavaScript, commit b (and any later commit) shows only "Commit b opens once you have answered commit a." until commit a is answered; without JavaScript both show.

## 28. Is 09-01 on Essentials? (integrator, round 2)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

**Evidence.** `generated/schedule.tactics.json` introduces `split` in 09-01. `site/paths.json` `essentials_lessons` goes from 08-06 to 09-02, so an Essentials learner never takes 09-01. 07-01 (`unfold`) and 07-05 (`omega`) are on Essentials.

**What the chapter does now.** 00-02, 00-04 and CONCEPTS say "`split` in chapter 09", with no lesson number.

**Request.** Either put 09-01 on Essentials or name the Essentials lesson where `split` arrives on that path; the chapter will then name it.

**Chapter applied (chapter 00 fixer, round 3, 2026-12-01): resolved.** 00-02, 00-04 and `CONCEPTS.md` say "`split` in 09-03".

## 29. Do not advertise the raw log for value items (engine, round 2)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

**Evidence.** `./prove check 00-05-ex1` in the starter state ends with "raw log: .prove-out/00-05-ex1.log". That log holds the worker's messages, including the information message for the supplied `#eval` line (its value), which is the item's answer. The same holds for any item whose GAP is the value of an `#eval` in the file. A self-referential gap (`DECISIONS/open-00-self-ref-def-crash.md`) makes the crash point at the supplied `#eval` line, not at the gap.

**What the chapter does now.** Hint 1 of 00-05-ex1: "Write a number, not the name `infoviewAnswer`; if the check reports a crash at the `#eval` line, look at your gap first."

**Request.** For items whose answer is a value (a GAP inside a `def`, no theorem), do not print the raw-log line in the starter state, and do not write unmasked `#eval` output for lines outside the learner's GAPs; attribute a crash in a hidden or supplied evaluation to the learner declaration it evaluates.

## 30. Wrap long goals in Goal Tree cards at phone width (site, round 2)

Status: open, not blocking. Recorded 2026-11-30 by the chapter 00 fixer, round 2.

**Evidence.** 00-02's `:::tree 00-the-claim-that-held/demos/ClampNoGuard` in the narrow tree view (390 px) cuts the goal after `unfold clamp` at the card edge, which hides the second `if`.

**What the chapter does now.** No prose change: the full goal after `unfold clamp` is in the `:::state …@s1 after` of "Where omega got stuck", and the LAB's Proof Theater shows it too.

**Request.** Wrap long goal lines inside tree cards (or let each card scroll in the narrow view), so no goal text is cut.

**Site owner, 2026-12-01: resolved.** In the narrow (phone) tree layout a long goal wraps inside its card, which grows to hold it (up to six lines); the wide layout keeps one line and the full goal in the card's title.

## Engine items, resolved (engine owner, 2026-12-01)

- **§5 Hidden-check wording for value items:** a failing hidden `#guard` names the expression and the learner's value, with no advice about statements (selftest rows 154 and 157; open-02-requests §2 extends it to `example … := rfl`, row 190).
- **§14 `./prove notes` for `explain: program` lessons:** each lesson's prompt set comes from its `explain` field (row 159).
- **§15 `./prove my-proofs init` and `export`:** `my-proofs-template/` ships; `init`, `export` and `doctor --project` work (rows 133, 134, 148 to 153).
- **§16 `./prove path math --lens math`:** sets both (row 158).
- **§29 Raw log for value items:** a value item in its starter state does not advertise the raw log, and the log leaves out the supplied `#eval` value (row 156).

§6 and §23 (engine) stay open.

## Integrator resolution (2026-12-01)

- **§7 (row): resolved.** Unary minus (`-x`, `«term-_»`) is introduced at 01-02 and, through the 01-00 union row, on the fast lane. The 00-02 and 00-03 READMEs (and 00-02 PRACTICE) may now say "negative numbers come in lesson 01-02" (chapter 00 applies). The policy message still prints the kind name until the engine's readable-name request lands (§7, round-1 addition).
- **§12: resolved.** `site/misconceptions/M2.json` gives its 00-01 placement the truth "Tests check the inputs they try; a proof covers every input its statement allows." The site prints a placement's own truth (`site/build.mjs`, per-placement `truth`). 00-01 may drop the gloss sentence before the callout (chapter 00 applies).
- **§17: resolved.** CURRICULUM's chapter 00 "Figures:" line now reads I1, I2, I3, I38, I39, I40, I41b, I169, I170.
- **§18: resolved.** START.md writes **Lean 4: Server: Restart File**.
- **§24: resolved.** Register row I41 moved to `chapters/01-values-types-functions/figures/figures.json` (placements 01-01 `input` and 03-04), with its SVG; `figures_home` of both chapters, 00-03's `figures` in `chapter.json` and 00-03's front matter (`[I41b, I170]`) follow. The CURRICULUM chapter 00 line names I41b.
- **§26: resolved, with one correction.** `propext`, `Quot.sound` and `Classical.choice` are scheduled at **41-03** ("The three axioms", where CURRICULUM teaches them), not 41-05 (the trust ladder), and the engine registered them. The mentions in 00-04 and 05-06 are reading-only rows (00-04's row and three reading-only items of 05-06's row, DECISIONS/0006 #7), so both lessons may write `{{name propext}}` and the others; learners may write them only from 41-03.
- **§28: resolved by DECISIONS/0006 #10.** `split` is introduced at 09-03 on every path that includes it (`generated/schedule.tactics.json`), so the Essentials lesson that brings `split` is 09-03. Chapter 00 may name it.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§5 ext (hypotheses):** **Resolved.** The pass line leaves out "every hypothesis used" when no locked statement has a hypothesis, and also when the proof of a locked theorem is a closed term that binds none of its hypotheses (`decide +kernel` on `euler_always_prime`): the check reports "the proof of `…` is a closed term, so there is no use of a hypothesis to read" (skipped, not shown). `./prove check 00-ai1 --reference` now ends "(no sorry; axioms: none; statement matches; definitions unchanged; hidden checks pass; constructs within the 00-05 policy)". `tools/Grade/Hypotheses.lean`.
- **§6:** **Deferred, with an estimate.** The Mathlib line already reads "mathlib: not needed until 30-01 (…; its build is not downloaded yet, which is expected …)" (checked on the build machine). The normalised sample `generated/out/engine/doctor.txt` (disk and sandbox lines as placeholders, written by `dev facts --only engine`) is about 20 lines; it lands with `dev facts --env` (§9.6), which records the same environment facts.
- **§7 (message):** **Resolved** with open-01-engine-messages §1 (canonical): a registered construct is named by its registry key and reading ("(`≤`, read "at most")"), an unregistered syntax kind by its token (`«term_≤_»` prints as `≤`).
- **§23:** **Resolved; the mechanism exists.** An item's README `lesson:` decides its policy (`Prove.checkItem`, unchanged since round 1). `ai/1-forty-tests/README.md` has no `lesson:` key today, so the chapter's last lesson (00-05) applies. Chapter 00: add `lesson: 00-04` to that front matter.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Every engine item has its 2026-12-01 resolution except §6's normalised `./prove doctor` sample (about 20 lines): **deferred, later**. Reason: the doctor's lines are stable and quoted from START; a generated sample is wording work for the consolidation pass.
