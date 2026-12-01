<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Skill checks the grader cannot make yet

Status: resolved 2026-12-01 by the engine owner (below). Recorded 2026-11-30 by the chapter 04 fixer (round 1); round 2 note below. Every item has a workaround, and the READMEs say what is honour-system. Merges `DECISIONS/open-04-integrator-requests.md` §4 (graded read-the-state picks).

## Evidence

1. **`tactics_deny` filters tactic entries only.** `tools/Grade/Policy.lean`, `tacticProblem` (about line 110): the deny list is applied to `inp.tactics.entries`; construct entries (`Lean.Parser.Term.anonymousCtor`, `Lean.Parser.Term.byTactic`) never pass through it. So no `check.toml` can refuse `⟨…⟩` or a `by` block.
2. **One-line terms pass every structural GAP.** On a scratch copy (`./prove --root .prove-out/fix04/scratch check --gate 04`), after the round-1 restructuring (first move supplied outside each GAP), the learner file with these bodies passes "goal met: pass … tactics within the 04-06 policy":
   - g1 (inside the supplied second bullet of `merge_and_sign`): `exact ⟨mergeRule hTests hReview, hTests⟩`
   - g2 (after the supplied `intro hTests hReview hStaged`): `exact deployRule (mergeRule hTests hReview) hStaged`
   - g3 (after the supplied `have hMerge`): `exact announceRule hMerge (deployRule hMerge hStaged)` (no `hDeploy`)
   - g4 (`merge_term`, "a term with no `by`"): `by exact ⟨mergeRule hTests hReview, hSigned⟩`
   Before the restructuring, a chapter-03 term (`fun hT hR hS => …`, `⟨hSigned, …⟩`) passed g1 and g2 as well; AUDIT-LOG/04.md (gate entry) records `exact ⟨hSigned, mergeRule hTests hReview, hTests⟩` passing.
3. **Exercises with the same hole.** `04-02-ex1`, `04-02-ex2` (g2), `04-02-ex2m` (g2) and `04-02-st` pass with `exact ⟨…⟩`, so `constructor` and `·` are never forced; `04-05-ex1`, `04-05-ex2` (g2), `04-05-ex2m`, `04-05-ex3` ask for a term and pass with a script; `04-04-ex2` g4 passes without `have`.
4. **Citing a worked theorem.** Before round 1, `04-05-ex1`'s graded `may_comment` could be closed by `may_comment_script invited member canView verified canComment inviteRule viewRule commentRule hInvited hVerified`, a term with no `by`; the same held for `release_ok_script` (04-05-ex3), `signed_and_verified` (04-02-ex1), `dvd_chain` (04-04-ex1) and `signed_user` (04-01-ex1). Round 1 turned those worked proofs into `example`s, which cannot be cited, but nothing stops a learner `helpers` region or a lemma in a later file from playing the same part.
5. **Read-the-state picks.** The step a learner names in a read-the-state item (`04-0N-st`, gate `deploy_now`/`announce_now`) and the cause note of `04-06-ex2`/`ex2m` go into `NOTES.md` and are self-graded against `HINTS.md`.

## What the chapter does now

- Gate and twin: the first structural move of g1, g2 and g3 is supplied outside the GAP (`constructor` and the first bullet; `intro … ` with all names; the first `have`), so a chapter-03 `fun` term or a single top-level pair cannot fill them. The READMEs say which parts are honour-system.
- Exercises: `constructor` (and the outer bullets where they fit) is supplied outside the GAP in 04-02-ex1 and 04-02-st; READMEs of 04-02, 04-04-ex2 and 04-05 items say plainly that the moves and the mode are advice or a self-check.
- Worked proofs that a GAP could cite are `example`s and are no longer `locked`.
- Reading terms is assessed by commit 04-05-b ("which line of the script wrote `viewRule (…)`?").

## Request

1. **Construct deny**, at item level and per theorem: `constructs_deny = ["anonymous-ctor", "by"]` and `constructs_deny_by_name = { merge_and_sign = ["anonymous-ctor"] }`, applied in check 12 to construct nodes as `tactics_deny` is to tactic nodes.
2. **`tactics_require`** per theorem: `tactics_require = { merge_and_sign = ["constructor"], deploy_backward = ["apply"], announce_forward = ["have"] }`, failing when the learner region of that theorem has no node of that kind (04-02-ex1/ex2/ex2m/st: `constructor`; 04-03 items: `intro`, `apply`; 04-04-ex2: `have`, `suffices`, `show`).
3. **`have_names`**: `have_names = { announce_forward = ["hMerge", "hDeploy"] }`, read from the InfoTree, so a gate that supplies helper names can grade them (stage I gates 03–07 supply helper names, AUTHORING §3.3).
4. **`term_only`**: `term_only = ["merge_term", "dvd_term"]` and the 04-05 items, failing when the learner region of that theorem contains a `by` node.
5. **Forbid a dependency on a named local declaration**: `forbid_local = { member_and_verified = ["signed_and_verified"] }`, checked on the proof term's constants (the worker already records `WConstant.inFile`).
6. **Graded name-the-step answers** (merged with `open-04-integrator-requests.md` §4): a protected answer file per read-the-state item (for example `ANSWER.toml` with the anchor of the step that lost the goal), compared with a learner `NOTES.md` field or a `./prove answer <ID> <anchor>` command. Applies to `04-0N-st`, gate 04 and its twin, and the cause notes of `04-06-ex2`/`ex2m`.

When any of these lands, chapter 04 applies it: add the keys to the `check.toml` files listed under Evidence, drop the honour-system sentences from the READMEs, and append "Chapter applied" here.

## Round 2 (2026-11-30, chapter 04 fixer)

**What the chapter does now.** Scaffolding blocks the one-liner where it is cheap. Gate `merge_and_sign` supplies the inner `constructor` and two bullets, one GAP each (g1 `canMerge`, g2 `testsPass`); `announce_forward` supplies `have hDeploy : canDeploy := by` with the body as GAP g4 and the last step as g5. The twin does the same in `refl_and_links` (g1, g2) and `dvd_forward` (supplied `constructor`, g4, g5). Exercises 04-02-st, 04-02-ex2 and 04-02-ex2m supply the inner `constructor` and bullets, one GAP per part. GAP ids of both gates are renumbered g1–g8. Mutants rebuilt on the new layout; each fails for its stated reason and the references pass (AUDIT-LOG/04.md, round 2).

**Still passing, on a scratch copy** (`./prove --root .prove-out/fix04r2/scratch check --gate 04`): `deploy_backward` g3 `exact deployRule (mergeRule hTests hReview) hStaged`, and `announce_forward` g5 `exact announceRule hMerge (deployRule hMerge hStaged)` (rebuilds the fact instead of using `hDeploy`) → "goal met: pass". `deploy_now` and `merge_term` as in round 1. These stay on the learner's honour (gate README) until the requests above (`tactics_require`, construct deny, `term_only`, a used-name check for `have`) land.

## Resolution (engine owner, 2026-12-01)

Every request is implemented in check 12 (`tools/Grade/Policy.lean`, `skillProblems`), on the learner's regions only, with selftest rows 181 to 189, 191 and 192:

1. `constructs_deny = ["anonymous-ctor", "by"]` and `constructs_deny_by_name = { merge_and_sign = ["anonymous-ctor"] }`: construct ids (or raw syntax kinds), "`⟨hq, hp⟩` (`anonymous-ctor`) is not allowed in this exercise".
2. `tactics_require = { merge_and_sign = ["constructor"] }`: "`merge_and_sign` must use `constructor` in your part of its proof". An occurrence inside `try`, `first`, `repeat`, `any_goals`, `all_goals`, `<|>` or `iterate` does not count (it may never run).
3. `names_used = { announce_forward = ["hDeploy"] }`: each name must occur in the learner's part of that theorem (comments excluded). This also covers `have_names`: a `have` the learner writes is graded by using its name. A dead use (`have _ := hDeploy`) still passes; say so where it matters.
4. `term_only = ["merge_term"]`: no `by` and no tactic in the learner's part.
5. `forbid_local = { member_and_verified = ["signed_and_verified"] }`: the theorem may not cite the declaration, directly or through a learner helper (the citations are followed through the learner's own declarations).
6. Graded answers: a protected `solutions/<item>/ANSWERS.toml` (`[q] answer = "s3"` or a list of accepted answers, optional `lesson`) and the learner's `ANSWERS.toml` (`[q] answer = ""`), graded with the item like `VERDICTS.toml`; answers are compared after trimming and collapsing spaces; a wrong answer names the question and its lesson, never the answer.

Also new: `one_tactic = ["goal3"]` (the learner's part is exactly one tactic; gate 10's "pick the tactic whose territory fits"). Every name in these tables must be in `locked` or `kills`. The keys extend AUTHORING §7.8's table; `DECISIONS/open-engine-06-12.md` asks the owner to add them there.
