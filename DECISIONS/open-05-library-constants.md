<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Check 12 lets unregistered library constants through

Status: open question (engine owner: GRADE builder). Recorded 2026-11-29 by the chapter 05 fixer, round 1. Blocks the claim that the gate's construct policy is enforced; the gate READMEs now say it is not, until this lands.

## Evidence

AUTHORING §8.5 check 12: "every construct and library constant is introduced on every path (or the item has `search = true`)". `tools/Grade/Policy.lean` skips every resolved constant that has no construct-registry entry (`unless es.isEmpty || …`, around lines 190-195), so only registered constants are policed. Library lemmas that state a gate law, or a whole exercise, pass. They use no axiom, so the axiom pins do not catch them either.

Reproduced on a scratch copy of the course on 2026-11-29: Gate 05 with `not_or_split` proved by `exact not_or.mp h` and `not_and_of_not_or_not` proved by `exact _root_.not_and_of_not_or_not h` prints "goal met: pass … hidden checks pass; tactics within the 05-06 policy". `#print axioms` on the pin: `not_or`, `not_and_of_not_or_not`, `and_or_left` and `Or.resolve_left` depend on no axioms.

## Request

1. Check 12 rejects a resolved constant in a learner region when it has no registry entry, with the message "`<name>` is not introduced in the course yet", unless the item sets `search = true`.
2. Register explicitly the core constants chapter 05 needs (the integrator rows are in `DECISIONS/open-05-integrator-requests.md`): `Nat.dvd_trans`, `Nat.dvd_add`, `Int.lt_trichotomy`, `mt`, `absurd`, `Classical.em`, `Classical.byContradiction`, `Classical.propDecidable`, `False.elim`, `Or.inl`, `Or.inr`, `And.intro`, `Iff.intro`.
3. Selftest regression cases (each must fail check 12 at lesson 05-06): `exact not_or.mp h` in Gate 05 `not_or_split`; `exact _root_.not_and_of_not_or_not h` in `not_and_of_not_or_not`; `exact and_or_left` in 05-04-ex3; `exact Or.resolve_left h hp` in 05-03-st; `exact (Iff.symm h).mpr hq`-style uses of `Iff.symm` in 05-04-ex1; `exact And.symm h` in 05-01-ex1; `exact not_or.mp h` in the twin's `not_either_split`.

After the engine change, chapter 05 re-runs these attacks against the gate, the twin and the listed exercises, and removes the "Not refused yet" paragraph from both gate READMEs.
