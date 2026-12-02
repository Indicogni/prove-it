<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06 What chapter 06 needs from the integrator: construct rows and the rows it depends on

Status: resolved 2026-12-01. The item 9 confirmation run is clean in the real repository (chapter fixer, "Chapter fixer resolution", below). Engine requests resolved by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved by the integrator ("Integrator resolution", below); site requests resolved by the site owner (#C, Fixer round 1; a note under each). Recorded 2026-12-01 by the chapter 06 lead. It was blocking for the chapter's reference solutions (§16.2, "every reference solution passes its policy") until items 1, 2, 5 and 6 landed and the item 9 run was clean; both now hold.

## Evidence

A policy spike on a scratch copy of the course (`.prove-out/scratch/ch06-lead/course`, deleted after the run): one probe exercise at lesson 06-06 holding a candidate reference for every planned chapter 06 exercise, the gate and the twin, graded with `./prove check 06-06-ex1 --reference`.

Against the registries as they are today, the probe fails check 12 on every line that writes arithmetic or uses a lemma, for example:

```text
policy: `Nat.lt_add_one` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 12, Probe.a1)
policy: `rfl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 29, Probe.a4)
policy: `Nat.lt_irrefl` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 35, Probe.a5)
```

With the rows below added to the scratch copy's `generated/schedule.constructs.json` (and the new constants given registry entries there), the same probe passes every check except two constants of the 06-05 Stretch (`Option.none`, `Option.some`, item 2). Tactics need no new row: `specialize`, `rintro`, `exists`, `refine`, `case` and `decide` are all accepted at their lessons. A draft of Gate 06 and its twin with `either` pairs (`./prove check --gate 06 --reference` and `--twin --reference` on the same copy) printed "goal met: pass … one slot of each pair proved; tactics within the 06-06 policy".

## Request

1. **New library-constant rows for chapter 06** (proposed in `chapters/06-quantifiers/chapter.json`; each gets a `#check` card in `demos/PrintQuantifiers.lean` in the lesson that introduces it, §3.7 rule 6). Constants do not count toward the cap of six.

   | Lesson | Constants | Used by |
   |---|---|---|
   | 06-01 | `Nat.lt_add_one`, `Nat.zero_le`, `Nat.le_refl`, `Nat.le_trans` | "a library lemma is a `∀`" cards; `∀ n ≥ 5, n ≥ 3`; witnesses `n + 1` (06-04), `r` (06-05); gate statement 1 |
   | 06-03 | `Nat.lt_irrefl`, `Nat.not_lt_zero` | refuting the hook's statement B; "no number is below zero"; gate statement 2 |
   | 06-04 | `Exists.intro` | the constructor behind `⟨w, h⟩` |
   | 06-05 | `Nat.lt_trans`, `List.max?`, `List.max?_eq_none_iff`, `List.max?_eq_some_iff` | `demos/VacuousWitness.lean`; the Stretch "every list is empty or has a maximum" |

   None of these names has a registry entry yet, so each also needs an `@entry` in `tools/registry/core/Constructs.lean` (a `#check @<name>` is enough, as for `not_exists`) and a row in `tools/registry/constructs.core.json`; until then `./prove dev constructs --check` lists them as "not registered yet".

2. **Rows chapter 06 relies on from earlier chapters, already requested by their owners.** The chapter's exercises write `n + 1`, `<`, `≤`, `>`, `≥`, `%`, `*` in learner lines (`open-01-construct-schedule-round2.md`, `open-03-plus-construct.md`), the term `rfl` in `⟨k, rfl⟩` (registered, waiting for a row), `true` and `false` in the twin (`open-01-construct-schedule-round2.md`, 01-02), and the 06-05 Stretch matches on `none` and `some` (registered, waiting for a 02-02 row). Until they land, lesson builders keep `+` out of GAP answers where `_` works, write `by rfl` for the term, and record each workaround in the AUDIT-LOG.

3. **Binder shorthand keys end in a comma.** The schedule rows spell `∀ n ≥ N,`, `∀ x ∈ xs,` (06-01) and `∃ x > 0,` (06-03) with a trailing comma, and the front-matter reader splits a flow list at every comma (`site/lib/md.mjs` `parseFrontMatter`; `node -e` on `constructs: [∀, ∀ n ≥ N,, intro]` gives an empty item, which the reader refuses as "flow list … may hold only scalars"). `chapter.json` therefore proposes the three keys without the comma (`∀ n ≥ N`, `∀ x ∈ xs`, `∃ x > 0`). Request: respell them the same way in `generated/schedule.constructs.json` and in the registry names, or accept quoted items in both front-matter readers (`open-01-construct-schedule-round2.md` item 3 asks the same for `f(x, y)`). `⟨w, h⟩` (06-04) has the same problem as 03-02's `⟨hp, hq⟩` and waits for that fix.

4. **Figure I601** ("The state, prove, use grid: the quantifier rows", form S, placed in 06-04) is a new register row in `chapters/06-quantifiers/figures/figures.json`. The chapter's figure ids start at I601 so they cannot collide with the other chapters built in parallel.

## What the chapter does now

The proposals are in `chapter.json` (`./scripts/ci/split-check.mjs` reports 06-01, 06-03, 06-04 and 06-05 as differing from the schedule, as expected for a proposal). Lesson builders write reference solutions as if the rows existed and verify them on a scratch copy with the rows added, as the spike did.

## Chapter integrator check (2026-12-01)

Still open. In the repository, 17 of the 25 exercise references pass, and so does the review. `06-02-ex1`, `06-02-ex2`, `06-02-st`, all five 06-05 items, `06-ai1`, the gate and the twin fail check 12 only on the rows of items 1 and 2. The chapter integrator added these rows to a scratch copy: the item 1 and 2 rows, the binder keys of item 3 without the comma, and the matching generated registry entries. On that copy every reference passes its policy: 25 exercises, review, AI item, gate and twin. The site build then reports no 06 error except the `⟨w, h⟩` front matter of item 3. One addition to item 2: `+` must also be introduced on the fast lane (01-00), not at 01-02 only. With `+` at 01-02 alone, `06-05-ex1` and `06-05-st` fail with "`n + 1` (`plus`) is introduced in 01-02, which the essentials, mastery-math, math and math-express paths through lesson 06-05 do not include". `open-01-construct-schedule-round2.md` item 1 already proposes the 01-00 row. Details are in `AUDIT-LOG/06.md`, under "06 chapter integration".

## Fixer round 1 (2026-12-01)

The round-1 review confirmed the blocker in the repository: `./prove check 06-02-ex2 --reference` fails with "`Nat.le_trans` is not introduced in the course yet", and `06-05-ex1` fails on `Nat.lt_add_one` and on `n + 1` (`«term_+_»`). A learner who writes the intended solution is refused, although lesson 06-01 and the hints say these lemmas are available. The site build's `unknown constant in {{name …}}` errors for chapter 06 come from the same missing rows. `./prove check chapters/06-quantifiers` grades starter states only, so its green line is **not** evidence that the chapter passes; the evidence is every `--reference` run listed in item 9.

The fixer round changed the rows the chapter needs, and adds these cases:

5. **Changes to item 1.**
   - `Exists.intro` moves from 06-04 to **06-03**: 06-03 now leads with its `#check` card (`demos/PrintQuantifiers.lean`, 06-03 section), and 06-04 shows it again.
   - New constant at **06-05**: `Option.eq_none_or_eq_some` (the reworked Stretch, `06-05-ex3`, splits on it with `rcases`; card in `demos/PrintQuantifiers.lean`). With it, the Stretch no longer writes `none` or `some`, so the 02-02 `Option.none`/`Option.some` rows of item 2 are no longer needed by chapter 06.
   - Remove `#check` from the 06-06 schedule row: the lesson no longer re-explains it (it is introduced at 01-02 and 03-04). `chapter.json` already lists 06-06 as `[Classical.not_forall, not_exists]`; `split-check.mjs` reports the difference until the row changes.

6. **New cases.**
   - (a) `≤` and `≥` inside a statement the learner writes, such as the `06-ai1` header that README step 5 has the learner type again. In the repository today the header passes the policy; the request is that the `≤`/`≥`/`<`/`>` rows of item 2, when they land, are reachable at 06-06 on every path (including the fast lane), so this stays true.
   - (b) A `Type` construct row. Renaming a bound variable, which lesson 06-02 invites, inside a region that also holds a header with `(User : Type)` made check 12 refuse the untouched `Type` and blame the shipped statement. The chapter moved the GAP open markers below the theorem headers of `06-01-ex2` g3, `06-01-st` g1 and `06-04-st` g1, so learner lines no longer include `Type`; a row for `Type` (at 01-02, where `Nat`, `Int`, `Bool` are) would make the same layout safe elsewhere.
   - (c) Boolean `!` (`not`) at 01-02, with `true` and `false`. The Gate 06 twin README now says `!b` is refused until the row lands and writes the flip as `if b then false else true`.
   - (d) `cases (h : e)`: see `DECISIONS/open-06-cases-with-equation.md` (engine). The Stretch no longer needs it.

7. **Figures.** Two register rows were added in `chapters/06-quantifiers/figures/figures.json`: `I9b` (a chapter 06 variant of chapter 03's I9 with the `∀` row filled, placed in 06-01 with the misread of M15) and `I602` (where the witness sits for `∃` with `∧` against `∃` with `→`, placed in 06-05). I601's title is now "The prove-and-use grid: the quantifier rows".

8. **Site (Quantifier Game).** The model's `note` is shown before play, so the round-1 notes that explained the verdicts were cut to the domain only (`labs/models/quantifier-game/06-quantifiers/order.json`). Request: a `feedback` field shown only after the learner's verdict, so the explanations can return there.

9. **Confirmation run once the rows land**, in the real repository: `./prove check <ID> --reference` for all 25 exercises, `06-review`, `06-ai1`, `./prove check --gate 06 --reference` and `--gate 06 --twin --reference`; every gate and twin mutant M1 to M7 copied over its starter on a scratch copy (each must fail for the reason in its `WHAT.md`); `./prove dev facts --only 06 --check`; `./prove dev gen --check`; `node site/build.mjs` with no 06 error. The fixer's run with the rows simulated on a scratch copy is in `AUDIT-LOG/06.md`, "06 fixer round 1".

**Site owner, 2026-12-01: resolved.** Item 8: a Quantifier Game statement may carry `feedback`, shown only after the learner's verdict (in the game, and inside "Is it true?" in the static view); the prose lint reads it.

## Fixer round 2 (2026-12-01): one consolidated, current list

Status: **still open and blocking.** Verified again in the repository: `./prove check 06-05-ex1 --reference` fails check 12 on `Nat.le_refl`, `Nat.lt_add_one` and `n + 1` (`«term_+_»`), and `./prove check --gate 06 --reference` fails on `Nat.lt_irrefl` and `Nat.lt_trans`. The site build reports the `unknown constant in {{name …}}` errors for 06 and splits 06-04's `⟨w, h⟩` at the comma. The chapter does not own `generated/`, `tools/` or `site/lib`, so it cannot make this fix itself and has not worked around it. **Chapter 06 is NOT done under §16.2** until every row below lands and the confirmation run of item 9 is clean in the real repository. `./prove check chapters/06-quantifiers` passing is not evidence that the chapter is done: it grades starters, demos and examples, never the references.

This list replaces items 1, 2, 5 and 6 above wherever they differ.

### A. Library constants (registry entry plus schedule row, path `*`)

| Lesson | Constants | Used by (round 2) |
|---|---|---|
| 01-02 | `Bool.true`, `Bool.false` | requested with the round-2 findings; after the twin redesign below, no chapter 06 item writes `true` or `false` in a learner region, so 06 no longer depends on this row |
| 06-01 | `Nat.lt_add_one`, `Nat.zero_le`, `Nat.le_refl`, `Nat.le_trans` | `{{name}}` cards in 06-01; `06-02-ex1`, `06-02-ex2`, `06-05-ex1`, `06-05-ex2`, `06-05-ex2m`, `06-05-st`, `06-ai1`; Gate 06 hints; twin claim 2 (`Nat.le_refl`) and claim 4 (`Nat.le_trans`) |
| 06-03 | `Nat.lt_irrefl`, `Nat.not_lt_zero`, `Exists.intro` | 06-03 cards; 06-05 examples; Gate 06 claim 3 (`Nat.not_lt_zero`); twin claim 1 (`Nat.not_lt_zero`) |
| 06-05 | `Nat.lt_trans`, `List.max?`, `List.max?_eq_none_iff`, `List.max?_eq_some_iff`, `Option.eq_none_or_eq_some` | `demos/VacuousWitness.lean`; the Stretch `06-05-ex3`; Gate 06 claim 3 at the values 1 to 5 (`Nat.lt_trans`) |

The redesigned gate and twin use no other new constant: `Nat.dvd_refl` and `Nat.dvd_trans` (03-04), `absurd` (05-03), `rfl` and `decide` are registered and reachable at 06-06 today.

### B. Operator rows (construct kind, path `*`, also on the fast lane 01-00)

`«term_+_»`, `«term_<_»`, `«term_≤_»`, `«term_>_»`, `«term_≥_»`, `«term_*_»`, `«term_%_»`, each introduced at 01-02 and at 01-00, so that every path through 06 reaches them. `«term_-_»` already has these rows.

### C. Front matter

The front-matter readers must accept a quoted flow item, so that 06-04's `constructs` can list `"⟨w, h⟩"` (today the reader splits it at the comma; quoting it made `dev gen` report "front matter does not parse"). The binder keys `∀ n ≥ N`, `∀ x ∈ xs`, `∃ x > 0` stay without the trailing comma (item 3).

**Site owner, 2026-12-01: resolved.** As `open-02-01-front-matter-constructs.md`: `"⟨w, h⟩"` quoted parses as one item.

### D. Confirmation run (item 9, unchanged)

On a scratch copy with exactly the rows of A and B simulated in `generated/constructs.core.json`, the fixer of round 2 ran every reference: all 25 exercises, `06-review`, `06-ai1`, `--gate 06` and `--gate 06 --twin` print "goal met: pass … tactics within the 06-NN policy"; the details are in `AUDIT-LOG/06.md`, "06 fixer round 2". That run is not the confirmation: the confirmation is the same run in the real repository after the rows land.

## Integrator resolution (2026-12-01)

- **A: resolved.** 06-01: `Nat.lt_add_one`, `Nat.zero_le`, `Nat.le_refl`, `Nat.le_trans`; 06-03: `Exists.intro`, `Nat.lt_irrefl`, `Nat.not_lt_zero`; 06-05: `Nat.lt_trans`, `List.max?`, `Option.eq_none_or_eq_some`, `List.max?_eq_none_iff`, `List.max?_eq_some_iff` (the engine registered them). The site build reports no `unknown constant` error for chapter 06.
- **B: resolved.** `+`, `*` at 01-01; `<`, `≤`, `>`, `≥`, `%` at 01-02; all on the fast lane through 01-00. Boolean `!` arrives at 02-01 (not 01-02), so the twin's `if b then false else true` stays correct; `!b` is also legal from 02-01.
- **Item 3: resolved.** The registry keys are respelled `∀ n ≥ N`, `∀ x ∈ xs`, `∃ x > 0` (no trailing comma) in `tools/registry/constructs.core.json` and the schedule. `⟨w, h⟩` is written quoted in 06-04's front matter.
- **Item 5: resolved.** `#check` is out of the 06-06 row; `Exists.intro` is at 06-03.
- **Item 6b: resolved at 01-04, not 01-02.** `Type` is introduced at 01-04, where the lesson defines it ("`Type` is the type that `Nat`, `String` and `Bool` have"); the engine registered the kind `Lean.Parser.Term.type`.
- **Item 7: resolved.** I9 lost its 06-01 (and 08-01) placement in chapter 03's `figures.json`.
- Also: list membership `∈` (`«term_∈_»`, registered as `mem`) is introduced at 06-01 beside `∀ x ∈ xs`.
- Verified on the real tree: `./prove check chapters/06-quantifiers --reference` reports 0 not met; `--gate 06 --reference` and `--gate 06 --twin --reference` pass.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **A (registry):** **Resolved (engine half).** Registered with `#check` demo regions: `Nat.lt_add_one`, `Nat.zero_le`, `Nat.le_refl`, `Nat.le_trans`, `Nat.lt_irrefl`, `Nat.not_lt_zero`, `Exists.intro`, `Nat.lt_trans`, `List.max?`, `List.max?_eq_none_iff`, `List.max?_eq_some_iff`, `Option.eq_none_or_eq_some` (`Bool.true`/`Bool.false` were registered). Each is in the generated registry once its schedule row exists.

## Chapter fixer resolution (2026-12-01): item 9, the confirmation run

**Item 9: resolved.** The confirmation ran in the real repository after the integrator's rows and the engine's registry entries landed. No scratch rows were simulated; the scratch copy (`.prove-out/scratch/fix06-confirm/course`, an rsync of the repository) was used only to copy the mutants over the starters.

- `./prove check <ID> --reference`, run one ID at a time: all 25 exercises, `06-review` and `06-ai1` print "goal met: pass … tactics within the 06-NN policy". `./prove check chapters/06-quantifiers --reference`: "0 in starter state, 64 passed, 20 as expected, 0 not met".
- `./prove check --gate 06 --reference`: "goal met: pass … (axioms: propext; … one slot of each pair proved; hidden checks pass; tactics within the 06-06 policy)". `--gate 06 --twin --reference`: the same with "axioms: none".
- Mutants M1 to M7 of the gate and of the twin, each copied over its starter: all 14 fail, each for the reason in its `WHAT.md` (axiom check for M1, M3 and M7, overlay with axiom check for M2, policy for M4 and M6, overlay with statement lock for M5). M6 is still refused: `Nat.lt_of_le_of_lt` (gate) and `Nat.not_succ_le_self` (twin) have no schedule row.
- `./prove dev facts --only 06 --check`: "up to date … (191 facts)". `./prove dev gen --check`: exits 0.
- `node site/build.mjs`: "lint: 0 errors, 4 warnings", none in a chapter 06 file. The `unknown constant in {{name …}}` errors and the `⟨w, h⟩` front-matter error are gone.

With this, items 1, 2, 5, 6 and 9 are all resolved, and chapter 06 meets §16.2 for its references. The commands and verdicts are in `AUDIT-LOG/06.md`, "06 fixer: confirmation run".
