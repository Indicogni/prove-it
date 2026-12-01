<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-ai1 · Answer

**Verdict: flawed** (`hallucinated-lemma`: the lemma exists, but the statement the assistant gives for it does not; revealed by an elaboration error).

**Evidence.**

- `./prove check 07-ai1` reports a type mismatch at the assistant's line (`generated/out/07-equality/ai/1-hallucinated-lemma/ZeroPlusRule.txt`). After "has type" comes the statement of `Nat.add_zero e.eval`, which is `e.eval + 0 = e.eval`; after "but is expected to have type" comes the goal, `0 + e.eval = e.eval`. The zero is on the other side.
- `demos/PrintEquality.lean` pins both cards: `Nat.add_zero (n : Nat) : n + 0 = n` and `Nat.zero_add (n : Nat) : 0 + n = n`. The assistant's message says `Nat.add_zero` states `0 + n = n`; the card contradicts it. The names read as the convention of 07-02 says: the name spells the left side, so `add_zero` is "something plus zero" and `zero_add` is "zero plus something".
- What the assistant got right: the plan. `show` unfolds `eval` on the sum to an equation about natural numbers, and one library lemma about adding zero finishes it. What it got wrong: which lemma, what that lemma states, and the claim that the file builds ("No … `sorry`, no extra axioms" describes a file that was never run).

**The fix.** Inside the GAP region:

```lean
  rw [Nat.zero_add]
```

`exact Nat.zero_add e.eval` is an equally honest repair: it hands over the lemma whose statement is the goal.

**What the fix still does not establish.** The theorem says the rule keeps the value of an expression of the shape `Expr.add (Expr.num 0) e`. It says nothing about the optimiser's code that finds such nodes and replaces them, nor about rules applied inside larger expressions.
