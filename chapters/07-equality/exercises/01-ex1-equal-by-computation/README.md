---
id: 07-01-ex1
tier: warm-up
minutes: 5
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Equal by computation

Four equations that hold by computation alone. The first, `add_zero_free`, is worked for you: `0` sits on the right of `+`, so the first line of the definition applies and `rfl` checks the rest. Fill the three GAPs.

1. `add_two`: `n + 2 = n + 1 + 1`. The number on the right of `+` is known, so the computation can go ahead. Ask Lean to check that both sides reach the same thing.
2. `peano_add_one`: Peano's addition from chapter 02, with `1` written as `MyNat.succ MyNat.zero`. First replace `MyNat.add` by its definition with `unfold MyNat.add`, and read the goal in the Infoview: which row of the `match` applied? Then close it. Lean prints `MyNat.add m k` as `m.add k`; it is the same term. The check asks for `unfold` here, because `rfl` alone would hide the step.
3. `mul_zero_free`: `n * 0 = 0`. Multiplication also looks at its second number. Restate the goal with `change` as the statement it computes to, then close it. The check asks for `change` here.

File: `chapters/07-equality/exercises/01-ex1-equal-by-computation/ByComputation.lean`

Done when: `./prove check 07-01-ex1` prints "goal met: pass".
