<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 Integrator requests for chapter 23 (construct rows, wording, a waiver)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1 has landed (see its first paragraph; the chapter's own reruns are left to record). §1 was **release-blocking** for §16.2: check 12 refuses `UInt64`, `UInt8`, `BitVec`, the bitwise operators and the `.toNat` lemmas, so `./prove check <ID> --reference` fails on policy for 23-01-ex1, 23-01-ex2, 23-01-ex2m, 23-03-ex2, 23-04-ex1, 23-04-ex2, 23-04-ex2m, 23-04-st, 23-05-ex3, 23-mx, 23-gate, 23-gate-twin and 23-review, and a learner who follows the lessons exactly cannot pass them. Chapter 23 is not done until §1 lands. §2–§4 are not blocking. Recorded 2026-12-01 by the chapter 23 lead. Owner: integrator (§1 rows and `chapter.json` lists in one change; the registry demo regions are the engine owner's, `tools/registry/core/Constructs.lean`).

## 1. Construct rows chapter 23 needs

**Landed (2026-12-02, by the CP3-S fixer, because CP3-S was blocked on it).** The four rows of the table below (23-00, 23-01, 23-03, 23-04) are in `generated/schedule.constructs.json`, the same lists are in `chapters/23-bits/chapter.json` (`lessons[].constructs`), and the 28 registry entries are in `tools/registry/constructs.core.json` with demo regions in `tools/registry/core/Constructs.lean` (`./prove dev constructs`: every kind and constant confirmed on the pin; `--check` up to date). `0b…` and `0x…` are reading-only items with neither kind nor constant (hex and binary numerals are `num`, always allowed); `!=` was already registered and waiting for its row. Runs on the repository after landing: `node scripts/ci/split-check.mjs` reports no chapter 23 disagreement; `./prove check chapters/23-bits --reference` "0 in starter state, 67 passed, 31 as expected, 0 not met"; `./prove check --gate 23 --reference`, `--gate 23 --twin --reference` and `./prove check 23-review --reference` "goal met: pass"; `node site/build.mjs` no longer reports the four `constructs` errors. Still the chapter's: record these runs in `AUDIT-LOG/23.md`, run `node scripts/ci/gate-attacks.mjs` for the gate and twin mutants, and close this section. §2–§6 are unchanged.

**Evidence.** `generated/schedule.constructs.json` has no row for any lesson of chapter 23, and `generated/constructs.core.json` registers none of the items below. Syntax kinds were read from the worker's `syntaxNodes` on a scratch file (deleted after the run): `BitVec.«term__#__»`, `«term_&&&_»`, `«term_|||_»`, `«term_^^^_»`, `«term_<<<_»`, `«term_>>>_»`, `«term_^_»`; hexadecimal and binary numerals are `num` (structural, always allowed); `x.toNat` resolves to the constant `UInt64.toNat`.

**What the chapter does now.** `chapter.json` keeps every 23 lesson's `constructs` equal to the schedule (empty), so `scripts/ci/split-check.mjs` still agrees. Lesson builders put the lists below in their front matter and record the mismatch in `AUDIT-LOG/23.md`; exercise references are checked on a scratch copy whose `generated/constructs.core.json` has these entries added by hand (the method of `open-11-construct-rows.md`), which is evidence, not a pass.

**Request.** Rows, the matching `chapter.json` lists and registry entries (spoken reading in brackets):

| Lesson | Items | Counts toward six |
|---|---|---|
| 23-00 | `0b…` (binary numeral, reading only, "binary one zero one zero"), `0x…` (hexadecimal numeral, reading only, "hex F F"), `^` ("to the power"), `Nat.toDigits` | `^` (unless an earlier lesson's row lands first: `01-01-values-types-functions/examples/FirstEvals.lean` already writes `2 ^ 64`) |
| 23-01 | `0x…` (reading only, again, as a short reminder for Code-lens readers, who skip 23-00), `^` (again, same reason), `UInt8`, `UInt64`, `BitVec`, `x#w` ("x as a w-bit vector", `BitVec.«term__#__»`), `UInt8.toNat`, `UInt64.toNat`, `BitVec.toNat`, `UInt8.size`, `UInt64.size`, `UInt64.toNat_add`, `UInt64.toNat_sub_of_le`, `UInt64.le_iff_toNat_le`, `UInt64.lt_iff_toNat_lt`, `UInt64.toNat_lt`, `UInt64.toNat_div`, `UInt8.toNat_add` | six counted constructs by the round-1 review's count: `0x…`, `^`, `UInt8`, `UInt64`, `BitVec`, `x#w` (by the registry's own rule, which does not count constants, fewer) |
| 23-03 | `&&&` ("bitwise and"), `\|\|\|` ("bitwise or"), `^^^` ("bitwise xor"), `^^` ("xor" on `Bool`, kind `Bool.«term_^^_»`, see `open-23-03-xor-construct.md`), `!=` ("differs from", kind `«term_!=_»`, the constant `bne`; round 2: the Warm-up 23-03-ex1 accepts a carry written with it), `Bool.toNat` | `&&&` (with `\|\|\|` and `^^^` as one family, as `&&` counts for `\|\|` and `!`), `^^` (unless the `&&` family covers it), `!=` (unless the `==` family covers it) |
| 23-04 | `>>>` ("shift right"), `Bool.and_eq_true`, `decide_eq_true_eq` | `>>>` (round 2 dropped `<<<`: it was used by one `#eval` and paid off nowhere) |

**Placement change (round 1, 2026-12-02).** The bitwise family moved from 23-01 to 23-03, where masks, flags, the half adder and the flag Core item use it; 23-01 had nine counted constructs against the cap of six, and its bitwise section was unused there. The lesson front matter already carries the lists above; `chapter.json` keeps `[]` until the rows land.

**Round 2 (2026-12-02): still release-blocking.** On the repository, `node site/build.mjs` reports the four "constructs differs from the schedule" errors for 23-00, 23-01, 23-03 and 23-04 (the chapter's only lint errors), and check 12 refuses `UInt64`, the `.toNat` lemmas, `^`, `Bool.and_eq_true`, `decide_eq_true_eq` and `^^`, so a learner who writes the lesson's own proof gets "not introduced in the course yet". Evidence, not a pass: on a scratch copy of the repository (deleted after the run), with the rows above added by hand to `generated/constructs.core.json`, all 25 references reach "goal met" (`./prove --root <copy> check <ID> --reference` for every exercise, 23-ai1, 23-gate and 23-gate-twin), `23-review`'s reference reports "every wrong version rejected", and every gate mutant (M1–M10), twin mutant (M1–M8) and exercise mutant is refused. The chapter cannot ship until the rows land and the runs below pass on the repository.

**After the rows land (chapter work).** Copy each list into `chapter.json` (`lessons[].constructs`), then run `./prove check chapters/23-bits --reference`, `./prove check 23-review` and `./prove check --gate 23` (and `--twin`): every item must pass. Then `node site/build.mjs` must report 0 errors for 23-*. Run `node scripts/ci/gate-attacks.mjs` for the gate and twin mutants (M9 and M7 are the bare-`grind` attacks of round 1; M10 and M8, the unused-`have` plus `grind` attacks of round 2). The AUDIT-LOG records the run.

23-02 and 23-05 need no new construct (`native_decide` is in the tactic schedule's `readonly_only` list; `decide +kernel` and `bv_decide` have tactic rows).

## 2. AUTHORING §12.8 and §12.11 say a `bv_decide` proof uses only the standard axioms

**Evidence.** `demos/BvDecideFootprint.lean` (`expect = "axioms …._native.bv_decide.ax_1"`, met) and `demos/MidFourBv.lean`. The CURRICULUM text of 23-03 was already corrected (`open-12-requests.md` §12); two rows of AUTHORING still carry the old claim: §12.8's "Careful claims" table ("`bv_decide` trust: on this pin a `bv_decide` proof shows only the standard axioms (the LRAT certificate is kernel-checked)") and §12.11's evidence table ("`bv_decide` | fixed-width bit-vector statements, with a kernel-checked certificate").

**Request.** Replace the §12.8 wording with: "On this pin a `bv_decide` proof that reaches the SAT solver depends on the standard axioms and one per-proof axiom (`…._native.bv_decide.ax_…`): the certificate checker, a Lean function proved sound, runs as compiled code. A goal its preprocessing closes shows only the standard axioms. `native_decide` adds a per-use axiom too, for the whole decision procedure." Replace the §12.11 row with "`bv_decide` | fixed-width bit-vector statements, with the solver's certificate checked by a verified checker run as compiled code (an extra axiom) | the width is fixed; the model of the code is yours; the compiler". The chapter's prose uses this wording and quotes the axiom list only through `{{fact …}}`.

## 3. M62's truth, sharpened

`site/misconceptions/M62.json` reads "It bit-blasts to SAT; Lean checks the solver's certificate." That is right about the solver and silent about how the check runs. Suggested truth: "It bit-blasts the claim's negation to SAT; a checker that is proved sound in Lean checks the solver's certificate, so the solver is not trusted. The check runs as compiled code, and the proof's axiom list records that (23-03)."

## 4. No read-the-state item in 23-00 (still open, round 1)

23-00 is a first-time lesson with no proof ("no Lean beyond `#eval`", CURRICULUM). §7.10 asks for a read-the-state item in every lesson from chapter 04, and there is no proof state to read. Request: waive `23-00-st` (and, by the same reasoning, `26-00-st`, `35-00-st`, `36-00-st`), or name the lint exception for `lane: first-time` lessons that set `explain: program`. 23-00 keeps a Warm-up and a Core item (programs checked by `#guard`) and its `:::read-the-error` (`demos/BinaryDigitTwo.lean`, a parse error).

**Also (round 1):** CURRICULUM's 23-00 entry says "no Lean beyond `#eval`", while its exercises write small definitions checked by hidden `#guard`s. Request: change that wording to "no proofs; `#eval` and small definitions checked by `#guard`". The chapter keeps the exercises.

## 5. One belief, two chapters: `decide-names-input`

23-02 tests the belief "when `decide` refutes a claim, it names the input that fails", which chapter 11 already defines as the local tag `decide-names-input` (11-02). The site lint refuses a second definition. 23-02 uses `misc=decide-names-input` as defined by chapter 11 and does not redefine it. Request: if the integrator prefers, promote it to an M-ID placed at 11-02 (first) and 23-02 (revisit), whose truth adds that `bv_decide` reports an assignment.

## 6. Remove the 23-05 placement of I26 (round 1, 2026-12-02)

**Evidence.** A round-1 reviewer found that 23-05's `:::figure I26` caption claimed footprints and a `bv_decide` region that chapter 10's figure does not draw. The fix chosen was to drop I26 from 23-05 and let the split figures I83b (`decide`, `decide +kernel`) and I83 (`native_decide`, `bv_decide`) carry the comparison. `node scripts/ci/split-check.mjs` now reports `figure placement 23-05|I26 is in figures.json but missing from the lesson's chapter.json`, because the placement row lives in chapter 10's `figures/figures.json`, which this chapter does not own.

**What the chapter does now.** 23-05's front matter and `chapter.json` list `[I83b, I83]`; the lesson has no `:::figure I26`.

**Request.** Remove `{"lesson": "23-05"}` from I26's `placements` in `chapters/10-*/figures/figures.json`.

## Site owner, 2026-12-02 (branch round): resolution

§4: the read-the-error waiver landed for first-time lessons without Lean (`open-26-00-read-the-error-lint.md`); 23-00 keeps its reading-only block. CURRICULUM's 23-00 line now says "no proofs; `#eval` and small definitions checked by `#guard`".

## Integrator, branch fixes (2026-12-02)

§2: AUTHORING §12.8 and §12.11 reworded as proposed (and the §12.12 list). §3: M62's truth sharpened as proposed. §5: `decide-names-input` promoted to M97 (placed at 11-02, revisit at 23-02; its truth adds that `bv_decide` prints an assignment); both commits use `misc=M97` and the local tag is gone. §6: I26's 23-05 placement removed from chapter 10's register.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- The engine half of §1 (registry entries for the 23-0x rows) is done. No engine item open.
