<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 Engine requests for chapter 23 (bits, overflow and `bv_decide`)

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1 and §3 are no longer blocking (round 1, 2026-12-02: the two items that needed them were re-posed to pass under the standard axioms, below), but stay open so that the 64-bit graded versions can be restored. §2 is not blocking (the chapter pins the messages by `#guard_msgs`). §4 and §5 (round 2) are not blocking. Recorded 2026-12-01 by the chapter 23 lead. Owner: engine owner (§1–§3).

## 1. A `bv_decide` proof cannot pass any graded item (blocking)

**Evidence.** On the pin, a `bv_decide` proof that needs the SAT solver depends on one axiom per proof besides the standard three. `chapters/23-bits/demos/BvDecideFootprint.lean` (`expect = "axioms BvDecideFootprint.midSafe_in_range._native.bv_decide.ax_1"`, met), and `./prove axioms chapters/23-bits/demos/BvDecideFootprint.lean`:

```text
theorem BvDecideFootprint.midSafe_in_range: axioms: propext, Classical.choice, Quot.sound, BvDecideFootprint.midSafe_in_range._native.bv_decide.ax_1 (outside this file's allow-list (propext, Quot.sound, Classical.choice): BvDecideFootprint.midSafe_in_range._native.bv_decide.ax_1)
```

The axiom is made by `Lean.Meta.nativeEqTrue` (toolchain `src/lean/Lean/Meta/Native.lean`, "the basis for `native_decide` and `bv_decide` tactics"), called from `LratCert.toReflectionProof` (`src/lean/Lean/Meta/Tactic/BVDecide/Prover/Bitblast.lean`). Its statement, printed with `#print` on a scratch copy of the same theorem in plain `lean` (where the name ends in `ax_1_5`), is

```text
axiom AxStmt.midSafe_in_range._native.bv_decide.ax_1_5 : Std.Tactic.BVDecide.Reflect.verifyBVExpr
    midSafe_in_range._expr_def_1_1 midSafe_in_range._cert_def_1_1 =
  true
```

that is, "the compiled LRAT checker returned `true` on this expression and this certificate"; the library theorem `Std.Tactic.BVDecide.Reflect.unsat_of_verifyBVExpr_eq_true` (pinned in `demos/CertificateChecker.lean`) turns that into the proof. `Common.isNativeAxiom` matches the `_native` component, and `Grade/Axioms.lean` refuses every native axiom ("never allowed in graded work"). So no learner can pass an exercise that the chapter teaches them to solve with `bv_decide`, and the message they see names `native_decide`.

When `bv_decide`'s preprocessing closes the goal, no SAT call happens and no native axiom appears (`demos/BvDecideNoSat.lean`, pinned: `[propext, Classical.choice, Quot.sound]`). That is not a workaround: which goals need the solver is not something a learner can control.

**Round 1 (2026-12-02).** The Core item of 23-03 and the Stretch could not pass by design, and their texts told learners that a refusal meant a correct proof. Both were re-posed: `23-03-ex2` now states the flag facts on `UInt8` (a fixed flag over all 256 bytes, `decide`), with the 64-bit `bv_decide` version as an ungraded step whose footprint the learner reads; the Stretch moved to `23-05-ex3` (`decide +kernel` is introduced at 23-05) and grades `avgBits8 = midSafe8` on bytes, with the 64-bit `bv_decide` proof in `examples/AvgBits.lean` as an ungraded observation. No learner-facing text mentions this request any more. **Restore, when §1 lands:** a graded 64-bit version of each (`hasFlag_setFlag` on `UInt64` by `unfold` and `bv_decide`, the old `23-04-ex3` statement `avgBits_toNat` with `bv_decide` helpers; the old reference is in this file's history and in `AUDIT-LOG/23.md`), with `axioms = "bv_decide"`.

**What the chapter does now.** Gate 23 and its twin keep `axioms = "standard"` (CURRICULUM): their references prove the 64-bit facts through `.toNat` and `omega` or `grind`, and `bv_decide` is a tool for finding counterexamples there, which the gate README says. No graded item's reference uses a `bv_decide` proof that reaches the solver (round 1). Exercises whose point is a refutation are written to pass today: the learner finds the counterexample with `bv_decide` in the editor and proves the refutation with a concrete witness and `decide` on hex literals (standard axioms).

**Request.** An axiom policy that admits `bv_decide`'s certificate axiom and nothing else, opted into per item or per theorem, for example `axioms = "bv_decide"` (the standard three plus certificate axioms) and `axioms_by_name = { thm = "bv_decide" }`. Suggested rule: an axiom `A` is admitted for graded theorem `T` only if (a) `A`'s name is `T` (or an auxiliary declaration of `T`) followed by `._native.bv_decide.ax_<n>`, and (b) its type is `Std.Tactic.BVDecide.Reflect.verifyBVExpr e c = true` with `e` and `c` constants of the same declaration (`T._expr_def_…`, `T._cert_def_…`), read in the clean process; a forged axiom with that name and another type, or with constants the learner declared, still fails (selftest rows: an honest `bv_decide` proof passes under `"bv_decide"`; `native_decide` fails under it; an `axiom` named like the certificate axiom fails; the honest proof fails under `"standard"`). Optionally (c): re-evaluate `verifyBVExpr e c` in the grader, which re-runs the check the axiom records.

## 2. Message kinds for `bv_decide`'s failure messages

**Evidence.** `generated/lean-kinds.json` has no kind for these messages, so a demo cannot declare `expect = "error <kind>"` and a lesson cannot use `:::read-the-error` on them (`./prove dev facts` refuses `expect = "error"` without a kind). The chapter pins each by `#guard_msgs` and records the resulting `sorry` (as `12-honest-statements/demos/DecideRecursionLimit` did):

| Proposed kind | Text prefix | Demo |
|---|---|---|
| `bv-counterexample` | `The prover found a counterexample, consider the following assignment:` | `demos/MidNaiveBvDecide.lean`, `demos/CanAffordCounterexample.lean`, `demos/MidSafeNeedsOrder.lean` |
| `bv-spurious` | `The prover found a potentially spurious counterexample:` | `demos/ForgotToUnfold.lean` |
| `bv-unsupported` | `None of the hypotheses are in the supported BitVec fragment` | `demos/OutOfFragment.lean` |
| `bv-needs-import` | ``to use `bv_decide`, please include`` | `demos/BvDecideNeedsImport.lean` |

The first two prefixes share "The prover found a"; match the longer one first.

**What the chapter does now.** 23-02 and 23-04 quote these messages through the demos' `#guard_msgs` docstrings in a `lean` fence; their `:::read-the-error` blocks use kinds that exist (`decide-failed`, `omega-failed`, `parse-error`).

**Request.** Add the four kinds with registry demos in `tools/registry/core/Kinds.lean` (it already imports `Std.Tactic.BVDecide`). When they land, the chapter rewrites the six demos to plain `expect = "error bv-…"` files and points `:::read-the-error` at them (restore table in `AUDIT-LOG/23.md`).

## 3. The axiom message names `native_decide` for a `bv_decide` axiom

**Evidence.** `Grade.axiomMessage` prints "the proof uses native code evaluation (`native_decide` or `decide +native`, axiom `…`)" for every `_native` axiom, including `…._native.bv_decide.ax_1`.

**Request.** For a `._native.bv_decide.` axiom: "the proof uses `bv_decide`, whose certificate check runs as compiled code (axiom `…`); this item asks for a proof the kernel checks alone: prove the fact through `.toNat` (lesson 23-04), or use `decide +kernel` at a small width (23-05)". Gate 23 relies on this wording being accurate.

## 4. A locked declaration whose own body errors is reported as "missing"; the timeout is capped at 120 s (round 2, 2026-12-02)

**Evidence.** Round-2 review: in the old Stretch `23-05-ex3`, a learner who tried plain `decide` on the locked theorem got a heartbeat error, and the grader then reported the locked theorem as missing, which sent the learner looking for a deleted line. The measured time of the old Stretch's `decide +kernel` was 16–36 s on the reviewers' machines. Setting `timeout = 240` in `exercises/05-ex3-average-without-overflow/check.toml` is refused: "`timeout` must be between 1 and 120 seconds".

**What the chapter does now.** The Stretch was re-posed (the learner states `avgBits8_toNat` in a `helpers` region, pinned by a hidden `example`); with plain `decide` there, the grader prints the heartbeat error as "an error in your file", which the README quotes. The re-posed claim takes 16 s for `decide +kernel` and 32 s for the whole reference check on the build machine; `timeout = 120`.

**Request.** (a) When a locked declaration exists in the file but its body fails to elaborate, report Lean's error for it, not "missing". (b) Allow a `timeout` above 120 s for an item that declares a reason (for example `timeout = 240` with `timeout_reason = "…"`), or scale the cap with the machine's measured speed, so that kernel evaluations over `2 ^ 16` cases have headroom on slow laptops.

## 5. `tactics_deny_by_name` cannot refuse `decide +kernel` alone (round 2, 2026-12-02)

**Evidence.** On a scratch copy, `tactics_deny_by_name = { naive_ok_low_half = ["decide-kernel"] }` in `23-05-ex2` refuses `decide +kernel` there, and also refuses plain `decide` ("`decide` is not allowed in this exercise"), so the reference fails; `["decide +kernel"]` and `["decide (+kernel)"]` refuse nothing. The two registry entries `decide` and `decide-kernel` share the syntax kind `Lean.Parser.Tactic.decide`.

**What the chapter does now.** `23-05-ex2` keeps no per-name refusal; its README says that choosing plain `decide` on `naive_ok_low_half` is the lesson's habit, not yet a rule the grader enforces.

**Request.** Let a by-name denial of a config variant (`decide-kernel`, that is `decide` with `+kernel`) refuse only that variant, as denying `decide` already refuses its variants. Chapter applied, when it lands: add `tactics_deny_by_name = { naive_ok_low_half = ["decide-kernel"] }` and change the README sentence to "the grader refuses it there".

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: `axioms = "bv_decide"` and `axioms_by_name = { thm = "bv_decide" }` admit the standard axioms plus the certificate axiom `bv_decide` adds for that theorem itself (`<thm>._native.bv_decide.ax_<n>`), never another theorem's or another native axiom (`Common.axiomAllowed`; selftest rows 278, 279; also `./prove axioms`).
- §2: kinds `bv-counterexample`, `bv-spurious`, `bv-unsupported` are generated (`tools/registry/core/Kinds.lean` now imports `Std.Tactic.BVDecide`). `bv-needs-import` needs a probe file without the import and is not generated yet.
- §3: a `._native.bv_decide.` axiom reads "the proof uses `bv_decide`, whose certificate check runs as compiled code (axiom …); this item asks for a proof the kernel checks alone".
- §4: (a) a locked theorem that is in the file but stopped Lean (a heartbeat error) is reported with its line and Lean's error, never "missing"; (b) `timeout` may go up to 600 s with a `timeout_reason = "…"`.
- §5: `tactics_deny_by_name = { t = ["decide-kernel"] }` refuses `decide +kernel` and leaves plain `decide` (a denied config variant refuses only the forms that use its config items).

## Chapter applied (chapter 23 fixer, round 3, 2026-12-02)

§5: 23-05-ex2's `check.toml` sets `tactics_deny_by_name = { naive_ok_low_half = ["decide-kernel"] }`; the README says the grader refuses `decide +kernel` there. Reference passes; a copy with `decide +kernel` in g1 is refused ("`decide +kernel` is not allowed in this exercise (line 24, PickDecider.naive_ok_low_half)"). §4(b): 23-05-ex3 has `timeout = 240` with a `timeout_reason`; reference passes. §1 and §3 stay open only for a graded 64-bit Stretch, which the chapter has not re-posed.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, §3, §4, §5 done (2026-12-02). §2's last kind, `bv-needs-import` (a probe file without the `Std.Tactic.BVDecide` import): **deferred, later**. Reason: the chapter pins that message with `#guard_msgs`, and no Mastery chapter needs it.
