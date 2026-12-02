<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-gate Gate 11, twin, review, AI item and Mixed item: what waits on others

Status: resolved; §1 and §3 chapter applied 2026-12-01 (fixer round 3, below). Engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (integrator: §1; engine owner: §2, §3, §4; record only: §5, §6, §7, §8).
§1 is **blocking** for §16.2: the gate, twin, review, AI and Mixed references fail check 12 until
the rows land, so chapter 11 is not done. §3 is **blocking** for the item as designed (`banned =
"gate"`); fixer round 1 works around it (§3, "Chapter applied"). §4 makes `./prove dev vacuity
--all` report two guard limitations. Recorded
2026-12-01 by the chapter 11 gate builder. Items: `11-gate`, `11-gate-twin`, `11-review`,
`11-ai1`, `11-mx`.

## 1. Reference lines that wait on rows (integrator, **blocking**)

The full token list, with the missing `«term_×_»`, `«term_*_»`, `«term_%_»`, the 08-01 constructor
rows and the 11-01 `ite_eq_left`/`ite_eq_right` row, is in `open-11-construct-rows.md`, "Syntax rows
and constructor rows". None of the five items passes the real policy today; the scratch run below,
with rows added by hand, is evidence that nothing else is wrong, not a pass.

**Evidence.** `./prove check <ID> --reference` on the repository, 2026-12-01:

| Item | Verdict today | Lines refused | Row it waits on |
|---|---|---|---|
| `11-gate` | not met, 7 policy findings | `cars < capacity` (`admit`, `admit_le`), `admitMany capacity n ≤ capacity` and the `≤`/`<` in its proof, `Nat × Nat` (`spaceSpec`) | `«term_<_»`, `«term_≤_»` (`open-03-plus-construct.md`), `«term_×_»` (new: the product type, needed by every mutation item whose input is a pair; 12-04-ex2 too) |
| `11-gate-twin` | not met, 7 policy findings | `cost + reserve` (`chargeWithReserve`, `charge_refused`), `n + 2`, `n + 4`, `n * (n + 2)`, `Nat × Nat` | `«term_+_»`, `«term_*_»`, `«term_×_»` |
| `11-review` | not met, 3 policy findings | `tokens + amount` in the fix's `by_cases`; `ite_eq_left`, `ite_eq_right` | `«term_+_»`; `ite_eq_left`, `ite_eq_right` at 11-01 (`open-11-construct-rows.md`) |
| `11-mx` | not met, 11 policy findings | every `+`; `List.nil`, `List.cons` from `induction xs with \| nil … \| cons …` | `«term_+_»`; the 08-01 constructor rows (`open-10-gate-builder.md` §1) |
| `11-ai1` | not met, 4 policy findings | `1000 + 3 * n`, `invoiceNo k + 3`; `Nat.zero`, `Nat.succ` from `induction n with \| zero … \| succ …` | `«term_+_»`; the 08-01 constructor rows |

The gate and twin set `search = true` (allowed from 11-03, §3.7 rule 6), so their library
constants pass today; only the syntax rows are missing.

**Check that nothing else is wrong.** On a scratch copy whose `generated/constructs.core.json` had
rows added by hand (`«term_<_»`, `«term_≤_»`, `«term_+_»`, `«term_*_»`, `«term_%_»`, `«term_≠_»`,
`«term_×_»` at 01-02; `Nat.zero`, `Nat.succ`, `List.nil`, `List.cons` at 08-01; `ite_eq_left`,
`ite_eq_right` at 11-01), all five references print "goal met: pass", the gate and twin with
"tactics within the 11-03 policy". The scratch copy is deleted; `AUDIT-LOG/11.md` records the
commands.

**Request.** Land the rows; then rerun `./prove check <ID> --reference` for the five items and
append "Chapter applied".

## 2. The hypotheses check walks a 3000-step proof term and stops (engine owner)

**Evidence.** `./prove check 11-ai1` as shipped, with `hypotheses = "all-used"`:

```text
  hypotheses-used: engine error in check hypotheses-used: maximum recursion depth has been reached use `set_option maxRecDepth <num>` to increase limit use `set_option diagnostics true` to get diagnostic information
```

The shipped proof (`set_option maxRecDepth 100000 in … simp only [invoiceNo]`) elaborates to a
proof term with one step per invoice; the clean process walks it with the default recursion
limit. `invoiceNo_3000` has no hypotheses, so the walk has nothing to find.

**What the chapter does now.** `hypotheses = { off = ["invoiceNo_3000"], reason = … }`, which is
honest (there is no hypothesis to check) and removes the engine error.

**Request.** Skip the walk for a theorem with no hypotheses, and report an engine limit as such
("the proof term is too deep to inspect") rather than as an engine error.

## 3. A syntax lint in a `-- @shipped` region is a frame failure, so `expect = "policy …"` cannot match (engine owner)

**Evidence.** `./prove check 11-ai1` as shipped, `expect = "policy set_option"`:

```text
starter state not as expected: expected policy set_option, got 2 failed checks
  syntax-lints: `set_option` is not allowed in this exercise: options can switch checks off (for example `debug.skipKernelTC` or `maxHeartbeats 0`) (line 24)
  syntax-lints: `set_option` is not allowed in this exercise: options can switch checks off (for example `debug.skipKernelTC` or `maxHeartbeats 0`) (line 25)
```

`Observed.policyFailures` includes syntax-lint failures, so the outcome `policy set_option` is
satisfied, but `Prove.checkItem` sets `met := false` when a starter has a `frameFailure`, and
`frameFailure` lists `.syntaxLints`. A `-- @shipped` region holds the teammate's or the
assistant's content on purpose; CURRICULUM's `11-ai1` (heartbeat masking, `revealed_by: policy`)
cannot reach "as expected" this way.

**What the chapter does now.** `expect = "policy set_option"` as the brief asks. The starter
verdict reads "not as expected" until this lands; the report itself names both refused lines, which
is what the README sends the learner to read. `./prove check chapters/11-stuck` counts the item as
not met.

**Request (blocking for the item as designed).** In a starter, treat a syntax-lint finding whose
line lies inside a `-- @shipped` region as a policy failure, not a frame failure (selftest: a
shipped `set_option` with `expect = "policy set_option"` is "as expected").

**Chapter applied (fixer round 1, workaround).** The engine change did not land this round, so the
item now sets `banned = "default"`, which is the §7.9 mode for items that are not gates. The two
shipped lines then print "advice: warning (refused in gates): `set_option` is not allowed …", and
check 12 refuses each tactic-level `set_option … in` as "unknown to the course registry", so
`expect = "policy set_option"` matches: `./prove check 11-ai1` prints "starter state: the AI item as
shipped; judge it before you change anything", and the chapter folder run counts it as expected. A
learner who keeps either option still fails check 12 (scratch walk). Restore `banned = "gate"` when
the request lands. If tactic-level `set_option` is ever registered (`open-11-06-tactic-set-option.md`),
add a deny for it to the item first, or the options would pass with a warning.

## 4. Two vacuity-guard limitations on the gates (engine owner)

**Evidence.** `./prove dev vacuity 11-gate 11-gate-twin`:

```text
11-gate  admit  result type: NOT CAUGHT (the guard handles definitions whose result is `Prop`; `admit` has `Nat`)
11-gate-twin  chargeWithReserve  result type: NOT CAUGHT (the guard handles definitions whose result is `Prop`; `chargeWithReserve` has `Nat`)
```

Every other line is "caught". `admit` and `chargeWithReserve` are data definitions (kind (a): fix
the code), held by two `kills` theorems each and by hidden `#guard` evaluations. The 11-01
exercises with `learner_defs` of type `Nat` get the same line.

A second limitation, found on the way: an earlier reference stated Part 3's lemma in `helpers`,
proved by `rw [admit, ite_eq_left hc]`. The guard's variants replace every other learner region,
`admit` included, by a bare `sorry` and keep `helpers`, so the helper failed to elaborate and the
"always true" variant was reported NOT CAUGHT, although a learner's `∀ x : Nat × Nat, True` fails
check 17 on every hand mutant (cheat `C6`). The reference now states the lemma with `have` inside
its GAP, and the line reads "caught".

**What the chapter does now.** Constant and clamping versions of `admit` and
`chargeWithReserve` were graded on a scratch copy (cheats `C5`, and `if cars < capacity then
cars + 1 else capacity`): each fails `admit_room`/`charge_approved` or a hidden `#guard` with the
lesson named.

**Request.** (a) For a data definition in `learner_defs`, guard with a constant variant (must fail
a kill or a hidden check) instead of reporting NOT CAUGHT. (b) In the variants, keep the protected
solution's body for the other `learner_defs` regions instead of `sorry`.

## 5. Cheating attempts live in `cheats/`, not `mutants/` (record)

For an item with `mutation`, `Prove.MutationRun.loadHandMutantsIn` reads every
`solutions/…/mutants/M<k>/` as a wrong version of the implementation and treats one the reference
statement does not kill as a course problem. The six ways to cheat that the gate brief asks for
(BUILDER-NOTES, "Gate and hidden fragment") are therefore under `solutions/…/gate/cheats/C1`–`C6`
and `solutions/…/gate/twin/cheats/C1`–`C6`, each a full learner file with a `WHAT.md` that states
the reason it fails; `mutants/M1`–`M3` hold the wrong versions of `spaceLeft` and `bucket`.

## 6. Departures from the brief (record)

- **`-- @shipped` in the gates.** `./prove dev gen --check`: "`-- @shipped` is for review and AI
  items only (GAP s1)". The gates give the teammate's `admit` and `chargeWithReserve` in the doc
  comment above region `s1`, whose placeholder is `sorry` (the pattern of `11-01-ex2`).
- **`11-ai1` uses invoice 3000, not 5000.** At 5000, the raised proof fails at the kernel ("(kernel)
  deep recursion detected"), so the assistant's file would not build. At 3000 the unraised
  `simp only` and `decide` stop at the recursion limit and the raised proof builds (scratch file,
  `lake env lean`). The same scratch run showed that `maxRecDepth` alone suffices;
  `demos/RaisedLimit.lean` (`ticket_2000_raised`) is the pinned evidence the answer cites.
- **`11-mx` locks `sumAcc (xs ++ ys) 0 = total xs + total ys`, not `sumAcc xs 0 = total xs`.** Gate 08
  already locks `totalAcc_eq : totalAcc xs acc = total xs + acc` and `totalFast_eq` for the same
  accumulator sum. The Mixed item keeps `sumAcc` and `total`, and asks for two helpers: the
  generalized accumulator lemma (prove more, 08-04 and 11-05) and `total_append` (a missing lemma).
- **The twin returns the new balance.** The salvaged `chargeWithReserve` returned `Option Nat`; the
  twin returns `Nat` ("refused = unchanged") with two locked statements, so its proofs use the same
  `by_cases` and `ite_eq_left` moves as the gate.

## 7. Gate-leak list for lesson builders (record)

No chapter 11 example or demo may prove these statements, renamed or with hypotheses reordered.
Gate (`Garage`): `admitCar cars capacity ≤ capacity` from `cars ≤ capacity`; `admitCar cars
capacity = cars + 1` from `cars < capacity`; `¬ ∀ cars capacity, spaceLeft cars capacity + cars =
capacity`; `∀ x : Nat × Nat, x.1 ≤ x.2 → spaceLeft x.1 x.2 + x.1 = x.2`;
`spaceLeft (admitMany capacity n) capacity + admitMany capacity n = capacity`;
`admitMany capacity n ≤ capacity`. Twin (`Buckets`, fixer round 1): `¬ ∀ lo hi, lo ≤ (lo + hi) / 2`
stated for `mid`; `lo ≤ hi → lo ≤ mid lo hi ∧ mid lo hi ≤ hi`; `room (loadsIn cap n) cap +
loadsIn cap n = cap`; `loadsIn cap n ≤ cap`; `chargeWithReserve remaining cost reserve + cost =
remaining` from `cost + reserve ≤ remaining`; `chargeWithReserve remaining cost reserve =
remaining` from `remaining < cost + reserve`.

## 8. Fixer round 1: triage graded, neutral wording, a twin of the same weight (record)

- **Triage is graded.** The gate and the twin README named the kinds of their parts ("the claim,
  as written, is false", "change it if the fault is in the code", PAPER "(kind d)"), so the triage
  skill of the chapter was never graded. Both now word each part neutrally (the proof is stuck;
  make the file pass with the locked statements; you may change the code in `s1`, write the
  statement in `s2`, or add helpers), and each ships an `ANSWERS.toml` with one kind letter per
  part, graded against the protected answers, as gates 07 and 10 do. The refutation slot became
  an `either` pair (`space_claim` / `space_claim_neg`, `mid_claim` / `mid_claim_neg`), so the file
  no longer says which statement is true. GAP regions are named `g1` to `g6` (a region named
  `g3n` broke the challenge rebuild: "the starter differs from the challenge rebuilt from its
  solution").
- **`admit` renamed `admitCar`.** `admit` is a built-in Lean tactic, a synonym of `sorry`: a trap
  in a chapter about `sorry` hygiene.
- **Hidden checks retagged.** The `admitMany` `#guard`s pointed to 11-04, a core-only lesson, in a
  gate graded at the 11-03 (Essentials) policy; they now point to 11-01.
- **The twin, rebuilt (parity argument).** The old twin's Part 2 was the lessons' ring buffer
  (`key % n` at `n = 0`), and its Part 3 was `SixDvd`'s `three_dvd_prod` with shifted offsets,
  a one-step case split, with the proof idea in the README; the gate's Part 3 needs an inductive
  helper. The new twin keeps the three kinds of the gate in another order and other domains:
  Part 1 (b) a binary-search midpoint whose claim fails on a range written backwards (an `either`
  pair and a mutation-graded `midSpec`, like the gate's Part 2); Part 2 (d) an ice bin whose
  "room plus level is the capacity" is stuck on the atom `loadsIn cap n` and needs the bound
  `loadsIn cap n ≤ cap`, proved by its own induction whose step uses the hypothesis (the gate's
  Part 3, at the same weight: one induction, one case split on a guard, two `rw` lines with
  `ite_eq_left`/`ite_eq_right`); Part 3 (a) the token bucket, unchanged. Each part has the same
  graded checks as its gate counterpart (kills and hidden `#guard`s for the learner definition,
  mutation for the learner statement, one `either` pair, one locked theorem that needs a lemma),
  and the answer letters are in another order (b, d, a versus a, b, d), so a retake cannot copy
  the gate's letters. The README gives no proof idea.
- **Mutants.** Each gate now has four hand mutants (§16.2 asks for 4 to 8): `M4` of the gate keeps
  one space back for the attendant (`capacity - cars - 1`); the twin's four mutants of `mid` are
  realistic slips (rounding past the middle, a missing pair of brackets, half the width without
  the start, half the end). `./prove --root <scratch with rows> check --gate 11 [--twin]
  --reference` reports "every wrong version rejected".
- **Cheats.** CI does not read `cheats/`. Each cheat's walk is recorded in `AUDIT-LOG/11.md`
  (fixer round 1) with its command; CI request: `open-11-integrator-requests.md` §5.

## Integrator resolution (2026-12-01)

- **§1: resolved** (`open-11-construct-rows.md`).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2:** **Resolved.** Check 13 skips a theorem with no hypothesis, and a proof term too deep to walk is reported as "the proof term of `…` is too deep to inspect for unused hypotheses" (skipped), never as an engine error.
- **§3:** **Resolved (blocking).** In a starter, a syntax-lint finding on a line inside a `-- @shipped` region is a policy failure, not a frame failure, so `expect = "policy set_option"` is met (selftest row 230). Chapter 11: restore `banned = "gate"` on `11-ai1`.
- **§4:** **Resolved.** (a) as open-11-01-fix-the-code-items §2; (b) the guard's refutation file keeps the protected bodies of the other definition regions and puts only proofs back to `sorry`.

## Chapter applied (2026-12-01, fixer round 3)

- **§1.** The five references pass on the real tree:
  - `11-gate` and `11-gate-twin` (`--gate 11 [--twin] --reference`): "goal met", "every wrong version rejected", "tactics within the 11-03 policy".
  - `11-review`, `11-mx` and `11-ai1` (`./prove check <ID> --reference`): "goal met: pass".
- **§3 restore.** `11-ai1`'s `check.toml` is back to `banned = "gate"`.
  - Starter: `./prove check 11-ai1` → "starter state: the AI item as shipped; judge it before you change anything". The two shipped lines are now policy failures.
  - Tactic-level `set_option` is now registered (entry `set-option-pp`, 11-06, `pp.*` only; `open-11-06-tactic-set-option.md`), so the item adds `tactics_deny = ["set-option-pp"]`. The gate lint lets `pp.*` options through.
  - Scratch copy `.prove-out/scratch/11-fix3/course`, with the reference plus `set_option pp.explicit true in` before `rw [invoiceNo_eq]`. Without the deny: "goal met: pass". With `tactics_deny = ["set_option"]` it also passed, because a deny names an entry id or a syntax kind, not a display name. With `["set-option-pp"]`: "policy: `set_option pp.explicit true in` is not allowed in this exercise".
  - A learner who keeps `set_option maxRecDepth 100000 in`: "syntax-lints: `set_option` is not allowed in this exercise".
- **§2 restore.** `hypotheses` on `11-ai1` is back to `"all-used"`, since check 13 now skips a theorem with no hypothesis. Starter and reference verdicts are unchanged.
- `ANSWER.md` and the README no longer describe the "refused in gates" warning: the item refuses both options itself.
