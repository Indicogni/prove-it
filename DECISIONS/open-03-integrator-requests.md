<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 Integrator requests from the chapter 03 lead

Status: open question (integrator). Recorded 2026-11-30 by the chapter 03 lead. Evidence comes from a policy spike: candidate references for the planned exercises, the review and the gate, graded with `./prove --root <scratch copy> check <ID> --reference` against the current registries and `site/paths.json`. Round 2 (2026-12-01): §1 is blocking; nothing else blocks the chapter.

## 1. Constants the chapter teaches but the registry does not list (BLOCKING)

**Status, 2026-12-01 (chapter 03 fixer, round 2): BLOCKING** for §16.2 (accuracy of learner text): until these rows land, the chapter has to state a course rule ("write `by rfl`, not the term `rfl`") that contradicts its own thesis that `rfl` and `trivial` are proof values. Rows needed:

| Row | Kind | Lesson |
|---|---|---|
| `rfl` (the term, constant `rfl`) | constant | 01-05 (and 01-00) |
| `trivial`, `True.intro` | constants | 03-02 |
| `And.intro` | constant | 03-02 |
| `+` and `*` on numbers (`«term_+_»`, `«term_*_»`) in learner regions | constructs | 01-01 (see `open-03-plus-construct.md`) |
| `by` nested inside a term (`⟨h, by rfl⟩`) | construct | 03-02 (see §8) |

Also needed (engine): when an item's `tactics_deny` lists a tactic, the policy message must say "`<tactic>` is turned off for this item", not "introduced in 23-05" (`open-03-03-decide-deny-message.md`).

**Restore step (when the rows land).** Remove or soften each course-rule note below, then re-run `./prove check chapters/03-statements-are-types` and `node site/build.mjs`:

1. `chapters/03-statements-are-types/lessons/02-a-proof-is-a-value.md`, And fold: "In GAPs, write the bracket form." (delete once `And.intro` is registered).
2. `chapters/03-statements-are-types/exercises/03-ex2-status-table/README.md`: "In a GAP, close a goal like `ok_200` with the tactic: write `by rfl`, not the term `rfl`, and not `exact rfl` either." (delete).
3. `chapters/03-statements-are-types/HINTS.md`: `03-03-ex2 hint 3` ("in a GAP, write the tactic `by rfl`, not the term `rfl`"), `03-review hint 3` ("the course's rule is the tactic, not `exact rfl`"), `03-02-ex3 hint 3` ("do not write the sum `n + 2` out"; delete once `+` is registered).
4. `chapters/03-statements-are-types/gate/README.md` and `gate/twin/README.md`, tactic policy: "Where a goal needs `rfl` or `trivial`, write the tactic … not the term … and not `exact rfl` or `exact trivial`" (delete).
5. 03-02 PRACTICE no longer carries a note (removed in round 2: it did not apply to 03-02's exercises).


**Evidence.** A spike reference at 03-01 with the term `rfl` (`theorem a2 : isEven 7 = false := rfl`) is refused: "`rfl` is not introduced in the course yet, so it cannot be used here". At 03-02 the term `trivial` (`theorem b4 : IsEven 10 := trivial`) is refused the same way. The tactic forms `by rfl` and `by trivial` pass. `generated/constructs.core.json` has no rows for the constants `rfl`, `trivial`, `True.intro`, `Decidable` or `Decidable.decide`, although `chapters/03-statements-are-types/chapter.json` lists `decide` and `Decidable` among 03-01's constructs. (`BUILDER-NOTES.md`, "Lean and engine facts that cost time", names `rfl`, `trivial`, `id` and `Nat.succ` as known gaps for chapters 01 to 04.)

**What the chapter does now.** Learner lines write `by rfl`, `by decide` and `by trivial`. Lessons and demos show the terms `rfl` and `trivial` as proof values (03-02's point), and prose writes these names as code spans, not `{{name …}}`. Witness theorems outside the GAPs may use the term `trivial`; the policy does not read lines outside learner regions (spike: `03-02-ex2m` with `tactics_deny = ["trivial"]` and a witness `step_pair 0 trivial` passes).

**Request.** Registry rows: the constant `rfl` at 01-05 (and 01-00), the constants `trivial` and `True.intro` at 03-02, and `Decidable` and `Decidable.decide` at 03-01 (the schedule row of 03-01 already names them). When they land, exercise READMEs may accept `rfl` and `trivial` written as terms; the references need no change.

**Note, 2026-12-01 (chapter 03 fixer, round 1).** Still open, and now a known learner-experience issue (AUDIT-LOG/03, fixer round 1): a learner who writes the term `trivial` or `rfl` inside a GAP, as 03-02 teaches them, is told "`rfl` is not introduced in the course yet". That message is false: 03-02 introduces both as values. Evidence on a scratch copy: `03-03-ex2` with g2 `⟨table_ok, rfl⟩` → "policy: `rfl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced". The chapter now says in 03-02 PRACTICE, the `03-03-ex2` README and HINTS `03-03-ex2 hint 3` and `03-review hint 3`: "The grader does not yet accept the bare terms `trivial` and `rfl` inside a GAP; write `by trivial` and `by rfl`, which build the same value." **Request (renewed):** the registry rows of the original request; failing that, a policy message for these two constants that says "write `by trivial`" / "write `by rfl`" instead of "not introduced".

## 2. New figure IDs I301 to I304

Chapter 03 registers four concept figures in `chapters/03-statements-are-types/figures/figures.json` and in the lesson rows of `chapter.json`: I301 (03-02, a proof of "and" is a pair, a proof of "implies" is a machine), I302 (03-03, a hole spreads), I303 (03-04, one claim in three languages), I304 (03-04, the two bars). The numbers sit far above every register row, so parallel builders do not clash with them, as chapter 04 did with I181 and I182. The block I300 to I309 is reserved for chapter 03. `node scripts/ci/split-check.mjs`: "all data files agree".

**Note, 2026-12-01 (fixer round 1).** Two more figures in the reserved block: I305 (03-03, two clues fix the hole `_`) and I306 (03-02, value, type and sort). Both are registered in `figures/figures.json` and `chapter.json`; `node scripts/ci/split-check.mjs` → "all data files agree". I9 was redrawn with the programmer's column first and the chapter in a column of its own; I149 now has seven cards (proving not P, 05-03, split from contradiction, 05-06), so 05-06's placement may want its caption checked.

## 3. Figures chapter 05 waits for (I9, I149)

Both are drawn in their home chapter by the 03-02 and 03-04 builders (BUILDER-NOTES asks the builders of 02, 03 and 04 to draw borrowed figures first). Chapter 05's directives are in `DECISIONS/open-05-integrator-requests.md` §4.

- I9 in 03-02 shows the `→` and `∧` rows active and the `∨`, `¬`, `↔`, `∀`, `∃` rows greyed and labelled with the chapter that teaches them, as `CURRICULUM.md` asks. 05-01's caption ("this chapter fills in the ∨, ¬ and ↔ rows") still reads correctly on that drawing.
- I149 in 03-04 shows every row with its Lean move and its chapter; rows taught after chapter 03 are drawn dashed with their chapter label. 05-06's waiting caption says the rows are "now active". **Request for the chapter 05 integrator:** either reword the 05-06 caption to "the rows labelled chapter 05 are the ones this lesson teaches", or ask for a variant I149b with those rows solid (the 03-04 builder can draw it; it needs a placement row in 05's `chapter.json`).

## 4. Chapter 04's assumptions about chapter 03 (`DECISIONS/open-04-recall-03.md`)

The lesson briefs keep every card and claim that file lists: `03-01-b` (reading `h : P` aloud), `03-02-a` (a proof value is a value whose type is the statement), `03-02-b` (a proof of `p ∧ q` is a pair), `03-03-a` (what a green build with a `sorry` warning does and does not tell you), `03-04-a` (proof patterns and the symbol `∣`), `03-04-b` (reading `a ∣ b` aloud and chaining two links with `Nat.dvd_trans`). 03-02 writes `exact ⟨hp, hq⟩` and reads a proof of `p → q` as a function; 03-03 introduces `sorry`, `_` as a hole and `#print axioms`; 03-04 shows `#check` cards for `Nat.dvd_refl` and `Nat.dvd_trans` (`demos/DvdCards.lean`). This also settles `DECISIONS/open-05-integrator-requests.md` §6.3: 03-04 owns the `Nat.dvd_trans` card, and 04-04 uses it.

## 5. SAFE before chapter 04

AUTHORING §7.5 labels every step of a worked example from chapter 03. Every step in chapter 03's worked examples closes its goal in one move with `exact`, `trivial`, `rfl` or `decide` on a goal with no `?` hole, so every label is `-- @safe`. The first page that shows a badge (03-02's Proof Theater) uses 04-01's sentence: the circle, SAFE, marks a step that cannot make things worse; lesson 04-03 explains the badges and shows the other one. 04-01's sentence then reads as a recap; no change in chapter 04 is needed.

## 6. Gate 03 cannot grade "which two claims are false" yet

`CURRICULUM.md` gives Gate 03 six claims, two of them false, shown false through their `Bool` form. Prove-or-refute slots (`either`) land before chapter 06 and are not graded today (`tools/Grade/` has no `either` logic). So the gate's interface supplies each statement, the two false ones already written as `decide (…) = false`. The judgement of which claims are false moves to the gate README: the six claims appear first in plain words, and the learner writes a prediction in `NOTES.md` before opening the file, self-graded against `HINTS.md`. **Request (owner):** when `either` lands, decide whether Gate 03 switches to slots.

## 7. The ℝ live link (AUTHORING §2.7)

The math package has no `.lake` on the build machine, as for chapters 04 and 05. **Proposal:** `math/chapters/03-statements-are-types/live/RealEqualityIsAProp.lean` (namespace `RealEqualityIsAProp`, `import Mathlib`) with `example : (2 : ℝ) + 2 = 4 := by norm_num` and a `#check ((2 : ℝ) + 2 = 4)` pin: an equation between real numbers is a statement, and Mathlib proves this one with `norm_num`, a tactic that reasons about numerals instead of running a decision procedure. What `decide` does on that goal under Mathlib (Mathlib's decidable equality on ℝ is classical, so we expect it not to compute) must be pinned in the same file before any prose says it. 03-01's `:::from-math` fold then carries `{{live 03-statements-are-types/live/RealEqualityIsAProp}}`. Until the file passes in the math package, the fold states the real-number version in words without the link.

**Note on §7, 2026-12-01 (fixer round 1).** 03-01's `:::from-math` still states the real-number case as mathematics only ("no algorithm decides whether two reals, given as infinite decimal expansions, are equal"; "in a library of reals, such as Mathlib from chapter 30, even 2 + 2 = 4 is proved by reasoning about numerals"), with no tactic named and no live link, until the proposed `RealEqualityIsAProp.lean` passes in the math package.

**Note on §7, 2026-12-01 (fixer round 2).** 03-01's `:::from-math` now gives the cause in words: Mathlib gives ℝ only a classical equality instance, like the one `open Classical` gives, so there is no procedure for `decide` to run, and Mathlib proves 2 + 2 = 4 on reals by reasoning about numerals; behind that design is the undecidability of equality of arbitrary reals. No tactic outcome (`decide` or `norm_num` on ℝ) is asserted. When `RealEqualityIsAProp.lean` passes in the math package, pin `decide`'s behaviour there before any prose names it.

**Note on §3, 2026-12-01 (fixer round 2).** I149 changed again: eight cards. The solid "counterexample" card of chapter 03 is now "refute by computing" (a claim about fixed values whose decision procedure says false, its Bool form `decide P = false`, 03-01); "counterexample" is a dashed card, later, chapter 06. "Proving not P" and "contradiction" have distinct glyphs (contradiction's line stops at the wall and curves back). 05-06's future caption should not call the counterexample card "now active".

## 8. Schedule: nested `by` belongs to 03-02 (integrator, schedule)

**Evidence.** `generated/schedule.constructs.json` places `by` inside a term at 04-05 (§3.7 rule 7). Chapter 03 needs it earlier: the gate README lists "`by …` inside a term" in its 03-04 policy, gate references write `by trivial` and `by decide` as whole proof bodies after `:=`, and 03-03-ex2's reference wrote `⟨table_ok, by rfl⟩` before round 2 (now `⟨table_ok, not_ok_404⟩`). The engine does not refuse it today: every chapter 03 reference passes `--reference`.

**What the chapter does now.** 03-02 REASON teaches it in one sentence with a pinned demo: "A `by` block can also stand for one part of a term. In `⟨even_four, by trivial⟩` the left half is a proof that already has a name, and the script after `by` builds the right half" (`demos/ProofTerms.lean`, `#check even_pair_mixed` under `#guard_msgs`). 03-02's front matter does not list it, because the front matter must equal the schedule; the lesson stays at five constructs.

**Request.** Move the nested-`by` row from 04-05 to 03-02 in the schedule and in `chapter.json`'s 03-02 constructs (six constructs, within §3.7's limit). 03-02 adds it to its front matter in the same round.
