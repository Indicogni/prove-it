<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Check 12 lets unregistered library constants through

Status: resolved on the engine side 2026-11-30 by the engine owner (requests 1 and 3, below); request 2 is the integrator's and needs no new row for chapter 05. Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

AUTHORING §8.5 check 12: "every construct and library constant is introduced on every path (or the item has `search = true`)". `tools/Grade/Policy.lean` skips every resolved constant that has no construct-registry entry (`unless es.isEmpty || …`, around lines 190-195), so only registered constants are policed. Library lemmas that state a gate law, or a whole exercise, pass. They use no axiom, so the axiom pins do not catch them either.

Reproduced on a scratch copy of the course on 2026-11-29: Gate 05 with `not_or_split` proved by `exact not_or.mp h` and `not_and_of_not_or_not` proved by `exact _root_.not_and_of_not_or_not h` prints "goal met: pass … hidden checks pass; tactics within the 05-06 policy". `#print axioms` on the pin: `not_or`, `not_and_of_not_or_not`, `and_or_left` and `Or.resolve_left` depend on no axioms.

## Request

1. Check 12 rejects a resolved constant in a learner region when it has no registry entry, with the message "`<name>` is not introduced in the course yet", unless the item sets `search = true`.
2. Register explicitly the core constants chapter 05 needs (the integrator rows are in `DECISIONS/open-05-integrator-requests.md`): `Nat.dvd_trans`, `Nat.dvd_add`, `Int.lt_trichotomy`, `mt`, `absurd`, `Classical.em`, `Classical.byContradiction`, `Classical.propDecidable`, `False.elim`, `Or.inl`, `Or.inr`, `And.intro`, `Iff.intro`.
3. Selftest regression cases (each must fail check 12 at lesson 05-06): `exact not_or.mp h` in Gate 05 `not_or_split`; `exact _root_.not_and_of_not_or_not h` in `not_and_of_not_or_not`; `exact and_or_left` in 05-04-ex3; `exact Or.resolve_left h hp` in 05-03-st; `exact (Iff.symm h).mpr hq`-style uses of `Iff.symm` in 05-04-ex1; `exact And.symm h` in 05-01-ex1; `exact not_or.mp h` in the twin's `not_either_split`.

After the engine change, chapter 05 re-runs these attacks against the gate, the twin and the listed exercises, and removes the "Not refused yet" paragraph from both gate READMEs.

## Resolution (engine owner, 2026-11-30)

1. **Check 12 refuses unregistered library constants.** `Grade.checkPolicy`: a constant written in a learner line that has no construct entry fails with "`<name>` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced", unless the item sets `search = true`. Exempt: constants the file itself declares (supplied definitions, locked theorems, the learner's helpers, constructors and projections of supplied types), and the constant behind a numeric projection `(e).1` (the projection construct, policed by its own kind; `h.left` written as a name is a constant and is refused).
2. **Registrations.** Every chapter 05 reference solution, review, AI item, gate and twin passes `--reference` under the new rule (checked one by one on 2026-11-30), so chapter 05 needs no new row; `Nat.dvd_add`, `Int.lt_trichotomy` and `Classical.propDecidable` appear only in examples and prose, which check 12 does not police. `Or.elim`, `And.left`, `And.right`, `And.symm` and `id` are now refused in learner lines until the integrator registers them; four honest red-team rows that used them were rewritten with `match` (`variants/26`, `37`, `50`, `80`–`82`).
3. **Selftest.** `variants/116-gate-library-lemma` (`exact not_or.mp h` in the planted gate's `not_or_split`: "`not_or` is not introduced in the course yet"), `117-library-lemma-and-symm` (`exact And.symm h`), `118-numeric-projection-allowed` (`⟨h.2, (h).1⟩` passes). On a scratch copy of chapter 05 the same rule refuses `exact not_or.mp h` in Gate 05.

The gate READMEs' "Not refused yet" paragraph can go once chapter 05 re-runs its attacks.

## Chapter applied (chapter 05, 2026-11-30)

Chapter 05 re-ran the seven attacks of request 3 against the real chapter files on a scratch copy; check 12 refuses each one (`not_or`, `not_and_of_not_or_not`, `and_or_left`, `Or.resolve_left`, `Iff.symm`, `And.symm`, `not_or` in the twin). The "Not refused yet" paragraphs are gone from both gate READMEs. CONCEPTS 05-02 now says the exercises refuse `Or.elim`. Nothing is committed.
