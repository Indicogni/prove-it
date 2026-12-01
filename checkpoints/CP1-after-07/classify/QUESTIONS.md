---
id: CP1-classify
tier: checkpoint
minutes: 20
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1: classify

Ten short questions. Answer each one in your own notes before you open the answer key, and do not
run anything: the point is to see what you can tell by reading. For a choice, write the letter
and one line saying why. Then compare with
`solutions/checkpoints/CP1-after-07/classify/ANSWERS.md`.

The questions use these definitions. `s` is any retry schedule, `s : Nat → Nat`.

```lean
def backoff (k : Nat) : Nat := 3 * k + 2      -- the wait before retry k
def Covers (t w : Nat) : Prop := w ≤ t         -- a timeout of t seconds covers a wait of w
def count (k : Nat) : Nat := k                 -- k seconds before retry k

structure Retry where                          -- one retry: its number and its wait
  attempt : Nat
  wait : Nat
```

---

**1.** For each expression, is it a statement (its type is `Prop`), a Boolean value (its type is
`Bool`), or a type of data (its type is `Type`)?

- (a) `decide (3 ∣ 12)`
- (b) `3 ∣ 12`
- (c) `Nat → Bool`

---

**2.** With nothing else in the context, which first move fits the shape of the goal
`¬ ∃ k : Nat, count k = 5 ∧ count k = 6`?

- A. `exists 0`
- B. `rintro ⟨k, h5, h6⟩`
- C. `exfalso`
- D. `left`

---

**3.** With `n : Nat`, `xs : List Nat` and `r : Retry` unknown, which of these does `rfl` prove
as written?

- (a) `n * 0 = 0`
- (b) `0 * n = 0`
- (c) `[] ++ xs = xs`
- (d) `n + 1 = Nat.succ n`
- (e) `{ r with wait := 5 }.attempt = r.attempt`

---

**4.** Servers and requests are numbered, and `Serves v r` says that server `v` can serve request
`r`. A requirement says: "Every request has some server that can serve it, possibly a different
one for each request." Which statement says that?

- A. `∃ v : Nat, ∀ r : Nat, Serves v r`
- B. `∀ r : Nat, ∃ v : Nat, Serves v r`
- C. `∀ v : Nat, ∀ r : Nat, Serves v r`
- D. `∃ v : Nat, ∃ r : Nat, Serves v r`

---

**5.** The context holds `h0 : Covers 5 (s 0)` and `h1 : Covers 5 (s 1)`. The goal is
`Covers 5 (s 0) ∧ Covers 5 (s 1)`. You type `constructor`, then `exact h1`. What happens?

- A. `exact h1` closes the second goal, and `exact h0` is still needed for the first.
- B. Lean reports a type mismatch: `exact h1` meets the first goal, `Covers 5 (s 0)`.
- C. Lean picks the goal that `h1` matches, so the order of the two lines does not matter.
- D. `exact h1` closes both goals, because each one is a `Covers 5 …` statement.

---

**6.** Same question as 1, for four new expressions:

- (a) `backoff 3 == 11`
- (b) `∀ k : Nat, ¬ backoff k = 10`
- (c) `List Nat`
- (d) `backoff 3 = 11`

---

**7.** `a b : Nat` and `s : Nat → Nat`. The goal is `s (a + b) = s (b + a)`. You type
`rw [Nat.add_comm]`, where `Nat.add_comm` says `n + m = m + n` for all `n` and `m`. What is
left?

- A. `s (b + a) = s (a + b)`: both sums turned round.
- B. Nothing: the goal is closed.
- C. `s (b + a) = s (b + a)`, which still needs `rfl`.
- D. An error: `rw` cannot rewrite inside the argument of a function.

---

**8.** The context holds `h : ∃ k : Nat, backoff k = 21` and the goal is `False`. What is the
first move, and why does the goal have a proof at all?

---

**9.** `R` is any relation between two numbers, `R : Nat → Nat → Prop`. Two statements:

- P: `∃ m : Nat, ∀ n : Nat, R m n`
- Q: `∀ n : Nat, ∃ m : Nat, R m n`

Which of these is right, whatever `R` is?

- A. P and Q say the same thing, so each implies the other.
- B. P implies Q, and Q does not imply P in general.
- C. Q implies P, and P does not imply Q in general.
- D. Neither implies the other.

---

**10.** Take `k : Nat` unknown, and suppose that after `unfold backoff` you face
`3 * k + 2 = 2 + 3 * k`. Which of `rfl`, `rw [Nat.add_comm]` and `omega` close it on its own?
And which of them close `backoff 4 = 14`?
