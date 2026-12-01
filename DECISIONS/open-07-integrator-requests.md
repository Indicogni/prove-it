<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 Integrator requests from the chapter 07 lead

Status: open question (integrator). §1 is **blocking** for free-form `calc` in learner regions (07-05 Stretch); the chapter ships the workaround below until it lands. Recorded 2026-12-01 by the chapter 07 lead. Evidence comes from a policy spike: candidate reference solutions graded with `./prove --root <scratch copy> check <ID> --reference` against the current registries and `site/paths.json`.

## 1. `+` and `*` written in a learner region (blocking for a blank `calc`)

**Evidence.** A spike item at lesson 07-02 with `rw [Nat.add_comm (b + a) c]` in a GAP prints "policy: `b + a` is not part of the course yet, so it cannot be used here (construct `«term_+_»`)". A `calc` written in a GAP is refused on every link (`a + b + c`, `c + (b + a)`, …). The same gap is `DECISIONS/open-03-plus-construct.md` (chapter 03) and the first row of `DECISIONS/open-05-integrator-requests.md` §1.

**What the chapter does now.** Every line that contains `+` or `*` is course text outside the GAPs: `calc` skeletons supply every link's terms and leave only each link's reason (`by rw [...]`) as a GAP, which also matches stage I of the fade (AUTHORING §3.3: "complete a skeleton"); `change` and `show` lines are supplied; hints steer lemma arguments to variables (`Nat.add_comm a b`) or `_`. The Stretch asks for a whole `calc` only after this request lands (its brief has the fallback). Round 2 (2026-12-01): the CHOICE of a middle term is graded meanwhile by two planning questions in `07-05-ex3/ANSWERS.toml` (pick the false candidate middle line; write the left side after `rw [Nat.mul_add]`), whose answers may contain `+` and `*`. The full blank-`calc` version of `07-05-ex3`, where the learner writes every link term, stays the target once this request lands.

**Request.** Construct rows for `«term_+_»` and `«term_*_»` (and the order tokens `≤`, `<`) at chapter 01, as open-03 asks.

## 2. `rfl` as a term

**Evidence.** The spike's `⟨0, rfl⟩` for `d ∣ 0` at 07-05 prints "`rfl` is not introduced in the course yet". The tactic `rfl` is registered (01-05); the constant `rfl`, which the term `:= rfl` resolves to, is not.

**What the chapter does now.** Learner regions write `by rfl`, `exists 0`, or the tactic `rfl`; worked examples outside GAPs may use the term.

**Request.** A construct row for the constant `rfl` at 01-05 (01-00 on the math fast lane), where `example : double 3 = 6 := rfl` is taught.

## 3. Library constants (proposals in `chapters/07-equality/chapter.json`)

**Blocking** for §16.2 ("`--reference` passes" on 14 of the chapter's 25 graded items; the list is in `AUDIT-LOG/07.md`, round-1 fixer entry). Each constant has a `#check` card pinned in `chapters/07-equality/demos/PrintEquality.lean`, in the section of the lesson that shows it. All are core, with no Mathlib import, and none counts toward the six-construct budget (§3.7 rule 1).

**Still blocking at review round 2 (2026-12-01).** `grep -c '"Nat.mul_one"' generated/constructs.core.json` prints 0: none of the rows below has landed, so in the repository check 12 still refuses the honest reference of 14 of the 25 graded items, and the chapter cannot meet §16.2. The chapter does not edit `generated/` or `tools/`. Round 2 adds `Nat.mul_zero` and `Nat.zero_mul` at 07-02 (the naming table's `zero` row implies them, their cards are now in `PrintEquality.lean` and in the 07-02 card block, and the natural rewrite repair of `07-review` is `rw [Nat.zero_mul]` or `rw [Nat.mul_comm, Nat.mul_zero]`). `List.map` (07-04) and `List.length` (07-05, unless 02-02 lands first) are on the list. On a scratch copy whose `generated/constructs.core.json` adds the rows of this table (`Nat.add` at 07-01; the ten 07-02 constants; `List.map` at 07-04; `Nat.add_mul`, `List.append_nil`, `List.append_assoc`, `List.length_append` and `List.length` at 07-05; each `introducedBy` `*`, `counts: false`), all 25 references print "goal met" (round-2 entry in `AUDIT-LOG/07.md`).

Revised by the round-1 fixer (2026-12-01): the 07-02 list was trimmed so that 07-02 shows only the cards its examples and exercises use; the others moved to the lesson that first uses them, or out of the schedule.

| Lesson | Constants | Why |
|---|---|---|
| 07-01 | `Nat.add` | named in prose where `Nat.add.eq_def` and `#print Nat.add` are read |
| 07-02 | `Nat.add_assoc`, `Nat.mul_comm`, `Nat.mul_assoc`, `Nat.mul_one`, `Nat.one_mul`, `Nat.mul_zero`, `Nat.zero_mul`, `Nat.mul_add`, `Nat.two_mul`, `Eq.subst` | the naming-convention lesson and its exercises (07-02-ex2: `Nat.mul_one`, `Nat.add_assoc`; 07-02-ex2m: `Nat.mul_comm`, `Nat.mul_assoc`; 07-02-st: `Nat.one_mul`; `07-review`'s rewrite repair: `Nat.zero_mul`, `Nat.mul_zero`, added in round 2); `Nat.two_mul` for 07-04 and Gate 07 B1 on every path; `Eq.subst` states Leibniz's law (the deeper fold of "Equality as a value"). It is not the constant behind `▸`: `▸` elaborates to `Eq.rec` (pinned by `#print` with `pp.notation false` in `demos/DaggerFixes.lean`), the rule `Eq.subst` is also built on |
| 07-03 | `▸` (registry row `Lean.Parser.Term.subst`) | **move** the existing row from 07-02 to 07-03: `▸` is now taught in 07-03 ("Two ways out", with a worked state and the `Eq.rec` print). Consequence: `▸` is not available on the Essentials path (07-03 is core); no Essentials item uses it |
| 07-04 | `List.map` | the third fence (`xs.map (fun x => …)`), 07-04-ex2 and the price map; without a row an honest `congrArg (fun f => List.map f prices) hf` repair is refused |
| 07-05 | `Nat.add_mul`, `List.append_nil`, `List.append_assoc`, `List.length_append` | `square_of_sum`, 07-05 exercises and Gate 07 (`Nat.add_mul`); the gate twin's list identities, with one worked use in 07-05 REASON (`demos/JoinLengths.lean`) |
| 02-02 or 07-05 | `List.length` | `.length` in the gate twin's statements and `demos/JoinLengths.lean`. `DECISIONS/open-12-requests.md` already asks for a row at 02-02; if that lands, chapter 07 needs nothing more. Otherwise a row at 07-05 (card in `PrintEquality.lean`, 07-05 section) |

**Rows to drop or leave unscheduled.** `Nat.succ_eq_add_one`, `_left`, `_right` and `succ` have registry rows at 07-02, but 07-02 no longer lists them (their cards and the `_left`/`_right` naming row moved to `CONCEPTS.md`, "More from the lesson"), so `split-check` reports them as differences. `Nat.add_left_cancel`, `Nat.add_right_cancel` and `List.nil_append` are no longer proposed. Chapter 10 depends on `List.append_nil`, `Nat.add_mul` and `List.length_append` (`DECISIONS/open-10-integrator-requests.md`); they are now at 07-05, which every path through chapter 10 includes.

### Restore when the rows land

Rerun `./prove check <ID> --reference` on all 25 graded items and `node scripts/ci/split-check.mjs`, record the verdicts in `AUDIT-LOG/07.md`, then turn these prose code spans (outside Lean fences) into `{{name …}}`:

| Lesson | Code spans that become `{{name …}}` |
|---|---|
| 07-01 | `Nat.add` (1, "How `+` is defined") |
| 07-02 | `Nat.add_assoc` (LAB and naming table), `Nat.mul_add` (naming table and the sum of multiples), `Nat.mul_one` and `Nat.one_mul` ("The text, not the meaning"), `Nat.one_mul` (the `←` trap), `Nat.mul_zero` (naming table), `Eq.subst` (deeper fold, from-math), `Nat.add` (deeper fold) |
| 07-03 | `Eq.subst` ("Two ways out") |
| 07-04 | `List.map` (four), `Nat.two_mul` (the doubling sequence) |
| 07-05 | `Nat.mul_comm` (three), `Nat.mul_add` (four), `Nat.add_mul` (three), `Nat.add_assoc` (one), `List.append_nil`, `List.append_assoc`, `List.length_append` (one each, "Lists in a chain") |

## 4. The chapter's Mathlib live link

AUTHORING §2.7 asks every spine chapter from 03 to 12 for a `:::from-math` live-link item that touches ℝ or Mathlib, and CURRICULUM.md places it in 07-05: "three Mathlib calculations with `ring` and `linarith` (optional, ungraded)". The math package has no `.lake` on the build machine, as for chapters 03, 04 and 05. **Proposal:** `math/chapters/07-equality/live/RingCalculations.lean` (namespace `RingCalculations`, `import Mathlib`) with:

- `theorem square_of_sum (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring`, the real-number version of 07-05's worked `calc`;
- `theorem next_square (n : ℕ) : (n + 1) ^ 2 = n ^ 2 + 2 * n + 1 := by ring`;
- `theorem mean_between (a b : ℝ) (h : a ≤ b) : a ≤ (a + b) / 2 := by linarith`.

07-05's `:::from-math` fold then carries `{{live 07-equality/live/RingCalculations#square_of_sum}}`. Until the file exists and passes in the math package, the fold names `ring` and `linarith` as Mathlib tactics in words, with no link and no claim about their output.

## 5. `rw … at`, `rwa` and `funext` on the Essentials path

07-03 and 07-04 are core lessons, so on the Essentials path `rw … at`, `rwa` and `funext` are never introduced (the spike's `funext x` at 07-05: "introduced in 07-04, which the essentials path through lesson 07-05 does not include"). Gate 07, 07-05 and the review avoid them. **Request:** confirm that later Essentials lessons (08 to 12) do not need them, or schedule them on the Essentials path.

## Chapter integrator check (2026-12-01)

The rows of §3 are still missing from `generated/constructs.core.json` and `generated/schedule.constructs.json`, and their `@entry` blocks are missing from `tools/registry/core/Constructs.lean`. The chapter integrator does not edit any of these files. So in the repository `./prove check <ID> --reference` fails check 12 on 14 of the chapter's 25 graded items (07-02-ex2, ex2m, st; 07-04-ex1, ex2, ex2m; 07-05-ex1, ex2, ex2m, ex3, st; 07-gate; 07-gate-twin; 07-review), and every finding is "not introduced in the course yet" for a §3 constant. `split-check` reports 07-01, 07-02 and 07-05 as differing from the schedule, as a proposal should. On a scratch copy whose `generated/constructs.core.json` adds the 16 §3 constants (`Nat.add` at 07-01; the thirteen 07-02 constants; `List.append_assoc` and `List.length_append` at 07-05; each with `introducedBy` `*` and `counts: false`), all 25 references print "goal met: pass … tactics within the <lesson> policy", and every answers file prints "goal met: every answer matches the protected answers". §1, §2, §4 and §5 are unchanged.
