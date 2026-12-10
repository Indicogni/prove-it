<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34-01 Requests from lesson 34-01

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking (integrator: §1, §3; chapter 34 lead or integrator: §2, §4). Recorded 2026-12-02 by the lesson builder for 34-01. The lesson ships with the workaround named in each section.

## 1. RECALL ids from chapters 30–33

**Evidence.** The brief suggested `32-01-a`, `30-05-b` or `31-03-a`, and `08-01-a`. No lesson of chapters 30–33 is built yet (`math/chapters/3[0-3]-*/lessons/` does not exist), so their card ids do not exist; `node site/build.mjs` warns "recall card … is not in any built lesson yet" for such an id (seen on 34-05).

**What the lesson does now.** `recall: [12-03-b, 10-02-a, 11-03-b]`, three built cards on every math path before 34-01 (junk values, what `decide` needs, reading a lemma name). The RECALL paragraph names those three lessons.

**Request.** Once 32-01 and 31-03 are built, swap `12-03-b` for `32-01-a` (a `Set` is a predicate, which commit b leans on) and `11-03-b` for `31-03-a` (`norm_num`'s territory, which the lab's last step uses), and rewrite the RECALL paragraph to match.

## 2. Card answers cannot quote facts

**Evidence.** A first draft answered card `34-01-b` with `{{fact 34-combinatorics/demos/FinsetIsData#range5 eval}}` and `{{fact 34-combinatorics/demos/RangeSize#range5Card eval}}`; `node site/build.mjs` reported "facts are not available here" (error) on the CARDS lines.

**What the lesson does now.** The card answer states the members and the size of `Finset.range 5` in words and cites the two lemmas that say so (`Finset.mem_range`, `Finset.card_range`). The same values appear in REASON as generated facts (`FinsetIsData#range5`, `RangeSize#range5Card`).

**Request.** None for the engine; recorded because the brief asked for `{{fact}}`s in this card.

## 3. Library constants named in prose

**Evidence.** Besides the 34-01 constants listed in `open-34-construct-rows.md`, the lesson names in code spans `Set.Finite.toFinset`, `Set.ncard_coe_finset`, `Fintype.card`, `Finset.decidableEq`, `Multiset`, `Set.Infinite.ncard`, `Set.infinite_univ` and `Set.univ`. Each has a `#check` or `#print` card under `#guard_msgs` in `demos/FiniteForms.lean` or `demos/SetNotData.lean`. No exercise requires them.

**Request.** If the integrator registers them, add them to the 34-01 row of `open-34-construct-rows.md`; otherwise they stay code spans, which the restore step there already covers.

## 4. Generated chapter files

`./prove dev gen --check` lists `math/chapters/34-combinatorics/PREDICT.md` and `math/solutions/chapters/34-combinatorics/PREDICT-ANSWERS.md` as stale (every lesson of the chapter adds commits). The lesson builder did not run `./prove dev gen`, because it rewrites course-wide files (`drills/CARDS.md`, `generated/short-urls.json`) that other builders' work also changes. Request: run it once in the integration pass.

## Chapter applied (integrator, 2026-12-02)

- §1: chapters 31 and 32 are built. `recall` is now `[32-01-a, 10-02-a, 31-03-a]` and the RECALL paragraph names the three cards (a `Set` is a wrapped predicate; what `decide` needs; which tool closes which goal). `{{lesson 12-03}}` stays in REASON, where the junk value of `Set.ncard` is explained. `node site/build.mjs`: no warning or error for 34-01.
- §3: no constants registered by the integrator (the schedule is global data); the code spans stay.
- §4: `./prove dev gen` run once in the integration pass (AUDIT-LOG/34.md, integration entry).

## 5. M37 placement: move or duplicate it to 34-03 (integrator; fixer round 1, 2026-12-02)

**Evidence.** Reviewers of round 1 found that no 34-01 commit choice carries M37 ("a lemma that looks the same as your goal will apply"), while the chapter's real M37 moment is 34-03's `rw [Finset.mem_range]` failing on `↑(Finset.range 4)` (`demos/MapsToCoercion.lean`). 34-03 commit a now tests that prediction (choices tagged `M37` and `finset-coe-invisible`). The M37 callout stays in 34-01, cut to its two conclusions, because the placement list for M37 is global data (`site/misconceptions/M37.json`), which the chapter does not own.

**Request.** Add 34-03 to M37's placements (or move it there from 34-01) in `site/misconceptions/M37.json`, and add `{ "id": "M37" }` to the 34-03 `misconceptions` of `math/chapters/34-combinatorics/chapter.json` in the same change. Then a `:::misconception M37 src=math/chapters/34-combinatorics/demos/MapsToCoercion.lean` callout can follow 34-03's reveal a, and the 34-01 callout can go if M37 moves.

## 6. Three engine requests from the round-1 review (engine owner; fixer round 1, 2026-12-02)

Each was reproduced on a scratch copy of the course (`.prove-out/scratch/fix34/course`, deleted after the round). The chapter's workaround is a sentence in the item's README or HINTS.

1. **`show … by` in a term.** The 34-mx reference with `push_cast [Nat.cast_sub (show 1 ≤ n by omega)] at hq` in place of `(by omega : 1 ≤ n)`: "policy: `by omega` is not part of the course yet, so it cannot be used here (construct `byTactic'`) (line 19, AverageOfRange.average_range)". The message blames `by omega`, which the learner used correctly elsewhere; the construct that differs is `show … by`. Request: either allow `show t by tac` wherever `(by tac : t)` is allowed, or name the `show … by` form in the message. Workaround: HINTS 34-mx hint 3 says "write `(by omega : 1 ≤ n)`, not `show 1 ≤ n by omega`".
2. **`∉` has no construct row.** In 34-01-ex2, a learner line `have h0 : n ∉ (∅ : Finset ℕ) := Finset.notMem_empty n` → "policy: `n ∉ (∅ : Finset ℕ)` is not part of the course yet, so it cannot be used here (construct `∉`)". `∈` has its row (32-01). Request: a row for `∉` introduced with `∈`, or a structural kind for it. Workaround: the 34-01-ex2 README and HINTS hint 1 say "write `¬ (x ∈ s)`; the `∉` spelling is not accepted yet".
3. **A definition still holding its GAP `sorry` drowns the report.** With `CoversBelow` left as the starter's `sorry -- GAP` and every proof filled in, `./prove check 34-01-ex2` prints seven Lean errors ("failed to synthesize Decidable sorry", type mismatches) before its last useful line, "s1 still has its GAP marker (fill it next)". The round-1 reviewer also saw four vocabulary errors on `Lean.Name.*` constants in a similar state. Request: skip the vocabulary check on a learner definition that still holds its GAP `sorry`, and print "write `s1` first: the theorems below are about it" at the top of the report when a statement region still has its marker.

## Integrator, branch fixes (2026-12-02)

§1: already applied by the chapter (recall `32-05-b`, `10-02-a`, `31-03-a`). §3: the 34-01 row has the constants of `open-34-construct-rows.md`; the §3 prose names stay code spans. §5: M37 is placed at 34-03 too (revisit); commit a's choice y is `misc=M37`, and a `:::misconception M37 src=…MapsToCoercion.lean` callout follows reveal a; the 34-01 callout stays. §6.2: `∉` has a row with `∈` (06-01, and 32-01 on the math paths); the advice to write `¬ (x ∈ s)` is gone.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §6.1 done (`show T by tac` accepted), §6.2 done (integrator). §6.3 (skip check 11 on a definition still holding its GAP `sorry`, and say "write `s1` first"): **deferred, later**. Reason: wording and noise only; the last line already names the region to fill.
