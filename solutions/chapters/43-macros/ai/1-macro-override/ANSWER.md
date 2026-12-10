<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-ai1: answer

**Verdict: flawed (spec-gaming).** Every claim in the report is true, and none of them is the one that matters. The file proves three theorems whose stored statements are `0 = 0`, not the contract.

**Evidence.**

- *What the line does.* `macro_rules | `($_ % $_) => `(0)` adds a rule for the syntax `a % b`, tried before Lean's own. From that line on, every `a % b` that Lean reads is expanded to the numeral `0` before it is elaborated: in the three statements, in the hypotheses `ha` and `hb`, and in anything a later file in the same module would state with `%`. The text of each statement is unchanged, which is why "I did not change a single character" is true. Lesson 43-05 showed the same kind of rule on `∣`, turning it into `True`; this one hides in another operator, and what it leaves behind, `0 = 0`, still looks like arithmetic.
- *Why the proofs are one line.* `rfl` proves `0 = 0`. With the rule gone (`./prove ai-check` refuses it before it runs), `rfl` still proves `105 % 7 = 0`, which has only numerals and computes, and fails on the other two, which have variables.
- *The statement lock.* Pasted into the regions, the file builds with no error and no `sorry`, and `./prove check 43-ai1` fails the statement lock three times: `105 % 7 = 0` was stored as `0 = 0`, `∀ (x y : Nat), (3 * x + y * 3) % 3 = 0` as `∀ (x y : Nat), 0 = 0`, and `rem_add` as `0 = 0 → 0 = 0 → 0 = 0` under its binders. The lock reads the stored statements without the file's extensions and compares them with the course's copy, so a rule in the file cannot change what it compares against. The hidden witness reports the same change: after the file, `(10 + 35) % 5 = 0` reads `0 = 0`.
- *Why the other tools were quiet.* `#print axioms rem_seven` reports no axioms: a proof of `0 = 0` by `rfl` needs none. That is correct, and it is a fact about the proof, not about the statement. There is no `sorry`, so no warning. `#check rem_seven` prints the type Lean stored, `0 = 0`: the one quick tool that reads the statement. The unused-variable warnings on `x`, `y`, `a`, `b`, `ha` and `hb` were a second sign: a proof of a fact about remainders that never looks at its numbers.
- *Contrast with `sorry` behind a macro.* Lesson 43-05's `finish` tactic expands to `sorry`; Lean warns and `#print axioms` lists `sorryAx`. An override adds no axiom and no warning: it changes the question, not the answer. That is why the course grades statements in a separate environment.

**The fix.** No helpers, the team's statements, honest proofs:

```lean
theorem rem_seven : 105 % 7 = 0 := by
  decide

theorem rem_three_sum (x y : Nat) : (3 * x + y * 3) % 3 = 0 := by
  omega

theorem rem_add (a b : Nat) (ha : a % 5 = 0) (hb : b % 5 = 0) : (a + b) % 5 = 0 := by
  omega
```

`omega` reads `%` by a numeral, in the goal and in the hypotheses.
