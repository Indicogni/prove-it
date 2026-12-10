<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34 Gate, review, AI items and Mixed item: engine and integrator requests

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1 is **BLOCKING FOR CHAPTER RELEASE** (fixer round 1, 2026-12-02: every reference
passes with the workaround, so the definition of done holds item by item, but learners who write the
notation 34-02 taught are refused; the chapter should not ship until it lands); §2 to §5 are not
blocking. Recorded 2026-12-02 by the chapter 34 gate builder.

## 1. `∑` and `∏` in a learner line are refused (construct `bigOpBinder`): BLOCKING FOR CHAPTER RELEASE

Same request as `open-34-02-requests.md` §1, which also holds the policy-message request ("the `∑`
notation is accepted in locked text only for now; write `(Finset.range n).sum f`") and the one
README line that replaced the engine-terms paragraphs in fixer round 1.

**Evidence.** `./prove check --gate 34 --reference` with a reference proof that states a sum in a
`have` (`have h2 : ∑ k ∈ Finset.range (m + 1), m.choose (k + 1) + 1 = 2 ^ m := by …`) failed:

```
policy: `k ∈ Finset.range (m + 1)` is not part of the course yet, so it cannot be used here (construct `bigOpBinder`) (line 53, CountingGate.row_sum)
policy: `v` is not part of the course yet, so it cannot be used here (construct `bigOpBinder`) (line 147, CountingGate.odd_degree_even)
```

The second line came from `have hcongr : ∑ v, (if Odd (G.degree v) then 1 else 0) = …`. The same
refusal hit the fixed definition of AI item 34-ai1 (`def triangle (n : ℕ) : ℕ := ∑ i ∈ Finset.range (n + 1), i`
in the statement gap `s1`): "`i ∈ Finset.range (n + 1)` is not part of the course yet … (construct
`bigOpBinder`)". The construct row for 34-02 exists (`generated/constructs.math.json`, id `big-sum`,
kind `BigOperators.bigsum`), but the binder inside the notation is its own syntax node,
`BigOperators.bigOpBinder` (and the `∑ x, f x` form without `∈`), which no row or structural kind
covers. So any learner who writes `∑` in a proof or a definition from 34-02 on is refused, although the
lesson introduced the notation.

**What the chapter does now.** No learner region of the gate, twin, review, AI items or Mixed item
writes `∑`: the gate's part 2 rewrites with named lemmas and `rw … at ih` instead of stating a sum;
part 4 states a per-vertex fact (`have hv : ∀ v, … = …`) and uses `simp only [hv]` under the binder;
34-ai1's definitions (the assistant's and the fix) are written `(Finset.range n).sum (fun i => i)`.
The gate README tells the learner about the refusal and the two ways round it; 34-ai1's README says to
write the `Finset.sum` form.

**Request (engine owner, registry).** Treat `BigOperators.bigOpBinder` (and `bigOpBinders`, the
binder list) as structural parts of the `big-sum` and `big-prod` constructs, introduced with them at
34-02, the way other notations' sub-nodes are handled in `generated/structural-kinds.json`.

**Restore step, once it lands.** (a) 34-ai1: write the assistant's definition and the fix with `∑`
in `TriangleContract.lean` (starter and solution), `output/Triangle.lean.txt`, `ANSWER.md`, hint 3,
and delete the README sentence "Write your own sums the same way, …"; (b) delete the line "If a line
of yours states a sum, …" from `gate/README.md` and the words "and how to write a sum in a line of
your own" from `gate/twin/README.md`;
(c) optionally restore the gate's part 2 reference to the clearer `have h2 : ∑ … + 1 = 2 ^ m`
version; (d) rerun the four `--reference` checks and append "Chapter applied" here.

## 2. `rwa [rules]` without `at` is refused as unknown

**Evidence.** The same reference run, with `(by rwa [Finset.card_range])` as the size argument of
the pigeonhole lemma in `holds_family`:

```
policy: `rwa [Finset.card_range]` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 110, CountingGate.holds_family)
```

`tools/registry/tactics.core.json` registers `rwa` with kind `Lean.Parser.Tactic.rwaAt`; the form
without a location seems to parse to a kind that matches no entry. `rwa` is introduced in 07-03 and is
on every math path, and the lead's brief for chapter 34 lists it as available.

**What the chapter does now.** The references write `(by rw [Finset.card_range]; exact hs)`.

**Request (engine owner).** Register the location-free form of `rwa` under the same key (see also
`DECISIONS/open-07-registry-rwa.md` for its meaning row).

## 3. Gate attacks under `math/` are not run by CI

**Evidence.** `scripts/ci/gate-attacks.mjs` walks `solutions/chapters/*/gate/{mutants,cheats}` and
`solutions/chapters/*/gate/twin/…` only, not `math/solutions/chapters/…`. Gate 34's twelve hand
mutants (six for the gate, six for the twin) were run by hand on a scratch copy; each was refused for
its stated reason (AUDIT-LOG/34.md, gate entry). Chapter 32's gate has the same gap.

**Request (CI owner).** Add `math/solutions/chapters/NN-*/gate[/twin]/{mutants,cheats}` with the
targets `math/chapters/NN-*/gate[/twin]` to the walk.

## 4. `revealed_by` for 34-ai2 (integrator)

`chapter.json` lists 34-ai2 without `revealed_by`. Its README says `revealed_by: statement-lock`: the
evidence the task asks for is `./prove ai-check --against contract/CONTRACT.lean`, whose statement
lock reports the match, plus the axiom list and a kill. Request: add `"revealed_by":
"statement-lock"` to the 34-ai2 entry, or tell the gate builder which value to use instead.

## 5. Review 34 repeats review 10's flaw kind

Review 34's one flaw is `native_decide` where `decide` stops at the recursion limit, as in review 10
(`chapters/10-automation/review/`), on the lead's brief (it ties to M45 in 34-05). The fix differs:
review 10 proves a bound for every value instead of enumerating; review 34 finds the general library
law (`Nat.sum_range_choose`) the closed statement is one row of. If the integrator wants every review
to have a different flaw kind, the brief's fallback (a pigeonhole statement with its size hypothesis
reversed, vacuous) is ready to build. Not blocking.

## Integrator (2026-12-02)

- §4 applied: `"revealed_by": "statement-lock"` added to the 34-ai2 entry of `chapter.json`, matching its README.
- open-34-02 §4 (gate law G1 also proved elsewhere): G1 stays. CURRICULUM fixes Gate 34's first law, and chapter 08's Stretch proves a different statement (a recursive `sumOdd`, `sumOdd n = n * n`). The exact statement does appear as `odd_squares` in `math/chapters/08-induction/live/SumFormulasRing.lean`, a file outside this chapter; marking it `-- @gate-leak-ok` or rewording it is for the chapter 08 owner or the course integrator. Recorded, not changed.
- §1, §2, §3, §5: open, unchanged.

## Integrator, branch fixes (2026-12-02)

§3: the CI `math` job runs the Gate 34 attacks. §5: `odd_squares` in `math/chapters/08-induction/live/SumFormulasRing.lean` is marked `-- @gate-leak-ok` (an ungraded live link of chapter 08); review 34 keeps its flaw kind (the fix differs from review 10's, and the fallback is not needed).

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved with open-34-02-requests.md §1. §2: `rwa [rules]` without `at` (kind `Lean.Parser.Tactic.rwa`) is registered under the `rwa` key (entry `rwa-goal`).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §2 done. No engine item open.
