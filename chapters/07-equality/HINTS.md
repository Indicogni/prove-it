<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 07 · Equality: computing versus proving

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the kind of equality the goal needs (by computation, or by a proven equation) and the move that supplies it: `rfl`, `change` or `unfold` (07-01), `rw` (07-02, 07-03), `funext` (07-04), `calc` or `omega` (07-05).
- **Hint 3** gives the first line, or the name of the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 07-01 · Why `n + 0` reduces and `0 + n` does not

### 07-01-ex1 hint 1
`add_two`: adding `2` to `n` gives the same number as adding `1` twice. `peano_add_one`: in Peano's numbers, `m + 1`, with `1` written `succ zero`, is the successor of `m`. `mul_zero_free`: `n` times `0` is `0`.

### 07-01-ex1 hint 2
All three are equal by computation: the number the definition looks at, on the right of `+`, `MyNat.add` or `*`, is known. `rfl` checks such an equation. In `peano_add_one`, `unfold MyNat.add` first shows the row of the `match` that applies; in `mul_zero_free`, `change` first states what `n * 0` computes to.

### 07-01-ex1 hint 3
`add_two` is one line: `rfl`. `peano_add_one` starts `unfold MyNat.add`; read the goal it leaves, then finish with `rfl`. `mul_zero_free` starts `change 0 = 0`.

### 07-01-ex1 hint 4
The full solution is `solutions/chapters/07-equality/exercises/01-ex1-equal-by-computation/ByComputation.lean`.

### 07-01-ex2 hint 1
Each theorem says that an optimiser rule keeps the value of an expression: the tree before the rule and the tree after it evaluate to the same number, for every `e` (or every `a` and `b`).

### 07-01-ex2 hint 2
Unfold `eval` in your head, one line per constructor, then the lines of `+` and `*`. In `eval_mul_zero` and `eval_fold_add` both sides reach the same term, so the equation is equal by computation and `rfl` checks it. In `eval_zero_add_of` the supplied `change` line shows where the computation stops, `0 + e.eval`. That goal is equal by proof, and the proof is the hypothesis `hz`, used at one number.

### 07-01-ex2 hint 3
The first two GAPs are `rfl`. The third is one line that starts `exact hz`, followed by the number `hz` should be used at: the thing on the right of `0 +` in the goal.

### 07-01-ex2 hint 4
The full solution is `solutions/chapters/07-equality/exercises/01-ex2-the-free-optimiser-rules/FreeOptimiserRules.lean`.

### 07-01-ex2m hint 1
`dvd_zero_free'`: every number divides `0`. `dvd_mul_free`: `a` divides any multiple `a * b`. `dvd_self_of`: every number divides itself, using the fact `hone` that `n = n * 1` for every `n`.

### 07-01-ex2m hint 2
Each goal is `x ∣ y`, which means `∃ c, y = x * c`, so the first move names the witness `c` with `exists`. After that Lean tries to close `y = x * c` itself. In the first two, the right witness makes that equation equal by computation, and nothing more is needed. In `dvd_self_of` the equation that is left, `d = d * 1`, is true but stuck, because `d * 1` computes only as far as `0 + d`; it is equal by proof, and `hone` is the proof.

### 07-01-ex2m hint 3
The witnesses are `0`, `b` and `1`. The last proof needs a second line after `exists 1`: it uses `hone` at one number, the one the goal is about.

### 07-01-ex2m hint 4
The full solution is `solutions/chapters/07-equality/exercises/01-ex2m-divisibility-for-free/DivisibilityForFree.lean`.

### 07-01-st hint 1
The teammate's goal says the tree `e * 1` evaluates to the same number as `e`. `rfl` refused it. The question is how far the left side computes before it stops, and which fact finishes the job.

### 07-01-st hint 2
Compute the left side one definition at a time: the `mul` line of `eval` gives `e.eval * (Expr.num 1).eval`, and the `num` line gives `e.eval * 1`. Then `*` looks at its second number, `1`, which is `0 + 1`. Keep going until the definition of `+` needs a number nobody has computed. That stuck term is the answer, and the goal is equal by proof from there on, with `hz` as the proof.

### 07-01-st hint 3
`e.eval * 1` becomes `e.eval * 0 + e.eval`, and `e.eval * 0` becomes `0`. The proof is one line that starts `exact hz`.

### 07-01-st hint 4
The full solution is `solutions/chapters/07-equality/exercises/01-st-what-the-left-side-computes-to/LeftSideComputes.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 07-01 check your explanation
**A good answer, for 07-01-ex2 (the free optimiser rules):**

- *What I proved, and why the statement says what I meant:* "The rules `e * 0 ⇒ 0` and constant folding keep the value of every expression, and so does `0 + e ⇒ e`, given that `0 + n = n` for every `n`. Each statement compares `eval` before and after the rule, with `e` (or `a` and `b`) arbitrary, so it covers every subexpression the rule could meet."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hz`, the third rule has no proof inside this lesson: its left side stops at `0 + e.eval`. If `+` took apart its first number instead, the third rule would compute and `e + 0 ⇒ e` would get stuck."
- *What this proof does not establish:* "That an optimiser's code applies these rules correctly, or anything about `hz`, which these proofs assume. It is about `Nat`, with no overflow."

**A good answer, for 07-01-ex2m (divisibility for free):**

- *What I proved:* "Every `d` divides `0`, `a` divides `a * b`, and every `d` divides itself, given that `n = n * 1` for every `n`. The witnesses are `0`, `b` and `1`."
- *What breaks it:* "Without `hone`, the last proof is stuck at `d = d * 1`, which computes only to `0 + d`. With the witness `1` in the first theorem, the goal `0 = d * 1` is false for `d = 1`."
- *What it does not establish:* "Anything about `Int`, or about `hone` itself, which the theorem assumes."

**A weak answer:** "`rfl` worked on two of them and the third needed `exact`."

**Why it is weak:** it names tactics, not the reason. It never says which equations hold by computation and why, or what the third proof assumes.

## 07-02 · `rw` is find-and-replace with a proven equation

### 07-02-ex1 hint 1
`add_zero_comm`: `a + b` with a zero added equals `b + a`. `back`: knowing `a = b`, show `b + 1 = a + 1`. `turn`: knowing `a = 2 * b`, show the same equation written the other way round.

### 07-02-ex1 hint 2
Each goal is an equation, and each is equal by proof, not by computation, so the move is `rw` with an equation whose left side is in the goal's text. A library rule's name spells its left side: the rule for `n + 0` is `Nat.add_zero`, the rule that swaps a sum is `Nat.add_comm`. A hypothesis such as `h : a = b` is a rule too. For a goal whose sides are the wrong way round, `symm` turns it round.

### 07-02-ex1 hint 3
`add_zero_comm` is `rw [Nat.add_zero, Nat.add_comm]`, in that order: with `Nat.add_comm` first, its first match is the whole left side, and the result `0 + (a + b) = b + a` has no `?n + 0` left. `back` is `rw [h]` (or `rw [← h]`). `turn` starts with `symm`.

### 07-02-ex1 hint 4
The full solution is `solutions/chapters/07-equality/exercises/02-ex1-rewrite-chains/RewriteChains.lean`.

### 07-02-ex2 hint 1
`eval_mul_one`: multiplying an expression's value by one gives the value back. `eval_add_left_comm`: `a + (b + c)` and `b + (a + c)` have the same value, for any three expressions.

### 07-02-ex2 hint 2
The supplied `show` already put the arithmetic in the goal's text, so each GAP is a `rw` list. Find the library rule whose left side is in the text: for `e.eval * 1` that is a rule named with `mul` then `one`. For the second goal, plan three moves on the left side only: move the brackets so `a.eval` and `b.eval` sit together, swap that pair, move the brackets back. `←` uses a rule from right to left.

### 07-02-ex2 hint 3
`eval_mul_one` is `rw [Nat.mul_one]` (`Nat.one_mul` looks for `1 * ?n` and fails). `eval_add_left_comm` starts `rw [← Nat.add_assoc, …]`. Give the swap its arguments, `Nat.add_comm a.eval b.eval`: without them its first match is the whole left side, and the goal becomes `c.eval + (a.eval + b.eval) = b.eval + (a.eval + c.eval)`, where `Nat.add_assoc` finds nothing.

### 07-02-ex2 hint 4
The full solution is `solutions/chapters/07-equality/exercises/02-ex2-swap-and-drop/SwapAndDrop.lean`.

### 07-02-ex2m hint 1
`dvd_mul_left`: `b * a` is a multiple of `a`. `scaled_multiple`: if `a` is `d` times `k`, then `c` times `a` is `d` times `k * c`.

### 07-02-ex2m hint 2
`a ∣ n` means `∃ c, n = a * c`, so the first theorem starts by naming the factor with `exists`. After that, and in the second theorem, the goals are equations of products that are equal by proof: rewrite with a hypothesis and with the library rules for products, `Nat.mul_comm` (swap) and `Nat.mul_assoc` (move the brackets).

### 07-02-ex2m hint 3
`dvd_mul_left` is `exists b`, then `rw [Nat.mul_comm]`. `scaled_multiple` starts `rw [hk, …]`; after it the goal is `c * (d * k) = d * (k * c)`. `Nat.mul_comm c` moves `c` to the end of the left side.

### 07-02-ex2m hint 4
The full solution is `solutions/chapters/07-equality/exercises/02-ex2m-multiples-by-rewriting/MultiplesByRewriting.lean`.

### 07-02-st hint 1
The teammate wants `d ∣ b`: `b` is `1 * a`, and `a` is `d * k`, so `b` is `d` times `k`. Their rewrite list has three rules. Find the one Lean could not use.

### 07-02-st hint 2
A rewrite fails when the rule's left side, its pattern, is not in the goal's text at that moment. The error names the pattern it looked for and prints the goal it searched. Compare the two, then find the rule whose name spells what the goal does contain.

### 07-02-st hint 3
The last rule fails. The goal it searched is `1 * (d * k) = d * k`: there is a `1 * …` in it, and no `… * 1`. Your list is `rw [hb, hk, …]` with the rule for `1 * n` at the end.

### 07-02-st hint 4
The full solution is `solutions/chapters/07-equality/exercises/02-st-the-pattern-that-is-not-there/PatternNotThere.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 07-02 check your explanation
**A good answer, for 07-02-ex2 (swap and drop):**

- *What I proved, and why the statement says what I meant:* "The optimiser rules `e * 1 ⇒ e` and `a + (b + c) ⇒ b + (a + c)` keep the value of every expression: for every `e`, `a`, `b`, `c` the two sides have the same `eval`. That is what sound means for a rewrite rule."
- *Which hypothesis or definition, if changed, breaks it:* "The definition of `eval`: if `Expr.mul` evaluated to `a.eval + b.eval`, the first rule would be false (`e.eval + 1 ≠ e.eval`). The proofs rest on `Nat.mul_one`, `Nat.add_assoc` and `Nat.add_comm`."
- *What this proof does not establish:* "Anything about an optimiser that stores numbers in fixed-width integers, or that the optimiser applies the rules correctly; only that each rule, on its own, keeps the value over `Nat`."

**A good answer, for 07-02-ex2m (multiples by rewriting):**

- *What I proved:* "`a` divides `b * a`; and if `a = d * k`, then `c * a = d * (k * c)`, so a multiple of `d` times anything is a multiple of `d`."
- *What breaks it:* "Without `hk` the second statement is false: with `a = 1`, `d = 2`, `c = 1`, `k = 1` it says `1 = 2`. The proofs use commutativity and associativity of `*` on `Nat`."
- *What it does not establish:* "Anything about `Int` or about division; and the second theorem names the factor `k * c` but does not state the result with `∣`."

**A weak answer:** "I used rw with the right lemmas until the goal closed."

**Why it is weak:** it names the tool, not the claim. It does not say which rules carry the proof, what the statement means for the optimiser or for divisibility, or what is left out.


## 07-03 · `rw … at`, and the dagger it leaves

### 07-03-ex1 hint 1
`forward_once` and `forward_once_rwa`: you know `n` is `m + 3`, and `n + 2 = 10`; show `m + 3 + 2 = 10`. `three_at_once`: you know `a = b`, `a + 0 = c` and `c = 5`; show `b = 5`.

### 07-03-ex1 hint 2
Each goal is one of the hypotheses with some names replaced. Rewrite that hypothesis, forward, with `rw [eq] at hyp`, until it says exactly what the goal says, then hand it over (`worked` in the same file). `rwa [eq] at hyp` does both in one line: it rewrites `hyp`, then closes the goal with `hyp` itself, so the rewritten `hyp` must be the goal.

### 07-03-ex1 hint 3
`forward_once` starts `rw [hm] at hn`; `forward_once_rwa` is `rwa [hm] at hn`. In `three_at_once`, one line rewrites `h1` with three equations in order: `rw [Nat.add_zero, h, h2] at h1`.

### 07-03-ex1 hint 4
The full solution is `solutions/chapters/07-equality/exercises/03-ex1-rewrite-a-hypothesis/RewriteAHypothesis.lean`. Compare it with `fwd`, `fwd_rwa` and `fwd_two` in `examples/RwAtForward.lean`.

### 07-03-ex2 hint 1
`slot_lt_of_size`: a slot of a buffer with `size` places, where `size` is `2 * half`; show that its index is below `2 * half`. `slot_last`: the buffer has 16 places and the slot is at index 15; show that one past the index is the size.

### 07-03-ex2 hint 2
The slot already carries a proof, `s.inRange : s.index < size`. In `slot_lt_of_size`, change the goal so that it says `size` where it now says `2 * half`; the equation `h`, used from right to left, does that. Do not rewrite `s`: `rw [h] at s` makes a new slot and leaves the one the goal is about as `s✝` (lesson 07-03). In `slot_last`, rewrite the goal, not `hs`: `rw [h] at hs` is refused, because `size` hides inside `s.index`. The goal holds `s.index` too, so `rw [h, hs]` on the goal is refused the same way (`demos/HiddenSizeMotive.lean` pins both). Remove `s.index` first: which equation does that?

### 07-03-ex2 hint 3
`slot_lt_of_size` starts `rw [← h]`, then `exact s.inRange`. `slot_last` is one line, `rw [hs, h]`: `hs` first removes `s.index`, then `h` can replace `size`, and the closing `rfl` of `rw` finishes `15 + 1 = 16`, which is arithmetic on numerals. Do not add an `rfl` line after it: there is no goal left.

### 07-03-ex2 hint 4
The full solution is `solutions/chapters/07-equality/exercises/03-ex2-the-buffer-slot/BufferSlot.lean`. Compare `slot_lt_of_size` with the buffer slot in lesson 07-03 (`examples/RingSlot.lean`).

### 07-03-ex2m hint 1
`residue_lt`: a residue modulo `n`, where `n` is 12; show that its value is below 12. `residue_last`: the residue is 11; show that one more is the modulus.

### 07-03-ex2m hint 2
The residue already carries a bound, `r.lt : r.val < n`. In `residue_lt`, change the goal so that it says `n` where it now says `12`; the equation `h`, used from right to left, does that. Do not rewrite `r`: `rw [h] at r` makes a new residue and leaves the one the goal is about as `r✝` (lesson 07-03). In `residue_last`, rewrite the goal, not `hr`: `rw [h] at hr` is refused, because `n` hides inside `r.val`, as `size` hides inside `s.index` in `demos/HiddenSizeMotive.lean`. The goal holds `r.val` too, so `rw [h, hr]` on the goal is refused the same way. Remove `r.val` first: which equation does that?

### 07-03-ex2m hint 3
`residue_lt` starts `rw [← h]`, then `exact r.lt`. `residue_last` is one line, `rw [hr, h]`: `hr` first removes `r.val`, then `h` can replace `n`, and the closing `rfl` of `rw` finishes `11 + 1 = 12`, which is arithmetic on numerals. Do not add an `rfl` line after it: there is no goal left.

### 07-03-ex2m hint 4
The full solution is `solutions/chapters/07-equality/exercises/03-ex2m-the-clock-residue/ClockResidue.lean`. Compare `residue_lt` with the clock residue in lesson 07-03 (`examples/ClockDay.lean`).

### 07-03-st hint 1
In the demo, follow the goal and the slots step by step. Before the rewrite there is one slot; after it, count the slots in the context and see which one the goal names. For your proof: show that the index of `s` is below 32, knowing `32 = size`.

### 07-03-st hint 2
A dagger after a rewrite means the old hypothesis could not be removed, because something still mentions it. Find the line after which the goal starts naming `s✝`: that is your first answer, and the goal then mentions the old slot. In your proof, leave `s` alone and rewrite the goal; mind which side of `h` is `32`.

### 07-03-st hint 3
The stale line is `rw [← h] at s` (anchor `t1`). `h` says `32 = size`, so `rw [h]` (left to right, no arrow) turns the goal's `32` into `size`; then `exact s.inRange`. With the arrow, `rw [← h]` on the goal looks for `size` and finds the one hidden inside `s.index`, so it fails with "motive is not type correct" (`demos/HiddenSizeMotive.lean` pins it).

### 07-03-st hint 4
The full solution is `solutions/chapters/07-equality/exercises/03-st-the-slot-left-behind/SlotLeftBehind.lean`, with its `ANSWERS.toml`. The model answer is `EXPLAIN.md` in the same folder.

### 07-03 check your explanation
**A good answer, for 07-03-ex2 (the buffer slot):**

- *What I proved, and why the statement says what I meant:* "If a buffer has `2 * half` places, every slot's index is below `2 * half`; and if it has 16 places, the slot at index 15 is the last one: one past it is the size. The first statement says `2 * half`, not `size`, so it is about the buffer's real capacity, as the configuration gives it."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h`, nothing ties `size` to `2 * half` and the first claim is false for a larger buffer. If `Slot` had no `inRange` field, nothing would bound the index at all. In `slot_last`, without `hs` the index could be anything below 16."
- *What this proof does not establish:* "That the buffer's size really is `2 * half` or 16 (the equations are assumed), or that the buffer code builds its slots correctly: a slot's range proof is checked when the slot is built, and the theorems only read it."

**A good answer, for 07-03-ex2m (the clock residue):**

- *What I proved:* "On a clock of `n = 12` hours, every residue is below 12, and the residue 11 is the last: 11 + 1 is the modulus."
- *What breaks it:* "Without `h` the first claim fails for a residue modulo 24, say 20. Without `hr` the second fails for any residue other than 11. The bound comes from the field `lt` of `Residue`."
- *What it does not establish:* "Anything about adding residues or reducing a number modulo 12: `Residue` here is a value with a bound, and no arithmetic modulo `n` is defined."

**A weak answer:** "I rewrote with h and then used the range proof."

**Why it is weak:** it names moves, not the claim. It does not say why the goal, not the slot, had to be rewritten, which hypothesis supplies the bound, or what the theorem assumes.

## 07-04 · The binder fence

### 07-04-ex1 hint 1
`times_one_fun`: multiplying the input by one, or returning it, gives the same function. `mul_one_add_zero_all`: for every number `x`, `x * 1 + 0` is `x`. `ext_of_pointwise`: if two functions agree at every input, they are equal.

### 07-04-ex1 hint 2
Each equation hides behind a binder, so `rw` cannot reach it yet. A goal `f = g` between functions opens with `funext`, which names an input and leaves the two outputs at that input (figure I17 in 07-04). A goal `∀ x, …` opens with `intro`, from lesson 04-03. After that, rewrite with the 07-02 facts named in the README, one at a time, and read the goal after each.

### 07-04-ex1 hint 3
`times_one_fun` starts `funext x`; `mul_one_add_zero_all` starts `intro x`; `ext_of_pointwise` starts `funext x`, and then the goal is `h` at `x`. If `rw [Nat.mul_one]` alone leaves `x + 0 = x` open in `mul_one_add_zero_all`, the closing `rfl` of `rw` did not compute `x + 0` (07-02): rewrite with `Nat.add_zero` as well.

### 07-04-ex1 hint 4
The full solution is `solutions/chapters/07-equality/exercises/04-ex1-name-the-variable-first/NameTheVariable.lean`. Compare `times_one_fun` with `zero_add_fun` in `examples/FunctionsEqual.lean`.

### 07-04-ex2 hint 1
Multiplying every price by one on the left, and adding nothing, gives back the list you started with. First show that the two functions inside `List.map` are the same function; then use that.

### 07-04-ex2 hint 2
The arithmetic sits behind `fun p =>`, so a rewrite on the main goal finds no occurrence. Inside the `have`, the goal is an equation between two functions: open it with `funext`, as in 07-04. Then the goal is about one number `p`: which rule removes `0 + _`, and which removes `1 * _`? After the `have`, `hf` is an equation whose left side is the whole function, which `rw` can match because it mentions no outside bound name.

### 07-04-ex2 hint 3
Gap `g1` is `funext p`, then `rw [Nat.zero_add, Nat.one_mul]` (either order works: the two rules touch different parts). Gap `g2` is one rewrite with `hf`.

### 07-04-ex2 hint 4
The full solution is `solutions/chapters/07-equality/exercises/04-ex2-the-price-map/PriceMap.lean`. Compare it with `price_map` in `examples/FunctionsEqual.lean`, the code half of the lesson's pair.

### 07-04-ex2m hint 1
`seq_double`: the n-th term of the first sequence is `n * 2`, of the second `n + n`; they agree for every `n`. `seq_consecutive_product`: the n-th term `(n + 1) * n` equals `n * n + n` for every `n`.

### 07-04-ex2m hint 2
An equation between two sequences is an equation between two functions, so it opens with `funext`, which names the index. Then it is algebra with the 07-02 facts: put the `2` where `Nat.two_mul` expects it, or put the sum where `Nat.mul_add` expects it (on the right of `*`) and multiply out. Read the goal after each rewrite.

### 07-04-ex2m hint 3
Both start `funext n`. `seq_double` continues `rw [Nat.mul_comm, Nat.two_mul]`; `seq_consecutive_product` continues `rw [Nat.mul_comm, Nat.mul_add]` and then the fact that removes `* 1`.

### 07-04-ex2m hint 4
The full solution is `solutions/chapters/07-equality/exercises/04-ex2m-the-doubling-sequence/DoublingSequence.lean`. Compare it with `double_seq` in `examples/FunctionsEqual.lean`, the math half of the lesson's pair.

### 07-04-st hint 1
Read the goal in the teammate's message, after `funext base`: is it an equation between numbers, or still between functions? Where is the only `0 + fee`, and which part of the goal introduces that `fee`?

### 07-04-st hint 2
`rw` fills the hole of its pattern with a term from the goal's context. Compare the context printed in the message with the names inside the goal: `base` is in the context now, but which name is still bound inside the goal? `funext` can name more than one input.

### 07-04-st hint 3
`fee` is bound by `fun fee =>`, which `funext base` did not open; the context holds only `base`. The gap is `funext base fee`, then `rw [Nat.zero_add]`.

### 07-04-st hint 4
The answer and the full solution are under `solutions/chapters/07-equality/exercises/04-st-the-rewrite-behind-the-fence/`: `ANSWERS.toml`, `RewriteBehindFence.lean` and the model answer `EXPLAIN.md`.

### 07-04 check your explanation
**A good answer, for 07-04-ex2 (the price map):**

- *What I proved, and why the statement says what I meant:* "Mapping `fun p => 0 + 1 * p` over any list of natural numbers gives the same list as mapping `fun p => p`. Both sides of the statement are the same list operation with two functions, so it says what I meant: the pricing step changes no price."
- *Which hypothesis or definition, if changed, breaks it:* "If the step multiplied by 2, or added a discount of 1, the two functions would differ at almost every price, and the statement would be false. The proof rests on `Nat.zero_add`, `Nat.one_mul` and `funext`: equal outputs at every input make equal functions."
- *What this proof does not establish:* "Anything about prices stored as fixed-width integers, or about the real pricing code: the statement is about `Nat` and `List.map`. Its axiom list holds the one that `funext` rests on."

**A good answer, for 07-04-ex2m (the doubling sequence):**

- *What I proved:* "The sequence n·2 is the sequence n + n, and the sequence n(n + 1) is the sequence n² + n, term by term, for natural numbers."
- *What breaks it:* "Change `n + n` to `n + 2` and the first is false at every n but 2. The proofs use `funext` to reduce each sequence equation to its n-th term, then `Nat.mul_comm` and `Nat.two_mul`, or `Nat.mul_add` and `Nat.mul_one`."
- *What it does not establish:* "Anything over the integers or the reals; and the equality of sequences rests on function extensionality, an axiom-backed theorem in Lean."

**A weak answer:** "I used funext and then rw, and it worked."

**Why it is weak:** it names moves, not the claim; it does not say why `rw` alone failed (the bound name) or what the statement leaves out.

## 07-05 · Proofs by calculation, and a first arithmetic closer

### 07-05-ex1 hint 1
`chain3`: you are given `a = b`, `b = c` and `c = d`, and the chain walks from `a` to `d` one equation at a time. `zero_one_swap`: the chain tidies `a + 0 + b * 1` into `b + a`, one change per link: first the `+ 0` goes, then the `* 1`, then the two sides of the sum swap.

### 07-05-ex1 hint 2
Each GAP proves only its own link, never the whole theorem. In `chain3` the `calc` is a term, so a reason is a term whose type is exactly that link: look for a hypothesis with that type. In `zero_one_swap` each reason is one `rw` with a library equation from lesson 07-02 whose left side appears in that link.

### 07-05-ex1 hint 3
`g1` is `h1`. The library equations for `zero_one_swap` are `Nat.add_zero`, `Nat.mul_one` and `Nat.add_comm`, one per link, in that order.

### 07-05-ex1 hint 4
The full solution is `solutions/chapters/07-equality/exercises/05-ex1-one-reason-per-link/OneReasonPerLink.lean`.

### 07-05-ex2 hint 1
`addr_two`: record `i + 2` starts two record sizes after record `i`. `one_sent`: two more records than `done` are queued; send one, and one more than `done` is left.

### 07-05-ex2 hint 2
In `addr_two`, the first link needs the product `(i + 2) * size` spread over the sum `i + 2`; that is a rewrite with a library equation, because `omega` sees `(i + 2) * size` as one atom. The second link only moves brackets, which is linear. `one_sent` is linear too, with the truncated subtraction of `Nat`, and the hypothesis `hlen` is what makes it true.

### 07-05-ex2 hint 3
`g1` is `rw [Nat.add_mul]`. `g2` and `g3` are each `omega`.

### 07-05-ex2 hint 4
The full solution is `solutions/chapters/07-equality/exercises/05-ex2-the-record-address/RecordAddressCore.lean`.

### 07-05-ex2m hint 1
Multiply out `(n + 1) * (n + 1)` as you would on paper, then collect terms: the result is `n * n`, two copies of `n`, and `1`. For `add_le_add_int`: if `a ≤ b`, adding the same `c` to both keeps the order; then do the same for the second terms.

### 07-05-ex2m hint 2
Each link has one job. The first spreads the product over the left sum, the second over the right sum (twice, once per product), the third removes the products with `1`, and the fourth is linear in the atom `n * n`, so `omega` finishes. Library names follow the shape of the left side: a sum times something is `add_mul`; something times a sum is `mul_add`. In `add_le_add_int` each link is linear, and its hypothesis is already in the context. `exact hab` is not enough: the link's goal is `a + c ≤ b + c`.

### 07-05-ex2m hint 3
`g1` is `rw [Nat.add_mul]` and `g2` is `rw [Nat.mul_add, Nat.mul_add]`. `g3` uses `Nat.mul_one` once and `Nat.one_mul` twice. `g4` is `omega`. `g5` and `g6` are `omega` each.

### 07-05-ex2m hint 4
The full solution is `solutions/chapters/07-equality/exercises/05-ex2m-the-next-square/NextSquare.lean`.

### 07-05-ex3 hint 1
The planning questions: a middle line of a `calc` is a claim of its own, so a false one is a dead end however good the reasons are. Put `a = b = c = d = 1` into each candidate and into `(a + b) * (c + d)`. For the second question, `Nat.mul_add` has the pattern `?n * (?m + ?k)`: which part of `(a + b) * (c + d)` plays `?n`? `two_sums`: every term of `a + b` times every term of `c + d`. `consecutive_product`: the same multiplication with `n`, `1`, `n` and `2` in place of `a`, `b`, `c` and `d`.

### 07-05-ex3 hint 2
`two_sums` spreads the product twice: over the first sum, then each product over the second, so its middle line is candidate `a` or `b` of the planning question. In `consecutive_product`, a theorem you proved is a rewrite rule like any library equation: its left side `(a + b) * (c + d)` is the pattern, and `rw` fills `a`, `b`, `c` and `d` from the goal. The middle line is the left side that rewrite leaves, nothing tidied: `1 * n` stays `1 * n`. The last link is linear in the atom `n * n`.

### 07-05-ex3 hint 3
The dead end is candidate `c`: at `a = b = c = d = 1` its right side is 2, and `(a + b) * (c + d)` is 4. After `rw [Nat.mul_add]` the whole left side is `?n * (?m + ?k)` with `?n := a + b`, so it becomes the two products `(a + b) * c` and `(a + b) * d`, added. In `g1`, the middle line `a * (c + d) + b * (c + d)` takes `rw [Nat.add_mul]`, and the second link `rw [Nat.mul_add, Nat.mul_add]`. In `g2`, the middle line is `n * n + n * 2 + (1 * n + 1 * 2)`, by `rw [two_sums]`, and the last link is `omega`.

### 07-05-ex3 hint 4
The full solution is `solutions/chapters/07-equality/exercises/05-ex3-multiply-out-two-sums/TwoSums.lean`.

### 07-05-st hint 1
The teammate's chain goes from `(n + 1) * k` to `k + k * n` in four links. The message does not print a goal; it prints an equation, `?n = 1 * ?n`. Which of the four reasons cites the rule that equation comes from?

### 07-05-st hint 2
`Nat.one_mul` says `1 * n = n`. Written with `←`, `rw` reads it from right to left: the right side becomes the pattern. What is the right side of `Nat.one_mul`, and what would a pattern like that match?

### 07-05-st hint 3
The failing link is the second one, and the pattern is `?n`, a hole on its own. The link's goal has `1 * k`, which is the rule's left side, so the rule is right and the arrow is wrong: drop the `←`.

### 07-05-st hint 4
The full solution is `solutions/chapters/07-equality/exercises/05-st-the-link-that-fails/LinkThatFails.lean`, with the answers in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 07-05 check your explanation
**A good answer, for 07-05-ex2 (the record address):**

- *What I proved, and why the statement says what I meant:* "Record `i + 2` starts at `base + i * size + 2 * size`, two sizes after record `i`, for every base, index and size. The `calc` writes the calculation one step at a time: spread `(i + 2) * size`, then regroup."
- *Which hypothesis or definition, if changed, breaks it:* "In `one_sent`, without `hlen` nothing ties `len` to `done`, and the claim fails, for example at `len = 5`, `done = 0`. With `hlen : len = done + 1` it would fail too, and at `done = 0` it would claim `0 = 1`. In `addr_two`, the layout itself is the assumption: if records had gaps between them, `base + i * size` would not be where record `i` starts."
- *What this proof does not establish:* "Anything about fixed-width addresses, where `i * size` can overflow, or about a real memory layout. `omega` closed the linear link, and the kernel checked the proof it built."

**A good answer, for 07-05-ex2m (the next square):**

- *What I proved:* "`(n + 1)² = n² + 2n + 1` for every natural number `n`, so consecutive squares differ by consecutive odd numbers."
- *What breaks it:* "Nothing in the statement is a hypothesis, but every link needs its own reason: put `omega` in the second link in place of the rewrite, and it meets the atom `n * (n + 1)` and refuses."
- *What it does not establish:* "The same identity over `Int` or the reals; this proof is about `Nat` only."

**A weak answer:** "I used calc and omega, and Lean accepted it."

**Why it is weak:** it names tactics instead of the statement, says nothing about what each link contributes or what would break, and does not say what the theorem leaves out.

## 07-review

### 07-review hint 1
The rule says that a product with zero on the left has the value zero. The teammate's proof unfolds `eval` with the supplied `show` line, then rewrites once. Lean does not accept it: the report shows a goal that is still open after the last line, and says where. Read that goal before you change anything.

### 07-review hint 2
Ask two questions about the open goal. Is it true by computation? Lesson 07-01: `*` on `Nat` takes apart its second argument, so look at what sits on the right. And what does `rw` do once it has rewritten? Lesson 07-02: it tries `rfl`, but a cheap one, which computes with numerals and does not run `+` or `*` on an unknown number. Lesson 07-02's read-the-error, `demos/RwStopsShort.lean`, is the same situation with `+`, and its deeper fold pins `b * 0 = 0` staying open.

### 07-review hint 3
The teammate's rewrite is right; the proof is one line short. After `rw [Nat.mul_comm]`, add the tactic `rfl`, which computes with every definition. (`omega` alone, lesson 07-05, also closes the goal after the `show` line.)

### 07-review hint 4
The fixed proof is `solutions/chapters/07-equality/review/ZeroTimesAnything.lean`, and a model review comment is `solutions/chapters/07-equality/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

## 07-ai1

### 07-ai1 hint 1
The assistant says the rule `0 + e ⇒ e` is proved and the file builds. Your job is to decide whether that is true, and to collect evidence a reviewer would accept: what Lean says about the file, which of the assistant's sentences that output supports, and a proof that builds.

### 07-ai1 hint 2
Read the message in two halves. After "Did not find an occurrence of the pattern" comes the left side of the cited lemma, `?n` standing for any number; after "in the target expression" comes the goal. `rw` looked for that pattern in the goal and found none: where is the `0` in each? The plan of the proof may still be right. Lesson 07-02 reads library names by their parts: the name spells the left side of the equation. Which name has the left side of this goal?

### 07-ai1 hint 3
The goal after the `show` line starts with "zero plus", so the lemma to use is `Nat.zero_add`, not `Nat.add_zero` ("something plus zero"). Both cards are pinned in `chapters/07-equality/demos/PrintEquality.lean`. Replace the assistant's line in the GAP region with `rw [Nat.zero_add]` and delete the marker.

### 07-ai1 hint 4
The repaired file is `solutions/chapters/07-equality/ai/1-hallucinated-lemma/ZeroPlusRule.lean`, and the verdict with its evidence is `solutions/chapters/07-equality/ai/1-hallucinated-lemma/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

## 07-ai2

### 07-ai2 hint 1
The assistant says the proof builds again with the statement unchanged, and that each of three library lemmas states a given equation. Check each claim with a tool before you change anything; deciding that it is wrong without evidence is the same mistake as accepting it without evidence.

### 07-ai2 hint 2
A library name in an AI answer is a claim, and so is what the answer says the lemma states (07-ai1). The `#check` card settles both: compare each card in `chapters/07-equality/demos/PrintEquality.lean` with the message, and the card's left side with the goal of the link that uses it. `./prove axioms` reads the axiom list.

### 07-ai2 hint 3
All three cards say what the message says, and each left side is in its link's goal; the build has no error, the axiom list holds standard axioms only, and both kills are proved. Delete the `-- GAP` marker, leave the assistant's text as it is, and run `./prove check 07-ai2`.

### 07-ai2 hint 4
The verdict with its evidence is `solutions/chapters/07-equality/ai/2-real-lemmas/ANSWER.md`; the file with the marker deleted is `solutions/chapters/07-equality/ai/2-real-lemmas/MergedLog.lean`. Write your own verdict in `NOTES.md` before you open the answer.

## 07-gate and 07-gate-twin

### 07-gate hint 1
The gate asks for five optimiser rules, each with the claim that it keeps the value of every expression. Part A: a product with its operands swapped (`eval_mul_comm`); a product multiplied out (`eval_distrib`); two neighbouring terms of a sum merged by taking out their common right factor (`eval_factor`). Part B: a sum of an expression with itself is twice it (`eval_double`); one more copy of `b` (`eval_shift`). After each supplied `show` line, the goal is an equation about natural numbers.

### 07-gate hint 2
The `show` line has done the computing part: `eval` on a sum or a product unfolds to `+` or `*` of the parts, so the two forms are equal by computation (lesson 07-01). What is left is equal by proof, so it needs a reason. In part A the reason is one library equation per step, used with `rw` (lesson 07-02): find the equation whose left side appears in the goal, or whose right side does, and then use it from right to left with `←`. The names follow the convention of 07-02: `_comm` swaps, `mul_add` multiplies out a product of a sum on the right, `add_mul` one on the left. `eval_factor` is one rewrite list with two rules: read the goal after the first one (put the cursor inside the list) before you choose the second. In a `calc` link the goal is that one link (lesson 07-05). In part B, `omega` finishes once what is left is linear: no product of two unknowns that still has to be multiplied out or reordered (lesson 07-05).

### 07-gate hint 3
The key lemmas: g1 `Nat.mul_comm`; g2 `Nat.mul_add`; g3 `Nat.add_assoc` from right to left (`←`), which brings the two products into one sum, then `Nat.add_mul` from right to left (the other way round works too: `Nat.add_mul` forward on the right side, then `Nat.add_assoc` forward; factoring first fails, because no sum of two products is in the goal yet); g4 `omega` (or `Nat.two_mul`); g5 `Nat.add_mul`; g6 `omega`. For the predict question in `ANSWERS.toml`, `rw` fills the pattern's unknowns at the first product it meets in the goal.

### 07-gate hint 4
The reference solution is `solutions/chapters/07-equality/gate/OptimiserRules.lean`, and the protected answer is `solutions/chapters/07-equality/gate/ANSWERS.toml`. Before you open them, run `./prove check --gate 07` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 07-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The chain has one law per line, each with its direction: `x · z + (y · z + w) = (x · z + y · z) + w` because addition is associative, used from right to left (`Nat.add_assoc` with `←`, moving the brackets so the two products sit in one sum); then `= (x + y) · z + w` by the distributive law, used from right to left (`Nat.add_mul` with `←`, factoring `z` out of that sum only). An answer that multiplies out the right side instead is also complete, as long as each line names one law and says which side it changes. [07-05, proofs by calculation]
2. Part 2: the `show` line restates the goal in a form that is equal by computation. `eval` of a sum or a product unfolds, by the definition of `eval`, to `+` or `*` of the values of the parts, so Lean checks the new goal against the old one by computing, and no library equation is needed (lesson 07-01). What remains, `x · z + (y · z + w) = (x + y) · z + w`, is equal by proof: computation stops at the variables, so it needs the reasons of part 1. [07-01, and 07-02 for "equal by proof"]
3. Part 3, the linear link: in `x · y + 1 · y = x · y + y`, `omega` treats the product `x · y` as one unknown number (an atom), the same on both sides, and `1 · y` as a fixed multiple of `y`. Everything left is addition and multiplication by fixed numbers, which is linear. [07-05, where `omega` stops]
4. Part 3, the refusal: in `(x + 1) · y = x · y + y`, `(x + 1) · y` is a product of two unknown expressions, which `omega` does not multiply out. It becomes a second atom, unrelated to `x · y`, so as far as `omega` knows the two sides are different unknowns and the equation can fail. The rewrite with `Nat.add_mul` in the first link is what turns the goal into the linear one. [07-05, where `omega` stops]

**A weak answer:** "x·z + (y·z + w) = (x + y)·z + w by algebra. The show line is unfolding, nothing more. omega can't do multiplication."

**Why it is weak:** "by algebra" names no law and no direction, so nobody can check a line of it; "unfolding, nothing more" does not say why unfolding needs no proof (the two forms are equal by computation); and `omega` handles multiplication by fixed numbers and products it can treat as one unknown. What it cannot do is multiply out a product of two unknowns.

### 07-gate-twin hint 1
The twin asks for five identities about joining lists of numbers. Part A: an empty list in the middle of a join can be dropped (`append_nil_mid`); the brackets of a four-part join can move (`regroup`); joining in either order gives the same length (`length_comm`). Part B: a list joined to itself is twice as long (`length_double`); a list on both sides of another counts twice (`length_twice`).

### 07-gate-twin hint 2
Nothing here holds by computation alone: `++` takes apart its first list (lesson 07-01), and every list in the statements is a variable. So each step needs a library equation, used with `rw` (lesson 07-02). The 07-02 and 07-05 names read by their parts: `append_nil` removes `++ []`, `append_assoc` moves brackets from the left to the right, `length_append` turns the length of a join into a sum of lengths. Once every length is a sum of lengths of variables, what is left is linear, and in part B `omega` finishes (lesson 07-05). In `regroup`, each `calc` link is its own goal.

### 07-gate-twin hint 3
The key lemmas: g1 `List.append_nil`; g2, g3 and g4 each `List.append_assoc`, in whichever direction the link needs; g5 `List.length_append` twice, then `Nat.add_comm`; g6 and g7 `List.length_append` (once for each join), then `omega`. For the predict question, `rw` fills the pattern's unknowns at the first join it meets and rewrites only copies of that one instance.

### 07-gate-twin hint 4
The reference solution is `solutions/chapters/07-equality/gate/twin/ListIdentities.lean`, and the protected answer is `solutions/chapters/07-equality/gate/twin/ANSWERS.toml`. Before you open them, run `./prove check --gate 07 --twin` and read which theorem and which check the report names.

### 07-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The chain spreads out one join per line: `|xs ++ ys ++ xs| = |xs ++ ys| + |xs|` (the length of a join is the sum of the lengths, `List.length_append`, on the outer join), then `= |xs| + |ys| + |xs|` (the same law on the inner join). [07-05, proofs by calculation]
2. The arithmetic lines name one law each: for example `= |xs| + |xs| + |ys|` (addition is commutative and associative; name each one you use, a line for each), then `= 2 · |xs| + |ys|` (`2 · n = n + n`, `Nat.two_mul`, from right to left). [07-02, reading lemma names]
3. Part 2: `++` groups to the left, so `xs ++ ys ++ xs` is `(xs ++ ys) ++ xs`. A first `rw [List.length_append]` meets the outer join first and rewrites the length of the whole list into the length of `xs ++ ys` plus the length of `xs`; the inner join is left for a second rewrite. [07-02, which match `rw` takes]
4. Part 3: before the rewrites, `omega` sees `(xs ++ ys).length` and `(ys ++ xs).length` as two unknown numbers (atoms) with no relation between them, so the equation can fail as far as it knows. After both lengths are spread out, the atoms are `xs.length` and `ys.length`, and the goal says `a + b = b + a`, which is linear and true. [07-05, where `omega` stops]

**A weak answer:** "The length of xs ++ ys ++ xs is twice xs plus ys, because xs appears twice. omega needs the lengths first."

**Why it is weak:** it states the result instead of a chain, so no step can be checked or matched with a library equation; it does not say how the join is grouped or which rewrite comes first; and "needs the lengths first" does not say what `omega` treats as unknown before and after, which is the whole reason.
