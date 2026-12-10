<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25-01 Mutation probes: dotted implementation names and several binders

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: 25-01-ex2 ships the workaround below. Recorded 2026-12-01 by the 25-01 lesson builder.

## 1. A dotted `impl` name is not forbidden in the learner's statement

**Evidence.** First draft of `chapters/25-refinement/exercises/01-ex2-the-byte-meter` with `def Meter.record (m : Meter) (n : Nat) : Meter` and `mutation = { …, impl = "Meter.record", … }`. `./prove dev vacuity 25-01-ex2` printed:

```text
25-01-ex2  spec  mentions the implementation: NOT CAUGHT (check 11 must fail)
```

`Prove.planMutation` (tools/Prove/MutationRun.lean) builds the forbidden name as the file's namespace plus the last dot-separated part of `impl` (`ByteMeter.record`), while the constant is `ByteMeter.Meter.record`; a statement `f = Meter.record` therefore passes check 11.

**What the chapter does now.** The operation is a plain function, `def record (m : Meter) (n : Nat) : Meter`, and `impl = "record"`; `./prove dev vacuity 25-01-ex2` then reports all four probes caught.

**Request.** Forbid `<namespace>.<impl>` with the full dotted `impl` (and the short form too), so an item can mutate a method such as `Meter.record`. Restore step when it lands: rename `record` back to `Meter.record` in the starter, solution, mutants, README, HINTS 25-01-ex2 and `check.toml`, and rerun the vacuity guard.

## 2. Statements over two inputs must quantify over a pair

**Evidence.** `Prove.Mutation.probe` writes `fun x (_ : x ∈ inputs) => h x`, so the learner's statement must have exactly one binder over the input type. The natural square for `record`, `∀ m n, (f m n).total = m.total + n`, does not fit: the probe would ask `decide` about `∀ n`, which is unbounded.

**What the chapter does now.** The README asks for `∀ p : Meter × Nat, (f p.1 p.2).total = p.1.total + p.2`, and `Hidden.inputs` is a list of (meter, size) pairs.

**Request (optional).** Let `mutation` take an `arity` (or detect a product input type) and apply `h x.1 x.2`, so a learner may write the curried statement. Until then, the pair form stays.

## 3. Curry the probe, and reword the mismatch message (raised priority, fixer round 1, 2026-12-02)

Status of §2 raised from "optional" to **wanted for 25-01-ex2, 25-02-ex2 and 25-03-ex2** (not blocking §16.2: each item ships the pair form and teaches it).

**Evidence.** A reviewer playing the learner wrote the curried square `∀ m n, (f m n).total = m.total + n` in `exercises/01-ex2-the-byte-meter` and got an engine-internal "Application type mismatch" from the probe fragment, with nothing that names the pair form. The pair form was explained in the README only as a limitation of the grader.

**What the chapter does now.** Lesson 25-01 REASON teaches the pair form once, next to the square, with a compiled example (`view_delete_pair` in `examples/LogStoreSquare.lean`: "so that the check can try your statement on sample inputs, the arguments are bundled into one pair `p`"). The README of 25-01-ex2 keeps step 1's shape.

**Request.** (a) Curry the probe: when the input type is a product and the statement has two binders, apply `h x.1 x.2`. (b) Until then, when the probe fails to elaborate with an application type mismatch, print: "write your statement as `∀ p : Meter × Nat, …` using `p.1` and `p.2`", with the item's input type in place of `Meter × Nat`. Restore step: when (a) lands, the READMEs of 25-01-ex2, 25-02-ex2 and 25-03-ex2 may allow either form; rerun the three `--reference` checks.

## 4. A hand mutant for the zero-byte case (fixer round 1, 2026-12-02, chapter applied)

**Evidence.** `∀ p : Meter × Nat, (f p.1 p.2).total = p.1.total + p.2 ∨ p.2 = 0` passed every check, because no mutant misbehaved only at `n = 0`.

**Applied.** `solutions/…/01-ex2-the-byte-meter/mutants/M5` (`if n = 0 then ⟨[]⟩ else ⟨n :: m.samples⟩`, "a 204 No Content response clears the meter"). On a scratch copy the weakened statement now fails naming M5's `WHAT.md` line; the reference passes ("5 written by hand, 1 systematic").

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 done (the full dotted name is forbidden, 2026-12-02). §2 and §3 (a curried probe `h x.1 x.2`, or a message naming the pair form): **deferred, later**. Reason: a probe that tries both shapes loses `decide`'s "is false" message, which is how check 17 tells a survivor from a statement it cannot evaluate (`Grade.survivedText`); doing it right needs the statement's binder count from the clean process (about 40 lines). The chapter teaches the pair form, and no Mastery chapter grades by mutation.
