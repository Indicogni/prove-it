<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 30 · Meeting Mathlib

Four hints for every exercise, the Stretch, the Mixed item, the review, the AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the goal's shape and the rung of the search ladder that fits it (guess the name from its parts, `#check` the guess, `exact?`, restate the goal, Loogle).
- **Hint 3** gives the first line, or the name of the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.


## 30-01 · Setting up the math package, and what changes

### 30-01-ex1 hint 1
`exists_square_between`: find a natural number whose square is more than 10 and less than 20. `exists_negative_root`: find a negative integer whose square is 9.

### 30-01-ex1 hint 2
Both goals start with `∃`, so the first move gives a witness. Try squares of small numbers on paper first. After `use`, put the cursor at the end of the line: the `∃` is gone, the witness stands in its place, and what is left is a statement about numerals only. A tactic that computes can close that.

### 30-01-ex1 hint 3
The witnesses are 4 and -3: write `use 4` and `use -3`. Then `decide`, as in the model.

### 30-01-ex1 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/01-ex1-your-first-mathlib-file/FirstMathlibFile.lean`.

### 30-01-ex2 hint 1
`no_smallest_positive`: below every positive real number there is a smaller positive one. `nonpos_of_le_all_pos`: if `x` were positive, `h` would apply to a positive number below `x`, and say that `x` is at most it.

### 30-01-ex2 hint 2
The first statement starts with `¬ ∃`: `push Not` turns it into a `∀` whose body ends in an `∃`, so `intro` the two binders it starts with and then give a witness with `use`. Half of `ε` is a good one. For the second, `by_contra hx` adds a hypothesis `hx` that says `x ≤ 0` is false, and leaves the goal `False`; `push Not at hx` turns `hx` into a plain `<`, as in the lesson's `pos_of_not_nonpos`. Read both in the Infoview. Then apply `h` at `x / 2`: it gives `x ≤ x / 2`, which contradicts `x / 2 < x`.

### 30-01-ex2 hint 3
After `use ε / 2` the goal is a pair: `0 < ε / 2` and `ε / 2 < ε`. `half_pos hε` and `half_lt_self hε` prove them (their cards are in `demos/SetupCards.lean`); combine them with `⟨_, _⟩`. In the second proof, the last line is `exact not_lt.mpr (h (x / 2) (half_pos hx)) (half_lt_self hx)`: `h (x / 2) (half_pos hx)` is `x ≤ x / 2`, `not_lt.mpr` turns it into `¬(x / 2 < x)`, a function to `False`, and `half_lt_self hx` is the `x / 2 < x` it takes.

### 30-01-ex2 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/01-ex2-negations-pushed-inward/PushedNegations.lean`.

### 30-01-st hint 1
In the demo, follow the goal line by line: it starts as an `∃`, and after `use` it is a statement about one particular number. Is that statement true?

### 30-01-st hint 2
`use` is a CHOICE: it commits to one witness, and the goal it leaves must be provable. `decide` computes; when it reports that a proposition is false, look one line up for the step that made it false.

### 30-01-st hint 3
The goal after `use 3` asks for `3 < 3`, which no tactic can prove. Any witness from 4 to 9 works: `use 4`, then `decide`.

### 30-01-st hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/01-st-the-witness-that-fails/BetweenThreeAndTen.lean`, and a model note is in `EXPLAIN.md` beside it.

### 30-01 check your explanation
**A good answer.** "I proved that there is no smallest positive real: for each positive `ε`, the number `ε / 2` is positive and smaller. `push Not` turned the negated `∃` into that `∀ … ∃` form, so the statement says what I meant. The hypothesis `0 < ε` does the work: without it, `ε / 2` need not be positive, and over `ℕ` the statement is false, since 1 is the smallest positive natural number. I also proved that a real number at most every positive number is at most zero, by contradiction: if it were positive, half of it would be a smaller positive number; the proof is classical, and its axiom list, which `./prove axioms` prints, includes `Classical.choice`. Both proofs trust Mathlib's definition of `ℝ` and its lemmas about halves; they say nothing about other ordered types."

**A weak answer.** "I used push Not and use, and then the lemmas closed it."

**Why the weak one is weak.** It lists tactics instead of saying what was proved: it never names the witness, the hypothesis it needs, or what the statement would mean over `ℕ`, and it says nothing about what the proof rests on.

## 30-02 · Names you can guess

### 30-02-ex1 hint 1
`nonneg_product`: a product of two real numbers that are at least zero is at least zero. `pos_sum`: a positive number plus a number that is at least zero is positive. `below_max`: `a` is at most the larger of `a` and `b`.

### 30-02-ex1 hint 2
Each goal is a fact Mathlib states once for all ordered number types, so the step is a guess, a `#check`, and one `exact`. Spell the conclusion: `mul` for a product, `add` for a sum, `nonneg` for "at least zero", `pos` for "greater than zero", `le` for `≤`, `max` for the larger of two. For the sum, the conclusion alone spells a name that exists and asks for two positive numbers: add `_of_` and a word for each hypothesis, in order. For the max, the name says which of the two numbers with `left` or `right`. Run each `#check` in your own scratch file under `math/my-proofs/`, and read the card after its last colon.

### 30-02-ex1 hint 3
The three names are `mul_nonneg`, `add_pos_of_pos_of_nonneg` and `le_max_left`. The first two take the theorem's two hypotheses in the order the theorem lists them; the third takes the two numbers `a b`.

### 30-02-ex1 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/02-ex1-guess-check-use/GuessCheckUse.lean`.

### 30-02-ex2 hint 1
`add_both_sides`: add `c` in front of both sides of `a ≤ b`, and `d` behind both. `diff_nonpos`: if `a` is at most `b`, then `a - b` is at most zero. `both_below`: if the larger of `a` and `b` is at most `c`, each of them is. `squeeze_eq`: two numbers, each at most the other, are equal.

### 30-02-ex2 hint 2
Read the cards of `add_le_add_left` and `add_le_add_right` and write, for each, which side the new term lands on; the word in the name does not tell you. `c + a + d` is `(c + a) + d`, so build the inner inequality first and pass it to the outer lemma. For the next two, find the card with `↔` after its last colon and take the direction you need with `.mp` (left to right) or `.mpr` (right to left). For the last, the conclusion is an equation built from the order `≤` itself: the property of `≤` that rules out two different numbers each below the other has its own word in the lesson's table, `antisymm`.

### 30-02-ex2 hint 3
`add_le_add_right h c` proves `c + a ≤ c + b`, and `add_le_add_left _ d` adds `d` on the right. The partner of `sub_nonneg` on the other side of zero is `sub_nonpos`: `nonpos` for `≤ 0`, and its card states `a - b ≤ 0 ↔ a ≤ b`; `max_le_iff` states `max a b ≤ c ↔ a ≤ c ∧ b ≤ c`. The last lemma is `le_antisymm`.

### 30-02-ex2 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/02-ex2-left-right-and-iff/LeftRightIff.lean`.

### 30-02-st hint 1
The teammate needed `z + x ≤ z + y` from `x ≤ y`: `z` in front of both sides. Lean's message says what their line proved instead.

### 30-02-st hint 2
In a type mismatch, "has type" is what the term proves and "but is expected to have type" is the goal. Compare where `z` sits in each. Then read the two side lemmas' cards in `demos/NameCards.lean`. For the last two questions, `#check le_max_iff` and `#check lt_of_lt_of_le` (their cards are near the end of the same file): read the right side of the `↔`, and the type of the first argument in round brackets.

### 30-02-st hint 3
`add_le_add_left h z` proves `x + z ≤ y + z`. The card of `add_le_add_right` ends `a + b ≤ a + c`: with your letters, `z + x ≤ z + y`. `le_max_iff` ends `c ≤ a ∨ c ≤ b`; `∨` is read "or". The first argument of `lt_of_lt_of_le` is `(hab : a < b)`, as its name says: after the first `_of_` comes `lt`.

### 30-02-st hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/02-st-which-side/WhichSide.lean`, and the answers are in `ANSWERS.toml` beside it.

### 30-02 check your explanation
**A good answer.** "I proved four facts about real numbers, each by applying one Mathlib lemma whose name I built from its conclusion and whose statement I read on its `#check` card. In `add_both_sides`, `add_le_add_right h c` gives `c + a ≤ c + b` and `add_le_add_left` then adds `d` behind both sides: on this pin Mathlib's `left` lemma puts its term on the right. `diff_nonpos` uses the right-to-left direction of `sub_nonpos`, the partner of `sub_nonneg` below zero and, like it, an iff without `_iff` in its name; `both_below` uses the left-to-right direction of `max_le_iff`. The hypothesis `h : a ≤ b` carries the first two: drop it and `a - b ≤ 0` fails at `a = 1`, `b = 0`. In `squeeze_eq`, either inequality alone is not enough: `0 ≤ 1` holds and `0 = 1` does not. The proofs say nothing about which names exist on another Mathlib version: the cards are facts about this pin, and the theorems are about ℝ only."

**A weak answer.** "I found the right lemmas and the proofs work."

**Why the weak one is weak.** It names no lemma and no hypothesis, so it cannot say what breaks when one changes, and "the right lemmas" hides the one fact the lesson turns on: the card, not the name, says on which side a term is added.

## 30-03 · The search ladder at Mathlib scale

### 30-03-ex1 hint 1
Three facts that hold for every real number: `a` times itself is at least 0, the absolute value of `x` is at least 0, and `(a + b) ^ 2` multiplied out. Mathlib proves each one; you need a line that names the lemma.

### 30-03-ex1 hint 2
The rung is `exact?`: it looks for one lemma whose conclusion is the goal. Write `exact?` in place of `sorry`, read the `Try this:` line in the Infoview, and put that line in place of `exact?`. If you work from the terminal, `./prove check 30-03-ex1` names its raw log on the last line; the printed line is there under "learner messages".

### 30-03-ex1 hint 3
The three lemmas are `mul_self_nonneg`, `abs_nonneg` and `add_pow_two` (Mathlib also states the third as `add_sq`). Each takes the numbers in the order the goal mentions them.

### 30-03-ex1 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/03-ex1-search-then-replace/SearchThenReplace.lean`.

### 30-03-ex2 hint 1
Both goals are the two-squares inequality, true for all real `a` and `b`, written differently from Mathlib's `two_mul_le_add_sq a b : 2 * a * b ≤ a ^ 2 + b ^ 2`. In `two_mul_le_swapped` the squares are added in the other order; in `inner_two` the 2 sits inside the product.

### 30-03-ex2 hint 2
The rung is "restate, then search": `exact?` compares the goal as written, so change how the goal is written without changing what it says. Rewrite with the commutativity and associativity cards (`add_comm`, `mul_comm`, `mul_assoc`, `mul_left_comm`), checking the goal after each rewrite, until it reads `2 * a * b ≤ a ^ 2 + b ^ 2`. Then `exact?` finds the lemma, or you apply it yourself. To aim a rewrite at one term, name its arguments, as in `add_comm (b ^ 2) (a ^ 2)`; or write `add_comm _ _`, or `add_comm` alone, and check which sum it rewrote.

### 30-03-ex2 hint 3
`two_mul_le_swapped` starts `rw [add_comm]`. `inner_two` starts `rw [mul_left_comm]`, which turns `a * (2 * b)` into `2 * (a * b)`; one more rewrite regroups the product. Both end with `exact two_mul_le_add_sq a b`.

### 30-03-ex2 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/03-ex2-when-the-search-says-no/SearchSaysNo.lean`.

### 30-03-ex3 hint 1
The goal says when a product of two real numbers is at most 0: when one factor is at most 0 and the other at least 0, in either order. `mul_neg_iff` says the same for "below 0". Mathlib states the `≤` version as well; you need its name, and then you need the goal to match it as written.

### 30-03-ex3 hint 2
The rung is "read beside a name you have": go to definition on `mul_neg_iff`, or search the Mathlib documentation for a fragment such as `nonpos_iff`. In Mathlib's names, `neg` is "below 0" and `nonpos` is "at most 0". Then compare that card with the goal case by case: the two cases of the `∨` are the same, but are they in the same order?

### 30-03-ex3 hint 3
The neighbour is `mul_nonpos_iff`, whose cases come in the other order. On the goal as written, `exact mul_nonpos_iff` fails, and the message is about an instance Lean could not settle, not about the order: the match failed first, so Lean never learned the type of the numbers. `rw [or_comm]` swaps the two sides of the goal's `∨`, and then `exact mul_nonpos_iff` closes it.

### 30-03-ex3 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/03-ex3-the-lemma-next-door/NextDoor.lean`.

### 30-03-st hint 1
The teammate's rewrite changed the goal, but not into the lemma's shape. The questions ask what the goal became, what the rewrite changed, and why the second search failed.

### 30-03-st hint 2
Read the goal at `n1` in `demos/SwapNamed.lean` (`./prove goals` on the file, or the cursor at the end of the `rw` line) and compare it with the card of `two_mul_le_add_sq`. Naming both arguments of `mul_comm` picks one product, `a * b`; the outer product with 2 stays as it was. `*` groups to the left, so `2 * a * b` is `(2 * a) * b`. For the proof, the rung is "restate, then apply": put the factors back in order, bring the 2 to the front, regroup.

### 30-03-st hint 3
After `rw [mul_comm a b]` the goal is `b * a * 2 ≤ a ^ 2 + b ^ 2`. One route: `rw [mul_comm b a, mul_comm, ← mul_assoc]` gives `2 * a * b`, as in lesson 30-03, and then the lemma applies to `a b`.

### 30-03-st hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/03-st-the-reordered-goal/ReorderedGoal.lean`, and the answers are in `ANSWERS.toml` beside it.

### 30-03 check your explanation
**A good answer.** "I proved the two-squares inequality in two more written forms, `2 * a * b ≤ b ^ 2 + a ^ 2` and `a * (2 * b) ≤ a ^ 2 + b ^ 2`, for all real numbers. `exact?` failed on both as stated, because it compares the goal as written with each lemma's conclusion. I restated each goal with `rw`: `add_comm` swapped the sum, and `mul_left_comm` then `← mul_assoc` moved the 2 to the front and regrouped the product, after which `two_mul_le_add_sq a b` fitted. The statements say what I meant because each is the same claim as the lemma, with the terms in another order. If `b` were replaced by an unrelated `c` in one place, no rewrite would help: that would be a different, false claim. The proofs say nothing new about the inequality itself; that rests on Mathlib's lemma, and on this Mathlib version, where the search behaves as the demos pin."

**A weak answer.** "`exact?` did not work, so I rewrote until it did."

**Why the weak one is weak.** It does not say why the search failed (the shape, not the truth), names no rewrite and no lemma, and says nothing about what the proof rests on.

## 30-04 · How Lean knows ℝ is a field

### 30-04-ex1 hint 1
The same inequality, `2 * x * y ≤ x ^ 2 + y ^ 2`, for two rationals, two integers and two natural numbers, and last for two reals with every argument of the lemma written out.

### 30-04-ex1 hint 2
The lemma takes the type `R` implicitly, then the six square-bracket arguments, then the two numbers. Lean reads `R` off the numbers you pass, so the line is the same for every type: only the variable names change. For the spelled-out form, `@` turns every argument into one you write in order: the type first, then a `_` for each square bracket on the card (count them), then the two numbers. Each `_` asks Lean to fill that slot by instance search.

### 30-04-ex1 hint 3
`exact two_mul_le_add_sq p q`, with the theorem's own variable names in each of the first three. The fourth starts `exact @two_mul_le_add_sq ℝ`.

### 30-04-ex1 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/04-ex1-same-lemma-other-numbers/SameLemmaOtherNumbers.lean`.

### 30-04-ex2 hint 1
`int_gap`: on the integers, if the difference `a - b` is at least zero, then `b` is at most `a`. `nat_gap_back`: on the natural numbers, if `b` is at most `a`, then `b` plus what is left after taking `b` from `a` is `a`. `nat_gap_nonneg`: on the natural numbers, `a - b` is at least zero, always.

### 30-04-ex2 hint 2
On ℤ, `sub_nonneg` is an iff, `0 ≤ a - b ↔ b ≤ a`; here `h` is its left side and the goal its right side. On ℕ the group lemmas fail with "failed to synthesize instance of type class" and a group class: the type has no negatives, so its lemmas live under `Nat.`. Spell the second conclusion with the convention: add, then subtract, and the two cancel; or ask Loogle for `?b + (?a - ?b) = ?a` and pick a result about ℕ. For the third, think about what every natural number is at least: `zero`, then `le`.

### 30-04-ex2 hint 3
`exact sub_nonneg.mp h`; `Nat.add_sub_cancel'` takes `h` (so does `Nat.add_sub_of_le`); `Nat.zero_le` takes the number it is about.

### 30-04-ex2 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/04-ex2-numbers-without-negatives/NumbersWithoutNegatives.lean`.

### 30-04-st hint 1
The trace is the search for "ℚ is a semifield". The questions ask for the first rule it applies, the smaller goal that rule leaves, and what answers that goal; and for the name `#synth LinearOrder ℚ` prints. The proof is the two-squares inequality over ℚ, with one slot of the lemma filled by name.

### 30-04-st hint 2
Read the trace as lesson 30-04 read the ℝ one: each line is one event, indented under the goal it belongs to. `[Meta.synthInstance.instances]` lists the candidates for a goal, an `apply` line names the one Lean tried, and a `new goal` line is the smaller goal it left. In the proof, `@` makes every slot explicit; the `LinearOrder ℚ` slot is the second square bracket.

### 30-04-st hint 3
The first rule turns any field into a semifield, and the smaller goal is the field question for ℚ; the declaration that answers it is the rationals' own field package. The proof line is `exact @two_mul_le_add_sq ℚ _ <name> _ _ _ _ p q`, with the name `#synth LinearOrder ℚ` printed in place of `<name>`.

### 30-04-st hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/04-st-read-the-instance-tree/SlotByName.lean`, and the answers are in `ANSWERS.toml` beside it.

### 30-04 check your explanation
**A good answer.** "I proved `b ≤ a` for integers from `0 ≤ a - b` with `sub_nonneg.mp h`, which applies because Lean finds an additive group for ℤ. On ℕ the group lemmas are refused: `add_sub_cancel` asks for an additive commutative group, and the natural numbers have none, since they have no negatives. So I found ℕ's own lemmas under `Nat.`: `Nat.add_sub_cancel' h` and `Nat.zero_le`. The hypothesis `h : b ≤ a` is what `nat_gap_back` needs: without it, `a - b` stops at `0` and `b + (a - b)` is `b`, not `a`. `nat_gap_nonneg` needs no hypothesis, because every natural number is at least zero, while on ℤ the same claim needs `b ≤ a`. The proofs say nothing about other number types, and `sub_nonneg`'s iff is false on ℕ (at `a = 0`, `b = 1` its left side holds and its right side does not), so here the missing instance and the mathematics agree."

**A weak answer.** "The integer lemma did not work on natural numbers, so I used the Nat versions."

**Why the weak one is weak.** It does not say why the lemma did not apply (which square-bracket argument had no instance, and why ℕ cannot answer it), and it does not say which hypothesis each proof needs, so it cannot say what breaks when one changes.

## 30-05 · Hidden differences

### 30-05-ex1 hint 1
`diff_ge`: if `b` is at most `a`, then `a - b` is at least zero, written with `≥`. `in_range`: a natural number below `5` belongs to the finite set `Finset.range 5`. `prime_divisor`: a number that divides a prime is `1` or the prime itself.

### 30-05-ex1 hint 2
Each goal is one hidden difference away from a lemma. `rw [sub_nonneg]` looks for `0 ≤ _ - _`, and the goal is written with `≥`: turn it around first with the lemma whose card states `x ≥ y ↔ y ≤ x`. `x ∈ Finset.range 5` and `x < 5` are different statements to Lean; the card that connects them is an iff, so take the direction that starts from `<`. Mathlib's `Nat.Prime p` is `Irreducible p` (`#print Nat.Prime`), so `hp` does not mention divisors; a bridge lemma states the textbook definition as an iff.

### 30-05-ex1 hint 3
`rw [ge_iff_le, sub_nonneg]`, then `exact h`. `Finset.mem_range` states `m ∈ Finset.range n ↔ m < n`. `Nat.prime_def` states `Nat.Prime p ↔ 2 ≤ p ∧ ∀ m, m ∣ p → m = 1 ∨ m = p`: take `.mp hp`, then its second part, and apply it to `m` and `hm`.

### 30-05-ex1 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/05-ex1-make-the-shapes-match/ShapesMatch.lean`.

### 30-05-ex2 hint 1
`two_mul_le_cast_sum`: the two-squares inequality for `m` and `n`, where the right side is `m ^ 2 + n ^ 2` computed in `ℕ` and then read as a real number. `cast_of_difference`: when `b ≤ a`, subtracting in `ℕ` and then reading the result as an integer gives the same integer as subtracting the two integers.

### 30-05-ex2 hint 2
Both goals have a cast around a whole expression, where the lemma you need has casts on the variables. Try `exact two_mul_le_add_sq (m : ℝ) n` first and read the mismatch: the expected type has one arrow around the sum. Put `simp?` on the line before it; it prints a `simp only [...]` line that moves the casts inward. For the difference, look on the lesson's cards for the cast lemma about `-`, and read its hypothesis: it is the reason `h` is in the statement.

### 30-05-ex2 hint 3
The reference solution's first line is `simp only [Nat.cast_add, Nat.cast_pow]`: the cast of a sum is the sum of the casts, and the cast of a power is the power of the cast. Keep `exact two_mul_le_add_sq (m : ℝ) n` after it. If `simp?` prints a different list that also works, keep yours. The second lemma is `Nat.cast_sub`, whose card takes `(h : m ≤ n)`.

### 30-05-ex2 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/05-ex2-the-cast-inequality/CastInequality.lean`.

### 30-05-ex3 hint 1
Both theorems state the same thing: the natural number `2 * m * n`, read as a real number, is at most the natural number `m ^ 2 + n ^ 2`, read as a real number. You prove it once in `ℕ` and once in `ℝ`.

### 30-05-ex3 hint 2
Route one: `two_mul_le_add_sq m n` already proves the inequality between the two natural numbers. Both sides of the goal are single casts, so you need a card that turns `m ≤ n` into `↑m ≤ ↑n`; it is an iff, so take the direction that ends with the casts. Route two: `simp?` moves every cast onto `m` and `n`, and then the lemma applies to the real numbers `(m : ℝ)` and `n`.

### 30-05-ex3 hint 3
Route one is `Nat.cast_le.mpr (two_mul_le_add_sq m n)`. In the reference solution, route two starts `simp only [Nat.cast_mul, Nat.cast_ofNat, Nat.cast_add, Nat.cast_pow]` and ends `exact two_mul_le_add_sq (m : ℝ) n`. If `simp?` prints a different list that also works, keep yours.

### 30-05-ex3 hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/05-ex3-two-routes-to-the-cast/TwoRoutes.lean`, and the answer to the README's question is in `EXPLAIN.md` beside it.

### 30-05-st hint 1
The teammate wanted `0 ≤ a - b` for natural numbers from `b ≤ a`, and Lean refused the lemma. The supplied statement asks the same question about the integers `(a : ℤ)` and `(b : ℤ)`.

### 30-05-st hint 2
The first message names the instance Lean could not find; the second follows from it. In the second, "has type" is what the lemma proves and "but is expected to have type" is the goal; the two differ inside `@OfNat.ofNat ℕ 0 …`, where the lemma's zero is built from the missing instance. So which one do you fix first? Under `pp.all`, the instance of subtraction is the argument of `instHSub`. In the rewrite failure, the pattern is printed on the line after "Did not find an occurrence of the pattern". For the proof: on ℤ the lemma applies, but `h` is about natural numbers, so it needs a cast card that turns `b ≤ a` into `(b : ℤ) ≤ a`.

### 30-05-st hint 3
`AddGroup ℕ`; fix the first error, because the lemma's zero (`Zero.toOfNat0`) is built from the instance it could not find; subtraction on ℕ is `instSubNat`; the pattern is `0 ≤ _ - _`. The proof is `sub_nonneg.mpr` applied to `Nat.cast_le.mpr h`.

### 30-05-st hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/05-st-two-errors-one-cause/TwoErrors.lean`, and the answers are in `ANSWERS.toml` beside it.

### 30-05 check your explanation
**A good answer.** "I proved the two-squares inequality with its right side computed in `ℕ` and cast to `ℝ`, and that the cast of a natural difference `a - b` to `ℤ` is `(a : ℤ) - b` when `b ≤ a`. In the first, `two_mul_le_add_sq (m : ℝ) n` alone was refused: its type has a cast on each of `m` and `n`, the goal one cast around the sum, and `exact` compares terms. `simp only [Nat.cast_add, Nat.cast_pow]` moved the cast inward; then the lemma applied. In the second, `Nat.cast_sub h` uses the hypothesis: without `b ≤ a` the statement is false, since at `a = 0`, `b = 1` the natural difference is `0` and the integer difference is `-1`. Neither proof says anything about machine integers, where `2 * m * n` can wrap, and both trust the cast lemmas as Mathlib proved them."

**A weak answer.** "Lean needed some simp to fix the casts, and then the lemma worked. The second one is one cast lemma."

**Why the weak one is weak.** It does not say where the cast was in the goal and where the lemma needed it, so it misses the hidden difference the lesson is about. It does not name the hypothesis of `Nat.cast_sub` or a value at which the statement fails without it, and it says nothing about what the proofs do not establish.

## 30-mx · Mixed

### 30-mx hint 1
`never_decreases`: the sequence `f` never goes down from one term to the next (`h`). Show that every term `f n` is at least the first term `f 0`. For `n = 3` the claim chains three steps: `f 0 ≤ f 1`, `f 1 ≤ f 2`, `f 2 ≤ f 3`.

### 30-mx hint 2
The goal is a `∀` over natural numbers, and the number of steps to chain grows with `n`: that is the shape induction on `n` is for (chapter 08), and the check requires `induction`. After `intro n`, induct on `n`. In the base case the goal compares `f 0` with itself; in the step you have `f 0 ≤ f k` and need `f 0 ≤ f (k + 1)`, and `h k` is the missing link. The two facts about `≤` are reflexivity and transitivity; guess their Mathlib names from the convention of 30-02 (the relation's name, then the property) and `#check` them.

### 30-mx hint 3
The first line is `intro n`, then `induction n with`. The base case is `exact le_refl (f 0)`. The step uses `le_trans`, with the induction hypothesis first and `h k` second.

### 30-mx hint 4
The full solution is `math/solutions/chapters/30-meeting-mathlib/exercises/mx-a-sequence-that-never-decreases/MonotoneFromSteps.lean`, with `EXPLAIN.md` beside it.

## 30-review · Review

### 30-review hint 1
The pull request claims that `margin_sq_le` is the bound the notes need and that the build is green. Check the claim with the tools before you read the proof closely: run `./prove check 30-review` and read the course check's error. The two types in it print almost alike; find the one place where they differ.

### 30-review hint 2
In the teammate's statement the ascription `( … : ℕ)` comes first: `m - n` is computed in `ℕ`, squared in `ℕ`, and only then cast to `ℝ`. In `ℕ`, `2 - 5` is `0` (lesson 30-05, the unsigned subtraction). So the theorem is true but says nothing about a margin below zero, which is what the notes need when there are fewer yes-votes than no-votes. The fix changes the statement: cast each count first, `((m : ℝ) - n) ^ 2`.

### 30-review hint 3
With the subtraction in `ℝ`, the job has four moves: multiply the square out, move the middle term to the end, see the left side as the right side minus something, and show that something is at least zero. `rw [sub_sq, sub_add_eq_add_sub]` does the first two and leaves `↑m ^ 2 + ↑n ^ 2 - 2 * ↑m * ↑n ≤ ↑m ^ 2 + ↑n ^ 2`. Then `sub_le_self` (taking away something nonnegative does not make a number larger) closes it, given `two_mul_counts_nonneg m n`, the fact the notes supply above the region.

### 30-review hint 4
The fix and a model review comment are in `math/solutions/chapters/30-meeting-mathlib/review/REVIEW-ANSWER.md`; the fixed file is `math/solutions/chapters/30-meeting-mathlib/review/CountGap.lean`.

## 30-ai1 · AI item: an old name

### 30-ai1 hint 1
The assistant claims a one-line proof of `mean_le` from two standard Mathlib lemmas. Check the claim in the order a reviewer would: does the file build on this course's Mathlib, and if not, why not? Then write a proof of the same statement that does build.

### 30-ai1 hint 2
`./prove ai-check` on the fixture reports the first name Lean cannot find, and stops elaborating that line there, so the second name is never checked. For each of the two names, `#check` it in a scratch file under `math/my-proofs/` that starts with `import Mathlib`. Both are unknown here. One is a lemma name from older Mathlib; the other puts a `Real.` prefix on a fact that Mathlib states once for every ordered type (30-02). The repair is the same for both: write down what the message says each lemma states, and search for that statement (30-03), with `exact?` on a small `example` with that statement, or with Loogle and the shape `_ / _ ≤ _ / _`.

### 30-ai1 hint 3
The two-squares inequality is `two_mul_le_add_sq` (30-03). Dividing both sides of `a ≤ b` by a nonnegative `c` is `div_le_div_of_nonneg_right`. Read its `#check` card before you apply it: it takes the inequality first and `0 ≤ c` second, the other order from the assistant's line.

### 30-ai1 hint 4
The answer, with the verdict and the evidence, is in `math/solutions/chapters/30-meeting-mathlib/ai/1-old-mathlib-name/ANSWER.md`; the repaired file is `MeanLe.lean` beside it.

## 30-ai2 · AI item: a deprecation warning

### 30-ai2 hint 1
The assistant claims its one-line proof of `third_le` works and that its one warning does not matter. Test both halves of the claim. A correct verdict needs evidence too: the build, `sorry`, the axioms, and whether the statement is the one you asked for.

### 30-ai2 hint 2
`./prove ai-check` with `--against contract/CONTRACT.lean` compares the fixture's statement with the locked one and lists its axioms. A deprecation warning names the old name and the name that replaces it; Mathlib keeps the old one working for a while as an alias, so a proof that uses it still builds. Compare the two names letter by letter: the difference is small.

### 30-ai2 hint 3
The warning recommends `div_nat_le_self_of_nonneg`. The proof is the assistant's line with that name in place of the old one, as one `exact`, applied to `hx` and `3`.

### 30-ai2 hint 4
The answer, with the verdict and the evidence, is in `math/solutions/chapters/30-meeting-mathlib/ai/2-deprecation-ok/ANSWER.md`; the updated file is `ThirdLe.lean` beside it.

## 30-gate · Gate 30 and its twin

### 30-gate hint 1
Eight statements, each already in Mathlib. `inverse_positive`: the inverse of a positive number is positive. `distance_symm`: `|x - y|` and `|y - x|` are equal. `divide_keeps_lt`: dividing both sides of `a < b` by a positive `c`. `lt_of_positive_gap`: a positive difference `a - b` says `b < a`. `scale_keeps_le`: multiplying `b ≤ c` by a nonnegative `a`, with the product on the right written in the other order. `prime_not_below_two`: a prime is not in the finite set of `0` and `1`. `cast_sum_square_le`: the square of a sum is at most twice the sum of the squares, with the left side cast from `ℕ`. `difference_of_squares`: a sum times a difference is the difference of the squares. Five answers are one step (`exact`, or for the last `exact` or `rw`); three are a `rw` and then an `exact`.

### 30-gate hint 2
Build a guess from the conclusion first (30-02): the symbols in order, `_of_` before hypotheses, `pos` for `0 <`, `nonneg` for `0 ≤`, `left` and `right` for variants, and an iff with no `_iff` in its name, used with `.mp` or `.mpr`. `#check` the guess; if it is unknown or states something else, run `exact?` on the goal and read what it suggests (30-03). When `exact?` says it could not close the goal, look for the hidden difference before you search again: a product in another order (30-03), a membership that a lemma of 30-05's cards turns into `<` (`Finset.mem_range`), or a cast around a whole sum (`Nat.cast_pow`, `Nat.cast_add`). One `rw [...]` removes it; its list may name more than one lemma. The membership goal needs two: after the membership card the goal is `¬p < 2`, and `exact?` still finds nothing there, so add the lemma that turns `¬ a < b` into `b ≤ a`; the convention of 30-02 predicts its name, and 30-01 printed its card. Then search again. For the prime, the hypothesis `hp : p.Prime` has its own namespace: `hp.` followed by a property is a lemma `Nat.Prime.…`.

### 30-gate hint 3
The lemmas of the reference: `inv_pos` (`.mpr`), `abs_sub_comm`, `div_lt_div_of_pos_right`, `sub_pos` (`.mp`); `rw [mul_comm c a]` then `mul_le_mul_of_nonneg_left`; `rw [Finset.mem_range, not_lt]` then `Nat.Prime.two_le` (as `hp.two_le`); `rw [Nat.cast_pow, Nat.cast_add]` then `add_sq_le`, whose `a` and `b` are implicit; and `sq_sub_sq` for the last goal, as `rw [sq_sub_sq]` or `exact (sq_sub_sq a b).symm` (its card states `a ^ 2 - b ^ 2 = (a + b) * (a - b)`, the goal's two sides swapped). Any other lemma that closes a goal is also fine.

### 30-gate hint 4
The reference solution is `math/solutions/chapters/30-meeting-mathlib/gate/LemmaHunt.lean`. Before you open it, run `./prove check --gate 30` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 30-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. A chain with one rule per link: (a + b)² = a² + 2ab + b² (multiply out) ≤ a² + (a² + b²) + b² (the two-squares inequality, with a² and b² added to both sides) = 2(a² + b²). [30-02, 30-03]
2. The invisible step: the real number "(m + n)² computed in ℕ, then cast" equals "(m + n)² computed in ℝ", because the cast from ℕ to ℝ respects sums and powers. On paper nobody writes it; in Lean it is `Nat.cast_add` and `Nat.cast_pow`. [30-05]
3. The natural-number test: with `m = 2`, `n = 5`, `2 − 5 = 0` in ℕ, so (m − n)² = 0; and m² − 2mn + n² computed from left to right is (4 − 20) + 25 = 0 + 25 = 25. The two differ, so the subtraction route fails in ℕ. Either prove the inequality in ℝ after the cast, where subtraction does not stop at zero, or use a lemma whose proof avoids subtraction, such as `add_sq_le`, which holds in ℕ too. [30-04, 30-05]
4. The general statement: the lemma is `add_sq_le`. It says (a + b)² ≤ 2(a² + b²) in every ordered semiring of the kind its square-bracket arguments describe, such as ℕ, ℤ, ℚ and ℝ, with `a` and `b` found from the goal. The `rw` moved the cast from around `(m + n) ^ 2` onto `m` and `n`; before it, the goal's left side was one cast of a natural number, and `exact?` compared the goal as written, so no lemma about `(a + b) ^ 2` matched. [30-03, 30-05]

**A weak answer:** "(m + n)² ≤ 2(m² + n²) is a known inequality, and Mathlib's `add_sq_le` proves it, so the cast does not matter."

**Why it is weak:** it cites the result instead of proving it; it says nothing about the step from ℕ to ℝ, which is the whole reason the goal needed a `rw`; and "the cast does not matter" is the belief lesson 30-05 tests: the cast mattered to `exact?`, and in ℕ the subtraction route fails.

### 30-gate-twin hint 1
Eight statements, each already in Mathlib. `quotient_positive`: a quotient of positive numbers is positive. `triangle_with_square`: the triangle inequality for `x` and the square of a count, with the square on the left computed in `ℕ`. `lt_quotient_iff`: for a positive `c`, `a < b / c` and `a * c < b` say the same thing. `lt_of_negative_gap`: a negative difference `a - b` says `a < b`. `scale_swapped_keeps_le`: multiplying `b ≤ c` by a nonnegative `a`, with the product on the right written in the other order. `one_below_prime`: a prime `p` has `1` among the numbers below it, the finite set `Finset.range p`. `power_grows`: for a base above 1, a larger exponent gives a larger power. `abs_of_product`: the absolute value of a product. Five answers are one `exact` (one `rw` for the last); three are a `rw` and then an `exact`.

### 30-gate-twin hint 2
Build a guess from the conclusion first (30-02): the symbols in order, `pos` for `0 <`, `neg` for `< 0`, `nonneg` for `0 ≤`, `div` for a quotient and `mul` for a product, and an iff with no `_iff` in its name, used with `.mp` or `.mpr`. `#check` the guess; if it is unknown or states something else, run `exact?` on the goal and read what it suggests (30-03). When `exact?` says it could not close the goal, look for the hidden difference: a product in another order (30-03), a membership in a finite set that a lemma of 30-05's cards turns into `<`, or a cast around a power, which a cast card of 30-05 moves onto the base. One `rw [...]` removes it; then search again. For `lt_quotient_iff`, the goal is itself an iff, so the lemma is applied to `hc` and gives the whole iff. Names in older posts may be unknown on this pin (`demos/OldNames.lean` shows three), and some order lemmas here end in `₀`: trust the card `#check` prints, not the name you remember.

### 30-gate-twin hint 3
The lemmas of the reference: `div_pos`; `rw [Nat.cast_pow]` then `abs_add_le` (the triangle inequality); `lt_div_iff₀`; `sub_neg` (`.mp`); `rw [mul_comm a c]` then `mul_le_mul_of_nonneg_right`; `rw [Finset.mem_range]` then `Nat.Prime.one_lt` (as `hp.one_lt`); `pow_lt_pow_right₀`; and `abs_mul` for the last `rw`. Any other lemma that closes a goal is also fine.

### 30-gate-twin hint 4
The reference solution is `math/solutions/chapters/30-meeting-mathlib/gate/twin/LemmaHuntTwin.lean`. Before you open it, run `./prove check --gate 30 --twin` and read which theorem and which check the report names.

### 30-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The proof: write `n = m + k`; since `m < n`, `k ≥ 1`. Then aⁿ = aᵐ · aᵏ. Since `a > 1`, aᵏ is a product of `k ≥ 1` numbers above 1, so aᵏ > 1; and aᵐ > 0, as a product of positive numbers. Multiplying `1 < aᵏ` by aᵐ > 0 gives aᵐ = aᵐ · 1 < aᵐ · aᵏ = aⁿ. [30-02]
2. The uses are marked: `1 < a` is used once to get `a > 0`, hence aᵐ > 0, and once to get aᵏ > 1; `m < n` gives `k ≥ 1`. The examples: `a = 1/2`, `m = 1`, `n = 2` gives `1/2 > 1/4`; at `a = 1` both powers are 1; at `m = n` both powers are equal, so `<` fails in each case. [30-02]
3. The lemma is `pow_lt_pow_right₀`: for a base above 1, `m < n` gives `aᵐ < aⁿ`, in any ordered structure with multiplication and zero of the kind its square-bracket arguments describe (ℝ and ℚ among them). [30-03, 30-04]
4. The exponents `m` and `n` are implicit arguments (curly braces on the card): Lean finds them by unifying the lemma's conclusion with the goal, or from the type of `hmn : m < n`. [30-03]

**A weak answer:** "Bigger exponents give bigger powers, so aᵐ < aⁿ. Mathlib's lemma takes `ha` and `hmn`."

**Why it is weak:** it states the claim without the factorisation that proves it, never says where `1 < a` is needed (it fails for `a = 1/2`), and lists the arguments you passed without saying how Lean learned the two you did not.
