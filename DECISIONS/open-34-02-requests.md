<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34-02 Requests from lesson 34-02 (Big operators)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1 is **BLOCKING FOR CHAPTER RELEASE** (fixer round 1, 2026-12-02; see below); §2 is not blocking. Recorded 2026-12-02 by the 34-02 lesson builder. Each section has the evidence, what the lesson does now, and the request.

## 1. The `∑ x ∈ s, f x` binder is refused in learner regions (engine owner, registry): BLOCKING FOR CHAPTER RELEASE

**Fixer round 1 (2026-12-02).** Re-marked from "not blocking" to blocking for the chapter's release. The chapter's references pass with the workaround, so the definition of done (§16.2) is met item by item; but 34-02 teaches the `∑` notation as the way to write a sum, and from then on every learner who writes it in a definition, a helper statement or a `have` is refused. Reviewers read the refusal as a broken tool. The chapter should not ship to learners until this lands. `generated/` has no row that covers the binder (`grep -c bigOpBinder generated/*.json` finds none).

**Policy-message request (engine owner), until the row lands.** When check 12 refuses a `BigOperators.bigOpBinder` or `bigOpBinders` node, print a message that names the way round in learner terms instead of the binder text and the construct id: "the `∑` notation is accepted in locked text only for now; write `(Finset.range n).sum f`" (and `.prod` for `∏`). Today's message, "`i ∈ Finset.range n` is not part of the course yet … (construct `bigOpBinders`)", quotes a fragment the learner did not think of as a construct.

**What the learner sees now (fixer round 1).** The five READMEs that apologised for the check in engine terms (34-02-ex2 step 1, 34-02-ex3, 34-04-ex2 step 2, `gate/README.md`, `ai/1-off-by-one-range/README.md`) now carry one line: "Write the sum as `(Finset.range n).sum f`; it is the same sum as `∑ i ∈ Finset.range n, f i` (34-02 shows the two forms side by side)." 34-02 REASON shows the two spellings once, with `rfl` proving them equal (`demos/BigOperatorCards.lean`, `same_sum`). The restore step below also deletes those lines.

**Evidence.** The construct row `∑ x ∈ s, f x` (`big-sum`, kind `BigOperators.bigsum`) is introduced at 34-02 in `generated/constructs.math.json`. A learner definition that writes it is still refused by check 12, because the binder is its own syntax node:

- `./prove check 34-02-ex2 --reference` with `def SumsTo (f g : ℕ → ℕ) : Prop := ∀ n, ∑ i ∈ Finset.range n, f i = g n` → "policy: `i ∈ Finset.range n` is not part of the course yet, so it cannot be used here (construct `bigOpBinders`)".
- The same in a helper statement of 34-02-ex3 (`theorem two_mul_sum (n : ℕ) : 2 * ∑ i ∈ Finset.range (n + 1), i = n * (n + 1)`) → "… (construct `bigOpBinder`)".

**What the lesson does now.** Learner-written statements use the function form `(Finset.range n).sum f`, which Lean elaborates to the same term and prints back as `∑ x ∈ Finset.range n, f x` (`demos/BigOperatorCards.lean` pins the print). The READMEs of 34-02-ex2 and 34-02-ex3 tell the learner to write that form and say that the checker accepts only it in a statement they write. Locked statements and supplied text keep the `∑` notation (not policed).

**Request.** Treat `BigOperators.bigOpBinders` and `BigOperators.bigOpBinder` (and the `∏` equivalents) as sub-nodes of the `big-sum` / `big-prod` entries, or as structural kinds, so the row covers the notation as written. **Restore step:** change the reference of 34-02-ex2 (`SumsTo`) and 34-02-ex3 (`two_mul_sum`) to the `∑` form, delete the "function form" sentences from both READMEs and from HINTS 34-02-ex3 hint 3, rerun `./prove check 34-02 --reference` and `./prove dev vacuity 34-02-ex2`.

## 2. A `-- GAP` marker on the only line of a region gives a confusing verdict (engine owner)

**Evidence.** Scratch copy, 34-02-ex2 with the solution as the learner file and the one-line answer of region `g5` (`at_zero`) left as `rw [← h 0, Finset.sum_range_zero] -- GAP`: `./prove --root <copy> check 34-02-ex2` → "starter state not as expected: expected sorry, got pass". With the marker on a line of a multi-line region (`g4`) the verdict is the expected "goal not met: your answers are in, but GAP markers are left … g4 still has its GAP marker". The same file elaborates with no error in both runs.

**What the lesson does now.** Nothing; every region of 34-02-ex2 works as intended once the marker is deleted.

**Request.** Report the marker finding whenever a region's text differs from the starter, also when the region has a single line.

## 3. Figure I3401 revisit waits for 34-01 (lesson builder 34-01, integrator): resolved

**Evidence.** `node site/build.mjs` → "figure I3401 has no file math/chapters/34-combinatorics/figures/I3401-<slug>.svg". The figure is drawn by the 34-01 builder (its first placement).

**What the lesson does now.** The directive is left out; the sentence at the insertion point names the fact in words and links {{lesson 34-01}}. Front matter and `chapter.json` still list I3401.

**Request (insertion point).** In `math/chapters/34-combinatorics/lessons/02-big-operators.md`, REASON, "Reading a big operator", replace the sentence that starts "The product multiplies 1, 2, 3 and 4. Every sum over `Finset.range n` adds" by:

```text
The product multiplies 1, 2, 3 and 4. Every sum over `Finset.range n` adds `f 0` up to `f (n − 1)`, never `f n`:

:::figure I3401 caption="What you're looking at: the numbers below n on a line, with Finset.range n marked: it starts at 0 and stops one short of n, so a sum over it ends with f (n − 1)." misread="`Finset.range n` runs from 1 to n"
```

(adjust the caption to what the drawn figure shows).

**Chapter applied** (2026-12-02): 34-01 drew `figures/I3401-range-stops-before-n.svg`; the directive is in the lesson, with a caption fitted to that drawing.

## 4. Gate law G1 is proved outside chapter 34 (integrator, gate builder)

**Evidence.** Gate law G1 (the sum of the first n odd numbers is n ^ 2) is proved in `math/chapters/08-induction/live/SumFormulasRing.lean` (`odd_squares`) and is the 08-02 Stretch (`chapters/08-induction/exercises/02-ex3-odd-squares/`). Chapter 34's lessons do not prove it.

**Request.** The gate builder of 34 decides whether G1 stays a gate law, given that the spine already proves it (a learner may have it in their own files), or marks those files `-- @gate-leak-ok`. Recorded here so the decision is made once.

## Integrator, branch fixes (2026-12-02)

§4: see `open-34-gate-requests.md` (integrator): `odd_squares` is marked `-- @gate-leak-ok`.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved: `bigOpBinder`/`bigOpBinders` (and `extBinder`/`extBinders`) inside the notation that holds them are judged with that notation, so the `∑` row covers `∑ i ∈ Finset.range n, f i` as written (selftest row 274). The chapter restore (∑ form in 34-02-ex2, 34-02-ex3, 34-04 and Gate 34; 34-05-ex2 as a kills item) is the chapter's.
- §2: resolved (open-21-02-one-line-marker).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §2 done. No engine item open.
