<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 44-review · Answer

**The flaw: the side condition is believed, not checked.** Flaw tag: `native-decide-trust`. Found with: `./prove check 44-review` and `./prove axioms`.

`decide_prop` proves a goal with `sound env f (Eq.refl true)`. The last argument must have the type `Formula.taut n f = true`, and the kernel accepts `Eq.refl true` there only after it has evaluated `Formula.taut n f` itself, to `true`. That evaluation is the whole decision: `sound` only says "if the checker answered `true`, the formula holds".

`decide_prop_fast` builds the same term with a hole in that position, then fills the hole with the procedure behind `native_decide`. That procedure compiles `Formula.taut`, runs the compiled code outside the kernel, and, when the answer is `true`, adds a new axiom for that one formula, stating that `decide (Formula.taut n f = true)` is `true`; the hole is then filled from that axiom. The axiom list shows it: `./prove axioms` gives `sound` the standard three, and each of the four theorems the standard three plus one name containing `_native.native_decide` (the exact suffix differs between the grader and the editor). The kernel never evaluates `taut` in these proofs. What it checks is that `sound` applied to an axiom has the right type, which says nothing about whether the formula is a tautology.

So the pull request's sentence "same checker, same soundness theorem, so the proofs mean the same thing" is false. The statements are the same; the evidence is not. A proof by `decide_prop` rests on the kernel and the standard axioms. A proof by `decide_prop_fast` rests, in addition, on the compiled code of `Formula.taut` and on everything that produced and ran it: the compiler, the interpreter or native code, and the runtime (lessons 12-05 and 41-05). A bug in any of them, or an `@[implemented_by]` on a function `taut` calls, would turn a `false` into a proof.

**The fix:** give the kernel the evaluation back.

```lean
elab "decide_prop_fast" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let (f, atoms) ← (reify target).run #[]
  if f.taut atoms.size then
    let env ← mkListLit (Expr.sort Level.zero) atoms.toList
    goal.assign (mkApp3 (mkConst ``sound) env (toExpr f) (← mkEqRefl (toExpr true)))
    replaceMainGoal []
  else
    throwError m!"decide_prop_fast: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:{indentExpr target}\natoms: {atoms.toList}"
```

The `if` runs `taut` at meta level, as compiled code, only to decide whether to try; the proof term the kernel checks contains `Eq.refl true`, and the kernel evaluates `taut` again to accept it. The four theorems need no change. Running the procedure behind `decide` with `kernel := true` instead of `native := true` is an honest fix too: it also leaves the evaluation to the kernel.

**A model review comment:**

> The four proofs now rest on one extra axiom each (`./prove axioms` shows a `_native.native_decide` axiom next to the standard three), which asserts `taut n f = true` because compiled code said so; the kernel no longer evaluates `taut`, so the proofs trust the compiler and runtime, not only the kernel, and are not the same evidence as `decide_prop`'s. I changed the side condition back to `Eq.refl true`, so the kernel computes `taut` before it accepts the proof, and the theorems are back within the standard axioms. If `decide_prop` is too slow on wide formulas, please measure it (heartbeats, lesson 42-01) and look at a faster checker the kernel can still run, rather than a checker the kernel cannot see.

**How to catch this next time:** run `./prove axioms` on every reflective proof and look for any name beyond the standard three. A reflective tactic is only as trustworthy as whoever evaluates its checker; when a pull request changes that, the axiom list changes with it.
