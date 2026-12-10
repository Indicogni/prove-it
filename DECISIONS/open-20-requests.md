<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20 Requests from the chapter 20 lead

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1, §2, §7; integrator: §2, §3, §4; site owner: §6). §2 is **ship-blocking for §16.2** (escalated in review round 1, 2026-12-02): until it lands, 20-01-ex1, 20-01-ex2 and 20-01-st fail `--reference` on the real tree, so lesson 20-01 is BLOCKED in AUDIT-LOG/20.md. §3 is escalated to **needed before ship** in the same round: until it lands, the library-constant half of the construct budget is unverified for every item with `search = true`. §1, §4, §5 and §6 are not blocking. Recorded 2026-12-01 by the chapter 20 lead.

Lesson builders add their own construct requests in `DECISIONS/open-20-LL-constructs.md` (one file per lesson, so parallel builders never edit the same file) and refer to §3 here for the lead's first list.

## §1 Message kinds for "cannot be mutated" and "invalid `do` notation"

**Evidence.** `chapters/20-programs-that-do-things/demos/CannotMutate.lean` pins Lean's refusal of a reassignment under `#guard_msgs`: "Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated." It appears twice, once for a variable declared with `let` and once for a reassignment inside a `fun` passed to `List.forM`. `generated/lean-kinds.json` has no kind whose prefix matches, so a demo cannot declare `expect = "error <kind>"` for it, and 20-01 cannot show it with `:::read-the-error`.

**What the chapter does now.** `CannotMutate.lean` keeps both definitions under `#guard_msgs` (`expect = "sorry notMut sumWithForM"`), and 20-01 quotes the pinned docstring in a `lean` fence.

The same holds for the refusal of `do` without `Id.run` in front of it, pinned in `demos/NeedsIdRun.lean` (`expect = "sorry sumNoRun"`): "invalid `do` notation, expected type is not a monad application".

**Request.** Two kinds, each with a probe in `tools/registry/core/Kinds.lean`: `cannot-mutate`, text prefix "Variable `" followed by "cannot be mutated" (a regex, or the prefix "Variable `" if the engine matches the unused-variable linter by its tag first); and `do-not-monad`, text prefix "invalid `do` notation". Until they land, 20-01's `:::read-the-error` uses `demos/LoopBodyScope.lean` (`expect = "error unknown-identifier"`), a kind the course already has.

## §2 Registry entries for the 20-01 schedule row (blocking)

**Evidence.** `generated/schedule.constructs.json` schedules `let mut` and `for … in … do` at 20-01, but `generated/constructs.core.json` has no entry for the syntax kinds they produce. On a scratch copy (`.prove-out/scratch/ch20-lead/course`, deleted after the run), a candidate 20-01 reference

```lean
def total (a : Array Nat) : Nat :=
  Id.run do
    let mut s := 0
    for x in a do
      if x > 100 then return s
      s := s + x
    return s
```

was refused by `./prove --root <copy> check 20-01-ex1 --reference`:

```text
policy: `for x in a do` is not part of the course yet, so it cannot be used here (construct `doFor`)
policy: `s := s + x` is not part of the course yet, so it cannot be used here (construct `letIdDeclNoBinders`)
```

With those two kinds added by hand to the copy's `generated/constructs.core.json` (lesson 20-01), the next run named two more: `doForDecl` (`x in a`) and `doReassign` (`s := s + x`). With all four the item printed "goal met: pass (no sorry; definitions unchanged; tactics within the 20-01 policy)". `let mut s := 0` itself was accepted all along: it is a `doLet` node, registered at 02-06 as part of `do`.

**What the chapter does now.** Demos and examples use `let mut` and `for` freely (they are not graded against the policy). 20-01's exercises are written and checked on a scratch copy with the four kinds added; their AUDIT-LOG entries name this request.

**Request.** Registry entries (demo regions in `tools/registry/core/Constructs.lean`) for the 20-01 row:

| Item of the row | Syntax kinds | Reading |
|---|---|---|
| `for … in … do` | `Lean.Parser.Term.doFor`, `Lean.Parser.Term.doForDecl` | "for each x in a, do" |
| `let mut` | `Lean.Parser.Term.doReassign`, `Lean.Parser.Term.letIdDeclNoBinders` | "let mutable"; `x := e` is read "x becomes e" |

Optional: a predicate on `doLet` that marks the `mut` token, so that `let mut` counts as introduced at 20-01 and not at 02-06.

**Owner ruling requested (review round 2, 2026-12-02).** Rechecked on the real tree on 2026-12-02: `./prove check 20-01-ex1 --reference` still prints "policy: `best := x` is not part of the course yet, so it cannot be used here (construct `doReassign`)", and `generated/constructs.core.json` still has no `doFor` entry. If these registry entries have not landed before the integration pass, the owner is asked to rule (DECISIONS/0000-owner-rulings.md) on how 20-01 ships: wait for the entries, or another arrangement the owner names. The chapter does not change its items to avoid the constructs, and does not mark itself done while §2 is open.

## §3 Library constants the chapter needs (first list)

**Evidence.** Policy spikes on the scratch copy (`--reference`, every item at its lesson) refused only library constants once §2 was patched in; with `search = true` (allowed from 11-03 on every core path, §3.7 rule 6) every spike printed "goal met: pass … tactics within the 20-0N policy". The spikes: an allow-list theorem and the ledger Stretch (20-02), a hash-map counter and two array size lemmas (20-03), a log summary with `summarize_append` (20-04), and the loop chain `countErrors` = fold = `errorsIn`, `sumArr` = fold = `List.sum`, and `oddSum n = n * n` (20-05).

**What the chapter does now.** Exercises that need these constants set `search = true` with a comment naming this file (chapter 11's workaround), and prose names them in code spans, not `{{name …}}`, until the rows land. Each first lesson shows a `#check` card for its constants from a demo under `#guard_msgs` (§3.7 rule 6).

**Request.** Construct rows (core package), each with its `#check` card in the named lesson:

| Lesson | Constants |
|---|---|
| 20-01 | `forIn`, `ForInStep.yield`, `ForInStep.done`, `Id` (reading only: they appear in `#print` output) |
| 20-02 | `LawfulBEq`, `ReflBEq`, `LawfulBEq.eq_of_beq`, `List.contains`, `List.elem`, `List.mem_of_elem_eq_true`, `List.contains_iff_mem`, `instBEqOfDecidableEq`, `Float` |
| 20-03 | `Std.HashMap`, `Std.HashMap.insert`, `Std.HashMap.getD`, `Std.HashMap.getD_insert_self`, `Std.HashMap.getD_insert`, `EquivBEq`, `LawfulHashable`, `Array.set`, `Array.modify`, `Array.size_modify`, `Array.size_push`, `Array.replicate`, `dbgTraceIfShared` (reading only) |
| 20-04 | `IO.print`, `IO.getStdout` (reading only), `IO.RealWorld` (reading only), `String.splitOn`, `toString` |
| 20-05 | `List.foldl`, `Array.foldl`, `List.foldl_cons`, `List.foldl_nil`, `List.foldl_append`, `List.sum`, `List.sum_cons`, `List.range`, `List.range_succ`, `apply_ite`, `Array.forIn_toList`, `List.forIn_cons`, `List.forIn_nil` |
| 20-review | `List.contains_iff_exists_mem_beq` (or move it to 20-02) |

Lesson builders may remove constants their lesson does not use and add others in their own `open-20-LL-constructs.md`.

## §4 `part` for a branch chapter README

**Evidence.** `site/lib/lint.mjs` requires a `part` key in every chapter README and compares it with `chapter.json`; `site/build.mjs` groups a chapter by its branch when `part` is empty ("Spine chapters sit in numbered parts; branch and Mastery chapters have none and group by branch"). `chapters/20-programs-that-do-things/chapter.json` had no `part`.

**What the chapter does now.** `chapter.json` has `"part": ""` and the README has `part: ""`. `node site/build.mjs` reports `lint: 0 errors` with this pair, and `node scripts/ci/split-check.mjs` says "all data files agree".

**Request.** Integrator: confirm `part: ""` as the convention for chapters 21 to 26 and 30 to 46, or set another value in every branch `chapter.json`.

## §5 A recorded run of an executable (20-04)

**Evidence.** 20-04 builds a program (`logstat`) in the learner's own Lake project, as 09-06 does, and nothing in `generated/` records the output of `lake exe`. This is the request of `DECISIONS/open-09-06-run-output.md`, deferred by the engine owner to `dev facts --env` (about 60 lines).

**What the chapter does now.** 20-04 quotes the pure core's output through `#eval` anchors in an example and `#guard` lines, and says that the program prints those values, as 09-06 does.

**Request.** None new; 20-04 applies the 09-06 request when it lands.

## §6 Inline code keeps its spaces (site)

**Evidence.** Review round 1 (2026-12-02): 20-04's LAB discusses the log line `GET /  200 512`, whose two spaces after the path are the point (`String.splitOn " "` gives an empty word). Inline code spans collapse runs of spaces in HTML, so the line reads as if it had one space.

**What the chapter does now.** 20-04 shows the three log lines in a fenced `text` block, where spaces are kept, and the prose no longer quotes the line inline.

**Request.** Site owner: `white-space: pre-wrap` (or `break-spaces`) on inline `code` in lesson pages, so that a code span keeps its spaces and still wraps at phone width.

## Review round 1 escalations (2026-12-02, chapter 20 fixer)

- **§2 is ship-blocking.** Lesson 20-01 teaches `for` and `:=`, and every correct answer to its three items is refused on `doFor`/`doReassign`. The items were not changed to dodge the constructs. When the four syntax kinds land, rerun `./prove check 20-01-ex1 --reference`, `20-01-ex2 --reference`, `20-01-st --reference` and record the pass lines in AUDIT-LOG/20.md.
- **§3 is needed before ship.** With `search = true` the policy check refuses no library constant, so DoD item 6 is unverified for 20-02 to 20-ai1. Meanwhile the chapter closes the shortcuts found in review with targeted `constructs_deny` (20-05-ex1), `tactics_deny` and `names_used` (20-02-ex3). When the rows land: drop `search = true` everywhere except 20-03-ex1 (finding the lemma is that exercise), convert code spans of registered constants to `{{name …}}`, and rerun every `--reference`.

## §7 The Tactic Predictor can show "internal exception #N" (engine)

**Evidence.** Review round 2 (2026-12-02): in `generated/labs/tactic-predictor/20-programs-that-do-things/demos/AllowListMoves.json`, as generated in round 1, the candidate `exact (List.contains_iff_mem).mp h` at anchor `m1` had a result message containing "internal exception #5". Lean shows the learner the elaborated error in the editor, not an internal exception number, so the lab showed a message no learner would meet.

**What the chapter does now.** The candidate is replaced by `rw [isAllowed, List.contains_iff_mem] at h`, whose generated result at `m1` is the instance failure the lesson teaches ("failed to synthesize instance of type class / LawfulBEq DerivedId"). `./prove dev labs 20-programs-that-do-things/demos/AllowListMoves` regenerated the file.

**Request.** Engine owner: `./prove dev labs` should refuse or flag a candidate whose recorded message contains "internal exception", or run the candidate as the editor elaborates it so that the learner's message is recorded.

## Site owner, 2026-12-02 (branch round): resolution

§6 landed: inline code in lesson prose (`p`, `li`, table cells, `blockquote`) keeps runs of spaces (`white-space: pre-wrap`, at zero specificity so code-only table cells keep their one-line rule); checked at 390 px in headless Chrome. 20-04 may now write the log line as inline code.

## Integrator, branch fixes (2026-12-02)

§3 resolved: the per-lesson rows of §3 and of `open-20-0N-constructs.md` landed (reading-only rows for `forIn`, `ForIn`, `ForInStep*`, `List.forM`, `s!`, `ReflBEq`, `instBEqOfDecidableEq`, `instLawfulBEq`, `IO.*` and the others named reading only), with `List.mem_cons_self` and `List.mem_cons_of_mem` at 20-02, `max` at 20-04 and `Option.or` at 20-05 (the gate and twin folds name it). `search = true` is gone from every chapter 20 item except 20-03-ex1; `./prove check chapters/20-programs-that-do-things --reference`: "69 passed, 13 as expected, 0 not met". §4: `part: ""` confirmed as the convention for branch chapters (AUTHORING §7.3). Code spans of registered names became `{{name …}}` at first mention. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: kinds `cannot-mutate` (text prefix "Variable `") and `do-not-monad` ("invalid `do` notation") are generated from `tools/registry/core/Kinds.lean`; `demos/CannotMutate.lean` and `demos/NeedsIdRun.lean` may switch to `expect = "error cannot-mutate"` / `"error do-not-monad"` and feed `:::read-the-error`.
- §2: landed. `doFor`, `doForDecl` (key `for … in … do`), `doReassign`, `letIdDeclNoBinders` (key `let mut`) are registered at 20-01 with demo regions. Real tree: 20-01-ex1, 20-01-ex2 and 20-01-st `--reference` → "goal met: pass … constructs within the 20-01 policy" (AUDIT-LOG/20.md). `./prove dev constructs --check` now fails while a token scheduled on a path is unregistered.
- §7: `./prove dev labs` reports a candidate whose message holds "internal exception" as a model problem; a candidate that hits the recursion or heartbeat limit is recorded as `error` with Lean's message instead of stopping the run; a candidate that closes the goal with `sorry` is recorded `closed-with-sorry` (shown "closed with sorry: not a proof").

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §2 and §7 done (2026-12-02, verified: kinds `cannot-mutate`, `do-not-monad`; 20-01 references pass). §5 (a recorded `lake exe` run): **deferred, later**, with `./prove dev facts --env` (open-site-fixer-requests §13). Reason: an environment fact for CI to generate on its runners, not a Mastery blocker; 20-04 and 09-06 keep their wording without numbers.
