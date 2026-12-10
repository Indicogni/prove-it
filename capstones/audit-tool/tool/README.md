---
id: capstone-audit-tool-tool
tier: capstone
minutes: 420
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `tool`: the command and the attribute

**Your code runs while this part is graded.** `./prove` compiles your two files as Lean modules and runs the course's test files, which import them, in a separate Lean process with `initialize` switched on (`BRIEF.md`, "What a pass means, and how much to trust it").

Files: `capstones/audit-tool/tool/Audit/Attr.lean` and `capstones/audit-tool/tool/Audit/Command.lean`.

Read the supplied part of `Audit/Command.lean` first, top to bottom: `allowList`, `probeHeartbeats`, `probeTactic`, `Vacuity`, `Report`, `Report.render`, `Report.flags`, `Report.emit`, `notATheorem`, `noTheorems` and, near the end, `emitAll`. Then read the table "The report" in `BRIEF.md`. Every line your command prints comes from `render`: your code decides what goes into each field, never how it is written.

Set up your bench file first (`README.md`, "Working in your editor"), and put these test theorems at its end. Each step below tells you what its function should report on them.

```lean
theorem used (n : Nat) (h : 0 < n) : 1 ≤ n := h
theorem lazy (n : Nat) (h : 0 < n) : 0 ≤ n := Nat.zero_le n
theorem hidden (n : Nat) (h : 0 < n) : 0 ≤ n := by
  have _ := h
  exact Nat.zero_le n
theorem clash (n : Nat) (h1 : n < 3) (h2 : 5 < n) : n = 42 := by omega
theorem classical (p : Prop) : p ∨ ¬p := Classical.em p
```

## Step 1: the axioms (region `s3`)

`axiomsOf n` is every axiom under the proof of `n`. Lean has the walk already: find it (`BRIEF.md`, "Axioms"). On the bench, `axiomsOf` of `classical` holds the three axioms of the allow-list, and of `used` none. Compare with `#print axioms classical` in the same file: the two must agree. Write a theorem that uses `classical` inside its proof and check that its axioms are found through it.

## Step 2: the unused hypotheses (regions `s4` and `s5`)

First look at what you are reading. In the bench, after `hidden`, write

```lean
open Lean Meta in
#eval show MetaM Unit from do
  let ConstantInfo.thmInfo t ← getConstInfo ``hidden | return
  logInfo m!"{t.value}"
```

and read the term. The `have` is still in it, and its variable `x` appears nowhere after it. In the `Expr`, a `have` is an `Expr.letE` (a `let` marked as not needed by the type): a binding whose variable the rest of the term never uses is a **dead binding**. `dropDead` removes them, the innermost first. `unusedHypotheses type value` then opens the statement's binders, applies the cleaned proof to them, and keeps the name of each hypothesis (a variable whose type is a proposition) the result never mentions.

On the bench: `used` none, `lazy` and `hidden` both `h`, `clash` none. For `clash` that says less than it seems: `omega` puts every arithmetic hypothesis it reads into the proof it builds, needed or not, so a hypothesis `omega` read is never reported (`BRIEF.md`, "Unused"). Lean's linter warns about `h` in `lazy` and says nothing about `hidden`: your check sees through the `have`, the linter does not.

## Step 3: the vacuity probe (region `s6`)

`probe type` answers "can these hypotheses all hold?" in the only way a short automatic search can: by trying to prove that they cannot. Build the goal "the statement's variables and hypotheses imply `False`", make a hole of that type, and run `probeTactic` on it within `probeHeartbeats`. `BRIEF.md`, "Vacuity", has the table of outcomes and "A time budget" the Lean functions.

Two things to try on the bench before you move on:

- `clash` is `Vacuity.contradictory`, `used` is `Vacuity.noContradiction`, `classical` is `Vacuity.noHypotheses`.
- Add `theorem endless (f : Nat → Nat) (step : ∀ n, f n = f (n + 1)) (start : f 0 = 1) : f 1 = 1 := step 0 ▸ start`. `simp_all` rewrites with `step` and never stops. First catch the failure with `try … catch` and run `#audit` on it: read the message you get, and where. Then catch it with `tryCatchRuntimeEx`: the outcome is `Vacuity.gaveUp`. Then leave out the budget of `probeHeartbeats` and read what the vacuity line of `#audit endless` says now. The probe did not end on its own: Lean's recursion limit stopped `simp_all`, a failure your code took for "no contradiction found". Say why that line is wrong, and why a budget of your own, which ends the probe before Lean's limits do, gives the honest answer.

## Step 4: one report (region `s7`)

`audit n` reads the constant `n`, fails with `notATheorem n` if it is not a theorem, and fills a `Report` with steps 1 to 3 and the attribute. In the bench, where the attribute cannot exist, write `audited := false` for now.

## Step 5: the theorems of the file (region `s8`)

`fileTheorems` returns the names of the theorems this file declares, in the order it declares them. The environment holds far more: every constant of every imported file, and constants Lean made for this file by itself. `BRIEF.md` says which to keep. On the bench, print what `env.constants.foldStage2` gives before you filter it: you will see the theorems `omega` stored under internal names.

## Step 6: the command (region `s9`)

`auditCommand` does the work of both forms, as `BRIEF.md` defines them: with a name, one report; without, every theorem of `fileTheorems`, through the supplied `emitAll`, or `noTheorems`. Then two `elab` lines declare `#audit n` and `#audit` and call it. The region's starter holds only the first line of `auditCommand`; the `elab` lines are yours to write.

## Step 7: the attribute (`Audit/Attr.lean`, region `s1`)

`refuseNonTheorem n` succeeds on a theorem and fails with `misplaced n` on anything else. Then, in the same region, register `auditedAttr` with `initialize`, with `refuseNonTheorem` as its validation. Back in `Audit/Command.lean`, replace `audited := false` by the attribute's answer.

Now move everything from the bench into the two files and run:

```sh
./prove check capstones/audit-tool/tool
```

The grader compiles `Audit/Attr.lean`, then `Audit/Command.lean` with it, checks both as it checks every graded file, and runs the course's test files with your modules. Each test is a file of theorems with known verdicts and `#audit` lines whose expected reports are pinned. A test that fails names its file, the line, the lesson to revisit, and starts the report your command printed.

## What is graded

`./prove check capstones/audit-tool/tool` grades this part; `./prove check --capstone audit-tool` grades it with the hand-off. Both files must build as modules, with no `sorry`, no construct the rules refuse (`BRIEF.md`, "The rules for D1 and D2"), and the supplied code unchanged. Then every test file must pass with your modules: the report, word for word, on every theorem it audits, the error on a stale `@[audited]` theorem, and the attribute's refusal of a definition.

Done when: `./prove check capstones/audit-tool/tool` prints "goal met: pass" for both files.
