---
id: capstone-stack-vm-stretch
tier: capstone
minutes: 60
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Stretch: `let` in the rule language

This part is optional: the capstone passes without it.

The business team writes the same subexpression twice in a rule and asks for a name: `let subtotal := items * 150 in if subtotal < 1000 then subtotal else 1000`. A `let` gives a value a name for the rest of the rule. `LetBindings.lean` adds it to the language as `Expr.letIn x a b`, "let `x` be the value of `a` in `b`", and `eval` evaluates `b` with the pair `(x, value of a)` in front of the request's fields, where `lookup` finds it first.

The machine needs two more instructions. `bind x` takes the value on top of the stack and puts `(x, value)` in front of the fields; `unbind` removes the front pair again. So the machine's state is now a pair, the fields and the stack, and `exec` takes and returns both. The compiler turns `letIn x a b` into the code of `a`, then `bind x`, then the code of `b`, then `unbind`.

File: `capstones/stack-vm/stretch/LetBindings.lean`

1. **`compile_exec`.** The statement now says what happens to the fields too: the code of `e`, followed by any `rest`, run on any fields `env` and any stack, does what `rest` does on the **same** fields with the value of `e` pushed. Before you start: which variables must the induction generalize now? In the `letIn` case, the code of `b` runs on different fields from the ones the statement starts with. The four cases of part `vm` go through as before, with `env` generalized as well.
2. In the `letIn` case, `simp only [compile, List.append_assoc, iha]` runs the code of `a`. The next instruction is `bind x`, and one step of `exec` is a computation. `show` lets you write the goal as Lean would compute it, with the code of `b` in front and the new fields; then the hypothesis for `b` applies with those fields, and `unbind` computes.
3. **`compile_correct`.** As in part `vm`.
4. Run `./prove check capstones/stack-vm/stretch`.

Further, ungraded: extend `optimize` to `letIn`. Folding a `let` whose bound value is a constant means replacing the name by the constant inside the body, which is substitution, and substitution has to stop where an inner `let` binds the same name again. State what your optimizer must keep, as in part `fold`, before you write it.

Done when: `./prove check capstones/stack-vm/stretch` prints "goal met: pass" for `LetBindings.lean`.
