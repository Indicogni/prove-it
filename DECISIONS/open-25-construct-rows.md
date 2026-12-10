<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25 Construct rows chapter 25 needs

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: schedule rows and the matching `constructs` lists in `chapters/25-refinement/chapter.json`; engine owner: registry demos). Not blocking yet: the chapter's exercises are not written. Recorded 2026-12-01 by the chapter 25 lead; lesson builders append the names their items need.

## Evidence

Policy spike on a scratch copy (`.prove-out/scratch/ch25-lead/course`, an rsync of the repository; deleted after the run): candidate references for the chapter's central proofs, each placed in a `GAP` of a throwaway exercise and graded with `./prove --root <copy> check <ID> --reference`.

| Candidate | Verdict |
|---|---|
| 25-01 `view_run` (induction on the operation list, `simp only`, `rw`) | goal met: pass, "tactics within the 25-01 policy" |
| 25-03 `replay_compactLog` with `generalizing seen`, `split`, `simp only [replay]`, `grind` | goal met: pass, "tactics within the 25-03 policy" |
| 25-03 `replay_compactLog`, structured, with `simp only [replay, hne, ite_false]` | refused: "`ite_false` is a real library name, but it is not introduced in the course yet" |
| 25-02 `view_push` (`simp [RingBuf.view, …, List.range_succ]`, then `grind [wrapAdd_inj, wrapAdd_lt]`) | refused: "`List.range_succ` is a real library name, but it is not introduced in the course yet" |
| 25-02 the same without `List.range_succ` | `grind` fails: it does not know `List.range (n + 1)` |
| 25-02 `view_pop` (`simp [… List.range_succ_eq_map …]`, then `grind`) | refused on `List.range_succ_eq_map` |
| 25-04 `@[csimp] theorem checksum_eq_checksumTR : @checksum = @checksumTR` (attribute in the locked header, proof `funext` then `exact`) | goal met: pass |

Constants inside supplied definitions (outside the gaps) are not refused by check 12, so `Array.set!`, `Array.replicate`, `List.range`, `String.splitOn` and `List.filter` in the chapter's supplied code pass today. AUTHORING §3.7 rule 5 still binds examples, so they are listed below. `demos/CheckCards.lean` holds the `#check` card of every name in the table (rule 6).

## Request

| Lesson | Items | Text |
|---|---|---|
| 25-02 | `Array.replicate`, `Array.set!`, `List.range`, `List.range_succ`, `List.range_succ_eq_map`, `Option.map`, `Nat.mod_eq_of_lt`, `Nat.mod_eq_sub_mod` | "the ring buffer's array functions (`Array.replicate`, `Array.set!`), `List.range` and its two unfolding lemmas, `Option.map`, and the two remainder lemmas behind `wrapAdd_eq_mod`, each with a `#check` card (`demos/CheckCards.lean`)". Drop any item chapter 20 (20-03) already introduces. |
| 25-04 | `@[implemented_by]` (attribute syntax), `@[csimp]` (attribute syntax), `List.dropLast`, `List.foldl`, `List.length_eq_lengthTR`, `List.map_eq_mapTR` | "the two attributes that attach compiled code to a definition, the list functions of the fast checksum, and two of the library's own `@[csimp]` theorems (cards only)". `@[implemented_by]` and `@[csimp]` stay banned in gate regions (§7.9); the rows let lessons and non-gate items use them. |
| 25-05 | `String.splitOn`, `List.filter`, `s!"…"` (string interpolation), `Id.run` if 20-01 does not introduce it | "the line parser's string functions and string interpolation" |

## What the chapter does now

Demos use the names freely. Lesson builders write `{{name …}}` only for registered names and write the others as code spans until the rows land. An exercise that needs one of the 25-02 lemmas either sets `search = true` (allowed from 11-03, §3.7 rule 6), or states a helper the learner proves in the `helpers` region, and records which in its AUDIT-LOG entry; the 25-03 proofs avoid `ite_false` (`simp [hne]` or `grind` close the same step). Restore step when the rows land: remove each `search = true` workaround, rerun `./prove check chapters/25-refinement --reference`, append "Chapter applied" here.

## Lesson builder 25-01 (appended 2026-12-01)

No new rows are needed for 25-01's graded items: `./prove check 25-01-ex1 --reference` and `./prove check 25-01-ex2 --reference` print "tactics within the 25-01 policy". Names and syntax the lesson's examples use outside learner regions, listed for rule 5:

| Item | Where | Note |
|---|---|---|
| leading-dot constructor patterns (`\| .put k v => …`) | `examples/LogStoreSquare.lean` (`LogStore.apply`, `Model.apply`), `demos/ViewRunStuck.lean`; also `examples/Compaction.lean`, `demos/OracleRun.lean`, `demos/RegressionGuard.lean` | No schedule row names the leading-dot form; the spine always writes the full constructor name. 25-01 REASON explains it at first use ("`.put k v` in a pattern is short for `Op.put k v`"). Request: a reading row at 25-01 ("a constructor written `.c` where the expected type is known"), or a ruling that `match … with` (02-03) covers it. |
| `≠` in `#guard` | `examples/LogStoreSquare.lean`, `examples/BinaryCounter.lean` | registered at 05-03; nothing to add |
| `case … =>` with names | `examples/LogStoreSquare.lean` (`view_run`) | tactic row at 05-04; nothing to add |

## Lesson builder 25-05 (appended 2026-12-01)

Graded items: `./prove check 25-05-ex1 --reference` prints "tactics within the 25-05 policy" (`decide`, terminal `simp`); `25-05-ex2` sets `search = true` (its learner region is a definition the learner may write with any list or array function; the reference uses `Array.toList`, `List.reverse`, `List.foldl`, `List.any`, `List.filter`, `Option.isSome`, `List.toArray`) and prints "constructs within the 25-05 policy". Restore step for `search` there: when the rows below land, the item may keep `search = true` (the learner chooses the functions), so nothing to restore.

**Blocking for a learner who writes the loop version of 25-05-ex2:** the compaction written with `let mut` and `for`, as the teammate's version in the file's doc comment is, is refused today ("`for e in s.log.reverse do` is not part of the course yet (construct `doFor`)", and `doReassign`), the gap recorded in `DECISIONS/open-20-requests.md` §2. On a scratch copy with the four kinds of that request added at 20-01 (`doFor`, `doForDecl`, `doReassign`, `letIdDeclNoBinders`), the loop version printed "goal met: pass … constructs within the 25-05 policy". Until §2 lands, the README and hint 3 point to the list-function version.

Names the lesson's examples and demos use outside learner regions (rule 5):

| Item | Where | Note |
|---|---|---|
| `String.splitOn`, `List.filter` | `examples/KvModel.lean` (`parseReq`), `demos/ParseReq.lean` | the lead's 25-05 row above |
| `s!"…"` (string interpolation) | `examples/KvModel.lean` (`reply`), every oracle copy | the lead's 25-05 row above |
| `for … in … do` in `IO` | `examples/KvModel.lean` (`main`) | 20-01 row; registry kinds requested in `open-20-requests.md` §2 |
| `IO.getStdin`, `IO.FS.Stream.lines`, `IO.println`, `def main : IO Unit`, `Array.toList` | `examples/KvModel.lean` (`main`) | 09-06 rows; nothing to add |
| `deriving Repr`, `deriving Inhabited` | `examples/KvModel.lean` (`Req`), `exercises/05-ex2-fix-the-compaction` (`Imp`, so that the vacuity guard's constant probe `default` elaborates) | `deriving` has a spine row (shown with `Repr` and `BEq`); `Inhabited` is a class name only, nothing to add |
| `List.take`, `List.foldl` | `solutions/…/05-st-read-the-shrunk-run/residue/ShrunkRunEvidence.lean` (maintainer evidence, not learner-facing) | none needed |

## 25-04 builder additions (2026-12-01)

**Evidence.** `./prove check 25-04-ex2 --reference` without `search = true`: "policy: `Max.max` is a real library name, but it is not introduced in the course yet" and the same for `List.foldl` (lines 49, 52, 55 of the solution, `SwapAudit.foldl_max_eq`, the learner's helper about `ts.foldl max best`). Every other 25-04 item passes the 25-04 policy as is.

**Request.** Add to the 25-04 row: `max` (`Max.max`, the larger of two values; `#check` card needed) and `List.head?` (used in a supplied definition of `25-04-ex2`; card needed). `List.foldl` and `List.dropLast` are already in the 25-04 row. Card text: "`max a b` is the larger of `a` and `b`; `xs.head?` is `some` of the first element, `none` for `[]`".

**What the chapter does now.** `chapters/25-refinement/exercises/04-ex2-audit-three-swaps/check.toml` sets `search = true`, recorded in `AUDIT-LOG/25.md`. Restore step when the rows land: delete the `search = true` line and its comment, run `./prove check 25-04-ex2 --reference` (must print "goal met: pass … tactics within the 25-04 policy"), and update the lesson's front matter `constructs` to the landed list.

## 25-02 lesson builder (appended 2026-12-01)

The 25-02 row above covers the lesson's examples and exercises, with one addition and one note.

| Lesson | Items | Text |
|---|---|---|
| 25-02 | `inferInstance` | "`inferInstance` in a supplied `instance` (the `Decidable` instance of `RingBuf.Inv` in `exercises/02-ex2-the-push-contract/PushContract.lean`, outside the GAPs), so the mutation check can decide a statement that uses `Inv`" |

- Where the names occur: `examples/RingBuffer.lean` (`view_push` names `List.range_succ`, `view_pop` names `List.range_succ_eq_map`, `pop_inv` and the squares use `Array.set!`, `Array.replicate`, `List.range`, `Option.map`), `examples/WrapAddProofs.lean` (none beyond the chapter's), `exercises/02-ex2-the-push-contract/PushContract.lean` (supplied `view_push` names `List.range_succ`; supplied code uses `Array.set!`, `List.range`; the learner's reference uses none of them), `demos/ModSlotLemma.lean` (`Nat.mod_lt`, registered at 09-03).
- No 25-02 item needs `search = true`: the learner never writes a `List.range` lemma, because `view_push` is supplied in `25-02-ex2` and `25-02-ex1` is pure arithmetic. `./prove check 25-02 --reference`: "0 in starter state, 3 passed, 0 not met", each with "tactics within the 25-02 policy".
- The lesson writes these names as code spans, never `{{name …}}`, until the rows land; then switch `List.range_succ` (REASON, "Reading the square for push") and `Option.map` to `{{name …}}`.

## 25-03 (lesson builder, 2026-12-01)

No new rows. The worked example and the reference solutions of 25-03 use only names introduced earlier on the software path: `ite_eq_right` (11-01, replacing `ite_false` in the skipped-entry branch of `replay_compactLog`), `List.length_cons` (10-01), `Eq.trans` (07-02); `./prove check 25-03-ex1 … 25-03-st --reference` each report "tactics within the 25-03 policy". The Stretch supplies a hand-written `dropTombstones` instead of `List.filter`, so the learner's helper lemmas never name an unregistered constant. `List.filter` and `Option.isSome` appear only in the hand-mutant blocks of `solutions/…/03-ex2-safe-compaction/mutants/M2` and `M4` (protected, never shown), and `List.reverse` in `M1`.

## Gate builder: gate, twin, review, Mixed item, AI items (appended 2026-12-01)

No new rows are needed for the graded references: `./prove check 25-gate --reference`, `25-gate-twin`, `25-review`, `25-mx` and `25-ai2` print "tactics within the 25-05 policy" (`25-ai2`: "constructs within the 25-05 policy"), and `25-ai1` prints "tactics within the 25-04 policy". Names in supplied code and protected files, listed for rule 5:

| Item | Where | Note |
|---|---|---|
| `List.take` | `gate/QuoteCache.lean` (`Memo.quote`, supplied) | the learner's proof never names it: `grind` handles membership in a `take` |
| `abbrev` | `gate/QuoteCache.lean` (`Memo.Inv`), `gate/twin/SortedSet.lean` (`UserIds`, `SortedSet.Inv`), `exercises/mx-run-length-log` (`Rle`), all supplied | the learner keeps them; no learner region needs the keyword |
| `deriving Inhabited` | `review/CachedStore.lean` (`CachedStore`, so that the vacuity guard's constant probe `default` elaborates) | as the 25-05 row above |
| `@[implemented_by]` | `ai/1-implemented-by-swap/output/Checksum.lean.txt` (fixture) and `solutions/…/ai/1-implemented-by-swap/residue/SwapEvidence.lean` (maintainer evidence) | the 25-04 row |
| `List.find?`, `List.head?`, `Option.getD`, `Option.map`, `List.filter`, `List.any` | hand-mutant blocks under `solutions/…/gate/mutants/` and `solutions/…/gate/twin/mutants/` (protected, never shown) | none needed |

Refused by the 25-05 policy in spikes and in the recorded attacks, so the references and the hints avoid them; a learner meets them only as a refusal: `List.Pairwise.cons` as a term (the reference builds the cons with `constructor`; `cases h with | cons hz hzs` on a `List.Pairwise` hypothesis is accepted), `List.pairwise_cons` and `decide_eq_true_eq` (twin attack C6), `List.mem_of_mem_take` (gate attack C6), `List.take` in a learner's `simp only` list, `List.all` in a learner definition, `match … with` as a tactic, `cases h : e` (40-02, gate attack C5), `generalize` (40-03, twin attack C5), and the symbol `∉` ("is not part of the course yet (construct `∉`)", seen in the first version of twin attack C2; the shipped attack writes `¬ (… ∈ …)`). Request for the integrator: `∉` has no row on the software path, although `∈` (06-01) and `¬` (05-03) do; a reading row ("`a ∉ s` is `¬ (a ∈ s)`, typed `\notin`") next to `∈` would let learners write it.

## Fixer round 1: re-raised with the integrator (2026-12-02)

Status of this file raised: **blocking for §16.2 of chapter 25.** Every lesson of the chapter still has `constructs: []`, and no 25-xx row exists in `generated/schedule.constructs.json`, so §3.7 rules 5 and 6 and §16.2 pass only because nothing is listed. The chapter stays "not done" in `AUDIT-LOG/25.md` until the rows below land.

| Row | Lesson | Blocking for | Evidence | Workaround shipped |
|---|---|---|---|---|
| `doFor`, `doForDecl`, `doReassign`, `letIdDeclNoBinders` (`DECISIONS/open-20-requests.md` §2) | 20-01 | **25-05-ex2**: the loop version of the compaction, written in the style the lesson shows for `Imp`, is refused ("construct `doFor`", `doReassign`) | 25-05 builder's run above; re-run in fixer round 1 | README step 2 says plainly that the loops and `!=` are refused here and shows the shape of a `foldl` replacement; hint 3 points to the list version |
| `!=` | 20-01 or 25-05 | 25-05-ex2 | `./prove --root <copy> check 25-05-ex2` with `o.1 != e.1`: "`o.1 != e.1` is not part of the course yet … (construct `!=`)" | README: write `!(a = b)` (passes; `!(a == b)` on strings is refused by the vocabulary through `Std.PreorderPackage.toBEq`) |
| `∉` (notation, read "is not in", typed `\notin`) | 25-03 (reading) or earlier | **25-03-ex3** (a learner helper about kept keys) | the lesson teaches it; the policy refuses it in learner code | 25-03 REASON and the 25-03-ex3 README: "the Infoview prints `k ∉ seen` as `¬k ∈ seen`; write `¬ k ∈ seen` in your own code" |
| `List.take` (reading row) | 25-05 or earlier | **25-gate** (helpers about the supplied `.take 4`) | check 12 refuses a helper that names `List.take` | gate README says helpers may not name `List.take` and shows the membership route; gate hint 2 has a one-line example |
| leading-dot constructor patterns (`.put k v`) | 25-01 | none (examples only) | see "Lesson builder 25-01" above | none needed |

Names added by fixer round 1 outside learner regions (rule 5): `examples/RingBuffer.lean` and `demos/RingTrials.lean` (`agree_all`, `pop_cases`, `push_cap`, `pop_cap`) use `rcases`, `Option.map`, `beq_self_eq_true` and `Bool.true_and` in `simp only`; `examples/LogStoreSquare.lean` (`get_run`, `view_delete_pair`) uses nothing new; `exercises/01-ex1-the-tombstone-square` supplies `LogStore.modify` and `Model.modify` (a `match` on an `Option`, spine row); `exercises/04-ex2-audit-three-swaps` supplies `firstNFast`, which uses `List.take` outside the gaps (the `List.take` row above).

**Restore steps when the rows land.** Fill each lesson's `constructs` and the matching lists in `chapter.json`; switch the code spans of registered names to `{{name …}}` (25-02: `List.range_succ`, `Option.map`; 25-03: `List.take` if used; 25-04: `List.foldl`, `max`); delete `search = true` from `exercises/04-ex2-audit-three-swaps/check.toml`; rerun the loop version of 25-05-ex2 and remove README step 2's restriction; remove the `∉` advice from 25-03 and 25-03-ex3; remove the `List.take` sentence from the gate README; rerun `./prove check chapters/25-refinement` and every `--reference`; append "Chapter applied" here.

## Integrator, branch fixes (2026-12-02)

Resolved. Rows at 25-02 (`Array.replicate`, `Array.set!`, `List.range_succ_eq_map`, `Option.map`, `Nat.mod_eq_of_lt`, `Nat.mod_eq_sub_mod`, `inferInstance`), 25-04 (`@[implemented_by]`, `@[csimp]` as `attr-implemented_by`/`attr-csimp`, `List.dropLast`, `List.length_eq_lengthTR`, `List.map_eq_mapTR`, `List.head?`) and 25-05 (`List.filter`, `s!`); `List.range`, `List.range_succ`, `List.foldl` (20-05), `String.splitOn`, `max` (20-04) and `List.take` (24-01) come from earlier rows; `∉` at 06-01. Restore applied: `search = true` deleted from 25-04-ex2 and 25-ai1; the `List.take` sentence is gone from the gate README and hint; the `∉` advice from 25-03 and 25-03-ex3; `{{name …}}` at first mentions. The loop version of 25-05-ex2 (`let mut`, `for`, `!(kept.any (fun o => o.1 = e.1))`) passes on a scratch copy (`!=` on strings is still refused, by the vocabulary, as the README says). `./prove check chapters/25-refinement --reference`: "42 passed, 9 as expected, 0 not met". Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

Engine part: `doFor`, `doForDecl`, `doReassign`, `letIdDeclNoBinders` registered at 20-01. Verified on a scratch copy: the loop version of 25-05-ex2 passes ("constructs within the 25-05 policy"). Applied: README step 2 offers loops or list functions (`!=` still refused), hint 3 names the loop order.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Engine part done. No engine item open.
