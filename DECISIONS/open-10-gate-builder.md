<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10 Gate 10, twin, review, AI item and mixed item: what waits on others

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (integrator, lesson builders). §1 blocks the policy part of §16.2 for four
references until the global rows land; the rest is not blocking. Recorded 2026-12-01 by the
chapter 10 gate builder. Items: `10-gate`, `10-gate-twin`, `10-review`, `10-ai1`, `10-mx`.

## 1. Reference lines that wait on global rows

**Evidence.** `./prove check <ID> --reference` on the repository, 2026-12-01:

| Item | Verdict today | Lines refused | Row it waits on |
|---|---|---|---|
| `10-gate` | not met, 6 policy findings | `induction xs with \| nil … \| cons …` (`List.nil`, `List.cons`); `induction n with \| zero … \| succ …` (`Nat.zero`, `Nat.succ`); `simp only [sumEven, Nat.mul_add, Nat.add_mul] at ih ⊢` (`Nat.mul_add`, `Nat.add_mul`) | 08-01 constructor rows (`open-10-integrator-requests.md` §2); chapter 07's proposed `Nat.mul_add`, `Nat.add_mul` (07-02) |
| `10-gate-twin` | not met, same 6 findings | the same lines in `countBelow_append` and `two_mul_sumThrees` | the same rows |
| `10-review` | not met, 1 policy finding | the fix's `by_cases h : t < 3` (`«term_<_»`) | the `<` construct row (`open-03-plus-construct.md`, `open-10-integrator-requests.md` §2) |
| `10-mx` | not met, 2 policy findings | `induction xs with \| nil … \| cons …` (`List.nil`, `List.cons`) | 08-01 constructor rows |
| `10-ai1` | **pass** | none: the repair names only lemmas defined in the file | none |

**Check that nothing else is wrong.** On a scratch copy whose `generated/constructs.core.json` had
those rows added by hand (`Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 08-01;
`Nat.mul_add`, `Nat.add_mul` at 07-02; `«term_<_»` and `«term_+_»` at 05-01), every one of the
four references prints "goal met: pass … tactics within the 10-05 policy". The scratch copy is
deleted; AUDIT-LOG/10.md records the commands.

**Workaround considered and refused.** `induction xs` with `·` bullets and an inaccessible `ih`
(closed by `simp [countAbove, *]`) passes the policy today, but it is not the form chapter 08
teaches (`induction (with)`, 08-01), and a reference solution is something learners read. The
references keep the taught form and wait for the rows.

**Request (integrator).** Land the rows; then rerun `./prove check <ID> --reference` for the
four items above and append "Chapter applied".

## 2. Gate-leak list for lesson builders

No chapter 10 example or demo may prove these statements, renamed or with hypotheses reordered
(`./prove dev facts` flags them). Part A and B of the gate (`ToolTerritory`):

- `(n : Nat) (h : n % 4 = 3) : n % 2 = 1`
- `∀ c ∈ retryable, 429 ≤ c` with `retryable : List Nat := [429, 500, 502, 503, 504]`
- `(log : List Nat) (a b : Nat) : (log ++ [a, b]).length = log.length + 2`
- `(f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 0) = f b`
- `¬ (6 ∣ 91)`
- `(x y : Nat) (h1 : x + y = 10) (h2 : x - y = 4) : x = 7`
- `(x : Nat) (h : x * 3 = 12) : x = 4`
- `sumEven (n + 1) = 2 * (n + 1) + sumEven n`, `sumEven n = n * (n + 1)`
- `countAbove t (xs ++ ys) = countAbove t xs + countAbove t ys`
- `¬ Prime 299`

The twin (`ToolTerritoryTwin`):

- `(n : Nat) (h : n % 10 = 7) : n % 5 = 2`
- `∀ c ∈ restockAt, c ≤ 40` with `restockAt : List Nat := [5, 10, 20, 40]`
- `(shelf : List Nat) (a b c : Nat) : (shelf ++ [a, b, c]).length = shelf.length + 3`
- `(g : Nat → Nat) (a b : Nat) (h : b = a) : g (0 + b) = g a`
- `¬ (4 ∣ 91)`
- `(x y : Nat) (h1 : x + y = 12) (h2 : x - y = 2) : x = 7`
- `(x : Nat) (h : x * 4 = 20) : x = 5`
- `sumThrees (n + 1) = 3 * (n + 1) + sumThrees n`, `2 * sumThrees n = 3 * n * (n + 1)`
- `countBelow t (xs ++ ys) = countBelow t xs + countBelow t ys`
- `¬ Prime 323`

Part C goals, which are not theorems but should not be worked in a lesson either:
`countAbove 100 (150 :: xs) = countAbove 100 xs + 1` and
`countBelow 10 (25 :: shelf) = countBelow 10 shelf + 1`, each under `simp [countAbove]` or
`simp [countBelow]`.

**Evidence.** The brief's twin A1 was `(n % 6 = 5) → n % 3 = 2`; `./prove --root <scratch> dev
facts --only 10` reported that `chapters/10-automation/examples/Territory.lean` (10-02's Tactic
Predictor, theorem `mod_three_of_mod_six`) proves it. The twin changed instead of the lesson:
A1 of the twin is now `mod_five_of_mod_ten`. A second run reports no leak.

## 3. Deviations from the brief, for the lead

1. **A6 lost `(h3 : y ≤ x)`.** In `Nat`, `x - y = 4` already forces `y ≤ x` (truncated
   subtraction is 0 otherwise), so `h3` was a superfluous hypothesis, the flaw `hypotheses =
   "all-used"` exists to catch in author-written statements. Without it, A6 also tests that
   `omega` splits truncated subtraction itself. The twin's A6 follows.
2. **Part C is graded by `ANSWERS.toml` inside the gate** (spiked: `checkItem` grades it with the
   item's other files), not by the `show` fallback. Its protected answers have no `lesson` field
   yet: `DECISIONS/open-10-gate-answers-reference.md`.
3. **Residue evidence** lives in `solutions/chapters/10-automation/gate/residue/ResiduePin.lean`
   (`#guard_msgs` on `trace_state`, also pinning choice d of the gate as what `simp only
   [countAbove]` leaves), not in `generated/`, so the answer is not published.
   `./prove check solutions/chapters/10-automation/gate/residue/ResiduePin.lean` → "goal met:
   pass". CI does not elaborate it today; **request (integrator):** add it to the list of protected
   files CI elaborates, or tell the gate builder where such evidence belongs.
4. **Review `hypotheses`.** The locked `∀ t < 5000, rateLimit t ≤ 1000` binds `t < 5000`, which
   the fix never uses (it proves the bound for every `t`). The check would refuse the reference,
   so `review/check.toml` turns it off for `all_rates_le`, with the reason. The bound stays in
   the statement because it is the teammate's: `decide` needs a finite table.
5. **HINTS.md `## 10-ai1`.** The lead's skeleton assigns it to an "AI-item builder"; this brief
   assigned the AI item to the gate builder, so the section is filled. If a separate AI-item
   builder exists, reconcile there.
6. **One-tactic counting.** `simp; done` counts as one tactic (`done` is structural); a `;`
   chain of two real tactics counts as two. The gate README says "two lines, or a `;` chain,
   count as more", which is what the grader does for real tactics.

## 4. Fixer round 1 (2026-12-01, chapter 10 fixer)

1. **Twin A1 leaked.** `mod_five_of_mod_ten` had the same name and statement as Warm-up 10-02-ex1
   g2 (`exercises/02-ex1-decide-or-omega`). `./prove dev facts` scans lessons, examples and demos
   for gate statements, not exercises or their solutions, so it did not report it (engine request,
   `open-10-engine-requests.md` §8). Twin A1 is now `mod_four_of_mod_eight (n : Nat) (h : n % 8 = 6)
   : n % 4 = 2`, witness at `n := 14`. Before the change, `grep -rn "% 8" chapters/ solutions/`
   found no item that proves it. Changed together: the twin starter, reference, `check.toml`
   (`expect`, `locked`, `witness`, `witness_applies`, `one_tactic`), README interface row and
   witness line, `Hidden.lean` witness, and the copies of the statement in mutants M1 to M6.
2. **Mutants M7 and M8** (gate and twin): M7 adds a hypothesis to a locked Part A statement (the
   statement lock must refuse it); M8 closes a Part A GAP with two tactics (`one_tactic` must refuse
   it). Verdicts on the rows-added scratch copy: `AUDIT-LOG/10.md`, fixer round 1.

## Integrator resolution (2026-12-01)

- **§1: resolved.** `--gate 10 --reference` and `--gate 10 --twin --reference` pass on the real tree.
- **§3.3: resolved.** `node scripts/ci/evidence-check.mjs` runs `./prove check` on every `solutions/**/residue/*.lean` and `solutions/**/*Evidence.lean` file and requires "goal met: pass"; `proofs.yml` and `check-all.sh` run it. `ResiduePin.lean` passes. That is where such evidence belongs (BUILDER-NOTES, "Schedule, checkpoint and CI conventions").

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §4's engine request (the gate-leak lint also reads exercise solutions) is done (`Prove.Dev.Facts.chapterFacts`). No engine item open.
