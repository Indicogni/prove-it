<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 36 · Algebraic structures and formalizing a result

Four hints for every exercise, the review, both AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the law, the definition or the library fact the step needs, and the move that uses it.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 36-00 · Groups on paper, from zero

### 36-00-ex1 hint 1
Four products of the square's moves. Each answer is one of the eight moves, `r0` to `r3` or `s0` to `s3`. Remember the order: `a * b` means first `b`, then `a`.

### 36-00-ex1 hint 2
Two ways work, and using both is a good check. With the paper square: start at home, do the right-hand move, then the left-hand one, read the corner numbers at positions 1, 2, 3, 4, and look the fingerprint up in the LAB's table. With the product rules of REASON: rotations add their quarter turns, two flips give a rotation, and a rotation next to a flip gives a flip; count indices modulo 4.

### 36-00-ex1 hint 3
The rules are `r_i * r_j = r_(i + j)`, `r_i * s_j = s_(j − i)`, `s_i * r_j = s_(i + j)` and `s_i * s_j = r_(j − i)`, indices modulo 4. For `s3 * r1` the rotation comes first, so the rule is the third one, with i = 3 and j = 1. For `s2 * s1` it is the fourth, with i = 2 and j = 1: mind which index is subtracted.

### 36-00-ex1 hint 4
The answers and the reasoning are in `math/solutions/chapters/36-structures-and-blueprints/exercises/00-ex1-complete-the-table/` (`ANSWERS.toml` and `EXPLAIN.md`).

### 36-00-ex2 hint 1
For each set with an operation, go through closure and the three laws in the README's order, closure, associativity, identity, inverse, and stop at the first that fails. If none fails, the answer is `group`.

### 36-00-ex2 hint 2
Closure: multiply every pair and see whether the result stays in the set; one pair that leaves it is enough. Associativity: one triple with `(a * b) * c ≠ a * (b * c)` is enough to fail. Identity: look for a row of the table that copies the top row. Inverse: every row must contain the identity.

### 36-00-ex2 hint 3
With 0 in the set modulo 5, look at the row of 0. For {`r0`, `r1`}, do `r1` twice. For {`r0`, `r2`, `s0`, `s2`}, copy the sixteen products from the lesson's table and look at where they land. For subtraction, compute (1 − 2) − 3 and 1 − (2 − 3). For the even integers, ask which integer e gives e * 2 = 2.

### 36-00-ex2 hint 4
The answers and the reasoning are in `math/solutions/chapters/36-structures-and-blueprints/exercises/00-ex2-group-or-not/` (`ANSWERS.toml` and `EXPLAIN.md`).

### 36-00-st hint 1
A chain of equalities, each one a single move. For four of the moves, name what justifies it: one of the three group laws, or the hypothesis `g * a = g * b`.

### 36-00-st hint 2
Compare each line with the one above it and find the smallest part that changed. Brackets moving with nothing else changing is one law; `1` appearing or disappearing is another; `g⁻¹ * g` turning into `1`, or back, is a third; and `a` turning into `b` can only come from what you were given.

### 36-00-st hint 3
The second line replaces `1` by `g⁻¹ * g`: read the inverse law `g⁻¹ * g = 1` from right to left. The last line drops a `1 *` in front of `b`.

### 36-00-st hint 4
The answers and the reasoning are in `math/solutions/chapters/36-structures-and-blueprints/exercises/00-st-which-law/` (`ANSWERS.toml` and `EXPLAIN.md`). Lesson 36-01 writes the same proof in Lean.

### 36-00 check your explanation
**The paper items.** Lagrange's theorem: your proof is right if it shows three things in order: every coset has as many elements as the subgroup (cancel on the left), every element lies in a coset (g = g * 1), and two cosets are equal or disjoint (an element in both lets you rewrite one coset's elements as elements of the other, using that the subgroup is closed under products and inverses). Only then does "the cosets cut the group into equal pieces" follow. A proof that checks the square's cosets and stops has shown one example. The uniqueness of the identity: two equalities, e * 1 = 1 from the hypothesis and e * 1 = e from the identity law, chained through e * 1.

**A good answer, about the paper proof that the identity is unique:**

- *What I proved, and why the statement says what I meant:* "In any group, an element e with e * a = a for every a is equal to the identity 1. So 'the identity' names one element, and any element that acts like it on the left is it. The proof works from the laws, not from a table, so it holds in every group."
- *Which hypothesis or definition, if changed, breaks it:* "The proof uses the hypothesis only at a = 1, and the identity law in the form e * 1 = e. Without the law a * 1 = a, this argument stops at e * 1, and a different argument would be needed. Associativity and inverses are not used at all."
- *What this proof does not establish:* "It is a paper proof, checked by me. It does not show that a given table has an identity, only that it cannot have two. And it is about the paper definition of a group, not yet about Lean's; lesson 36-01 proves the same fact in Lean."

**A weak answer:** "In the square's table only `r0` leaves every row unchanged, so the identity is unique."

**Why it is weak:** it checks one group, by looking at its table, and never uses the hypothesis or a law. It says nothing about the integers, the bytes under XOR or any other group, while the paper proof covers all of them at once.

## 36-01 · Structures with axioms

### 36-01-ex1 hint 1
Multiplying `b` on the left by `a`, then by `a⁻¹`, gives `b` back. Prove it with the four laws of `MyGroup` only: there is no particular group to compute with.

### 36-01-ex1 hint 2
The parentheses in the statement put `a * b` together, and `a⁻¹` multiplies that product. The inverse law needs `a⁻¹ * a` as one product, so the first move regroups. `rw [← MyGroup.mul_assoc]` uses associativity from right to left.

### 36-01-ex1 hint 3
`rw [← MyGroup.mul_assoc, MyGroup.inv_mul_cancel, …]`: after these two rewrites, read the goal in the Infoview. Only a `1` multiplying `b` on the left stands between the two sides, and one more law removes it.

### 36-01-ex1 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/01-ex1-cancel-on-the-left/CancelOnTheLeft.lean`.

### 36-01-ex2 hint 1
If something undoes `a` from the right, it must be `a⁻¹`. State that as `inv_unique`, prove it, then use it to show that the inverse of `a⁻¹` is `a`.

### 36-01-ex2 hint 2
A statement for the lemma: `theorem inv_unique {G : Type} [MyGroup G] {a b : G} (h : a * b = 1) : b = a⁻¹`. Its proof is a `calc` chain from `b` to `a⁻¹`, one law per step, as `mul_left_cancel` is in the worked file. For `inv_inv`, apply the lemma to the element `a⁻¹`: the law `MyGroup.inv_mul_cancel a` has exactly the form of its hypothesis.

### 36-01-ex2 hint 3
The chain: `b = 1 * b = a⁻¹ * a * b = a⁻¹ * (a * b) = a⁻¹ * 1 = a⁻¹`. The steps cite `MyGroup.one_mul`, the inverse law, `MyGroup.mul_assoc`, `h` and `MyGroup.mul_one`. Then `inv_unique (MyGroup.inv_mul_cancel a)` proves `a = a⁻¹⁻¹`; turn it around with `.symm`.

### 36-01-ex2 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/01-ex2-inverses-are-unique/InversesAreUnique.lean`.

### 36-01-ex3 hint 1
Show that `a⁻¹` also undoes `a` from the right, then that the inverse of `a * b` is `b⁻¹ * a⁻¹`. The class gives only the left inverse law, so the first fact has to be derived.

### 36-01-ex3 hint 2
No law rewrites `a * a⁻¹` directly. `mul_left_cancel` turns a goal `b = c` into `x * b = x * c` for an `x` you choose: choose `x` so that the left side can be regrouped into something the inverse law applies to.

### 36-01-ex3 hint 3
`apply mul_left_cancel (a := a⁻¹)` leaves the goal with both sides multiplied by `a⁻¹` on the left: read it in the Infoview, then regroup the left side so that the inverse law applies. For `mul_inv_rev`, start with `apply mul_left_cancel (a := a * b)` and use `mul_inv_cancel` on the left side first.

### 36-01-ex3 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/01-ex3-the-right-inverse/TheRightInverse.lean`.

### 36-01-st hint 1
The teammate's goal looks one rewrite away from done, and Lean disagrees. Find out what the goal is as a term, with all its parentheses, and what the inverse law looks for.

### 36-01-st hint 2
`*` groups to the left: `x * y * z` is `(x * y) * z`. The message prints the pattern of the law it tried, with `?a` for the part it would fill in, and the target it searched.

### 36-01-st hint 3
The pattern is the law's left side with a hole, `?a⁻¹ * ?a`. In `(b * a⁻¹) * a` the factors are `b * a⁻¹` and `a`. Associativity moves the parentheses to `b * (a⁻¹ * a)`.

### 36-01-st hint 4
The answers are in `math/solutions/chapters/36-structures-and-blueprints/exercises/01-st-parentheses-hide/ANSWERS.toml`, the fix and the model answer beside them.

### 36-01 check your explanation
**A good answer, for 36-01-ex2 (inverses are unique):**

- *What I proved, and why the statement says what I meant:* "In every `MyGroup`, an element that undoes `a` from the right is `a⁻¹` (`inv_unique`), and so `a⁻¹⁻¹ = a`. The statements have `{G : Type} [MyGroup G]` and no other assumption, so they hold for every instance, the quarter turns included, and the proofs use only the four laws."
- *Which hypothesis or definition, if changed, breaks it:* "Swap the product in the lemma's hypothesis to `b * a = 1` and the lemma is still true, but applied to the inverse law it gives `a⁻¹ = a⁻¹`, which does not prove `inv_inv`. Remove `mul_one` from the class and my proof of `inv_unique` loses its last step."
- *What this proof does not establish:* "That any type has a `MyGroup` instance; that a particular operation, such as `&&` on `Bool`, satisfies the laws; anything about Mathlib's `Group`, which is a different class."

**A weak answer:** "I proved that the inverse of the inverse is the element, which is always true." It does not say for which structures it holds, which laws the proof used, or what the lemma's statement claims, so it could describe a proof that checked one example.

## 36-02 · Instances and Mathlib's hierarchy

### 36-02-ex1 hint 1
Each of the four laws says something about `Klein.mul` for every choice of moves. There are only four moves, so you can check every choice. `klein_sq` says every move undoes itself; `klein_identity` says `b` next to its inverse cancels. `square_diff` is about any ring at all: expand a product of two sums without swapping any factors.

### 36-02-ex1 hint 2
Split each variable into its four moves with `cases`, and let `rfl` compute each case from the table. `<;>` runs the next tactic on every goal the previous one made. `klein_identity` holds in every group, so the tactic of this lesson proves it from the laws without looking at the table. `square_diff` holds in every ring, commutative or not; `ring` stops on it, because it needs a commutative ring.

### 36-02-ex1 hint 3
For the associativity law: `cases a <;> cases b <;> cases c <;> rfl`. The laws with one variable, and `klein_sq`, need one `cases` and one `rfl`. `klein_identity` needs one word, and so does `square_diff`: `noncomm_ring`.

### 36-02-ex1 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/02-ex1-the-four-flip-group/KleinGroup.lean`.

### 36-02-ex2 hint 1
Mathlib's `mul_inv_rev` says the inverse of `a * b` is `b⁻¹ * a⁻¹`, with the order reversed. Your goal has the order kept. For rotations the two agree, because any two rotations commute.

### 36-02-ex2 hint 2
In the `helpers` region, state `rot_mul_comm`: for every two rotations `a` and `b`, `a * b = b * a`. Prove it by checking every pair. Then, in the main proof, rewrite with Mathlib's lemma first and with yours second.

### 36-02-ex2 hint 3
The helper is `theorem rot_mul_comm (a b : Rot) : a * b = b * a := by` followed by `cases a <;> cases b <;> rfl`. The main proof is one `rw` with both names, Mathlib's first.

### 36-02-ex2 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/02-ex2-commuting-rotations/CommutingRotations.lean`.

### 36-02-st hint 1
The trace reads from the top. Its first line says what the search was for; each line that starts with `apply` names an instance Lean tried on a goal.

### 36-02-st hint 2
Under each `apply` line, a line that starts with `new goal` names what that instance still needs before it can produce its result. Follow the `new goal` lines down until an instance needs nothing more.

### 36-02-st hint 3
The first `apply` line applies a library instance to `Monoid Rot`; copy its name without the `@`. The instance that ends the search is the only one whose name the file chose, not the library.

### 36-02-st hint 4
The answers are in `math/solutions/chapters/36-structures-and-blueprints/exercises/02-st-the-instance-climb/ANSWERS.toml`, with an explanation in `EXPLAIN.md` beside it.

### 36-02 check your explanation
**A good answer.** "I proved that for rotations of a square, `(a * b)⁻¹ = a⁻¹ * b⁻¹`. Mathlib's `mul_inv_rev` gives `b⁻¹ * a⁻¹` for every group, and my lemma `rot_mul_comm` swaps the factors back. The statement means what I meant because `*` and `⁻¹` come from the supplied `Group Rot` instance, whose operations are `Rot.mul` and `Rot.inv`. Commutativity is what makes it true: in the square's eight symmetries, where a flip and a quarter turn do not commute, the same statement is false, so `mul_inv_rev` alone cannot prove it and `group` cannot either. `rot_mul_comm` is proved by checking all pairs, so the proof trusts the table of `Rot.mul`, and says nothing about other groups."

**A weak answer.** "I used `mul_inv_rev` and commutativity, so the inverse distributes."

**Why the weak one is weak.** It never says for which group the statement holds, or that it fails in groups that do not commute. That is the hypothesis that breaks it.

## 36-03 · Maps that respect structure

### 36-03-ex1 hint 1
Two separate goals. The first says that a rotation lands on 1 under the flip detector. The second says that doubling a sum gives the same result as adding the doubles: both sides hold two copies of `x` and two of `y`.

### 36-03-ex1 hint 2
For `rotation_in_ker`, membership in a kernel is an equation: the card `MonoidHom.mem_ker` says `x ∈ f.ker ↔ f x = 1`, and `rw` with it changes the goal. Then look at how `isFlip` is defined on `r _`. For `double_add`, the goal is a rearrangement of a sum in an `AddCommGroup`, which is what `abel` proves.

### 36-03-ex1 hint 3
`rotation_in_ker`: `rw [MonoidHom.mem_ker]` leaves an equation saying that `isFlip` sends the rotation to `1`, and the definition sends every rotation to `1` whatever `i` is, so the two sides compute to the same value. You do not need to split `i` into cases. `double_add`: one line, `abel`. If `abel` reports that it made no progress, check that the class in the statement is `AddCommGroup`, as supplied.

### 36-03-ex1 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/03-ex1-rotations-in-the-kernel/RotationsInTheKernel.lean`. `ker_is_rotations` in `examples/FlipDetector.lean` starts with the same rewrite, and the doubling map in `examples/ClockHom.lean` closes the second goal's identity.

### 36-03-ex2 hint 1
A homomorphism that sends some element other than 1 to 1 cannot be injective, because 1 is also sent to 1. So the work is: name such an element of the kernel, then turn "injective" into a statement that this element contradicts.

### 36-03-ex2 hint 2
The helper says "there is a `g` in the kernel of `isFlip` with `g ≠ 1`": an `∃` with an `∧` inside. The card `injective_iff_map_eq_one` restates `Function.Injective isFlip` as `∀ a, isFlip a = 1 → a = 1`; `rw` with it changes the goal of `not_injective`, and `intro` then gives you that statement as a hypothesis to use against the helper.

### 36-03-ex2 hint 3
The helper: `theorem kernel_has_turn : ∃ g, g ∈ isFlip.ker ∧ g ≠ 1`. A quarter turn is in the kernel; prove the membership as in the Warm-up. For `r 1 ≠ 1`, `decide` is refused here: `intro h` gives `h : r 1 = 1`, and `cases h` closes the goal, because `1` is the rotation `r 0` and Lean sees that `r 1` and `r 0` are built from different numbers. In `not_injective`, after the rewrite and `intro h`, take the helper apart with `obtain ⟨g, hg, hne⟩ := kernel_has_turn`, rewrite `hg` with `MonoidHom.mem_ker`, and apply `hne` to `h g hg`.

### 36-03-ex2 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/03-ex2-the-detector-repeats/DetectorRepeats.lean`. Its argument is the first half of the lesson's paper proof, read backwards: an element other than 1 in the kernel rules out injectivity.

### 36-03-st hint 1
The message names a line and makes one claim about a proposition. The line tells you which field failed; the claim tells you what `decide` found.

### 36-03-st hint 2
`twice` has three fields: `toFun`, `map_one'` and `map_mul'`. Only one of them is a statement about every pair of moves. For the third question, write `(a * b) * (a * b)` as `a b a b` and `(a * a) * (b * b)` as `a a b b`: what has to swap for the two to agree?

### 36-03-st hint 3
Run `./prove check math/chapters/36-structures-and-blueprints/demos/NotAHom.lean`, read the line number in the message, and find that line in the file. The last word of the message is the verdict. On `Rot`, the rotations add their quarter turns, and adding numbers does not depend on the order.

### 36-03-st hint 4
The answers and the reasoning are in `math/solutions/chapters/36-structures-and-blueprints/exercises/03-st-the-false-field/` (`ANSWERS.toml` and `EXPLAIN.md`). The lesson reads the same message in REASON, under "A map that is not one".

### 36-03 check your explanation
**A good answer, about the Core proof `not_injective`:**

- *What I proved, and why the statement says what I meant:* "The flip detector is not injective: it is not true that different moves always get different values. The statement is `¬ Function.Injective isFlip`, the negation of the textbook definition applied to the map itself. I proved it from one element of the kernel: the quarter turn `r 1` is sent to 1 and is not the identity, and `injective_iff_map_eq_one` says an injective homomorphism sends only 1 to 1."
- *Which hypothesis or definition, if changed, breaks it:* "If the map were only a function, not a homomorphism, `injective_iff_map_eq_one` would not apply: one element sent to 1 would say nothing about other repeats. If I chose `r 0` in the helper, `g ≠ 1` would fail, because `r 0` is the identity. If `isFlip` sent every move except `r 0` to −1, it would no longer respect products (the quarter turn done twice is the half turn, sent to −1, while (−1) · (−1) is 1), so it could not be built as a homomorphism at all."
- *What this proof does not establish:* "It names one repeat, `r 1` and `r 0`, not all of them, and says nothing about other maps on the square. It trusts Mathlib's proof of `injective_iff_map_eq_one` and the evaluation `decide` does for `r 1 ≠ 1`."

**A weak answer:** "There are eight moves and only two values, so it can't be injective, and Lean agreed."

**Why it is weak:** the counting argument is true on paper, but it is not the proof that was written, and "Lean agreed" names no statement. The answer says nothing about the kernel, the step that makes one element enough, or about what the proof relies on.

## 36-04 · Subgroups and Lagrange as a tool

### 36-04-ex1 hint 1
The square's group has eight elements. Show that no subgroup `H` of it, whichever one it is, has exactly three. You never get to see `H`: the argument has to work for all of them at once.

### 36-04-ex1 hint 2
`≠` means "equal implies `False`", so `intro` gives you the assumption `Nat.card H = 3` and the goal `False`. Lagrange's theorem, `Subgroup.card_subgroup_dvd_card H`, says the size of `H` divides the size of the group. `DihedralGroup.nat_card` says that size is `2 * 4`. After two rewrites the divisibility fact is about numerals, and `omega` decides those.

### 36-04-ex1 hint 3
`intro h3`, then `have h := Subgroup.card_subgroup_dvd_card H`, then `rw [h3, DihedralGroup.nat_card] at h`. Look at `h` in the Infoview before the last tactic.

### 36-04-ex1 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/04-ex1-no-subgroup-of-three/NoSubgroupOfThree.lean`.

### 36-04-ex2 hint 1
The units modulo 10 form a group, and the claim is that every one of them, raised to the fourth power, is `1`. Lagrange's corollary gives `a ^ (size of the group) = 1`; the work is to show that the exponent 4 is that size.

### 36-04-ex2 hint 2
Your helper `totient_ten : Nat.totient 10 = 4` is a closed statement about numbers, so computation settles it: `rfl` evaluates the left side (lesson 36-04 shows it on another number). `decide` is refused in this exercise. In the main proof, rewrite the `4` into `Nat.totient 10` with the helper read backwards (`←`), then `Nat.totient 10` into `Fintype.card (ZMod 10)ˣ` with `ZMod.card_units_eq_totient` read backwards. The order matters: each rewrite needs the previous one's result in the goal. `ZMod.card_units`, the prime version, does not apply, since 10 is not prime.

### 36-04-ex2 hint 3
`rw [← totient_ten]`, then `rw [← ZMod.card_units_eq_totient]`, then the library's corollary of Lagrange, `pow_card_eq_one`, closes the goal with `exact`.

### 36-04-ex2 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/04-ex2-units-mod-ten/UnitsModTen.lean`.

### 36-04-st hint 1
Run `./prove check` on the teammate's file and read the message under the error, then read the two cards files in the same folder. Each answer is printed by Lean somewhere in those outputs.

### 36-04-st hint 2
The instance Lean could not find is on the line after "failed to synthesize instance of type class". The size in Mathlib's Lagrange is the function applied to `↥s` and to `α` on the card for `Subgroup.card_subgroup_dvd_card`. For the third question, the integers are infinite; find the card about `Nat.card` of an infinite type.

### 36-04-st hint 3
The instance is a `Fintype` instance for the subgroup seen as a type, written as Lean prints it. The size function is `Nat.card`. The card `Nat.card_eq_zero_of_infinite` gives the third answer.

### 36-04-st hint 4
The answers, with the files they come from, are in `math/solutions/chapters/36-structures-and-blueprints/exercises/04-st-two-sizes/ANSWERS.toml`.

### 36-04 check your explanation
**A good answer.** "I proved that every unit `a` modulo 10 satisfies `a ^ 4 = 1`. The statement takes `a` in `(ZMod 10)ˣ`, the residues that have an inverse, so it is about 1, 3, 7 and 9 and not about every residue: 2 is not a unit, and its fourth power is 6 modulo 10. The proof turns the exponent 4 into Euler's totient of 10 and then into the number of units, so that Lagrange's corollary, `pow_card_eq_one`, applies in the group of units. What breaks it: replace the units by all of `ZMod 10`, and the claim is false at 2; replace 4 by another exponent such as 2, and it is false at 3, whose square is 9. The proof does not show that 4 is the smallest such exponent for every unit, and it rests on Mathlib's `ZMod.card_units_eq_totient` and `pow_card_eq_one` as Mathlib proves them."

**A weak answer.** "I proved that a to the fourth is 1 modulo 10, by Lagrange."

**Why the weak one is weak.** It drops the condition that `a` is a unit, which is where the claim lives: as written, the sentence is false for 2. It names no hypothesis or definition whose change breaks the result, and it says nothing about what is assumed, such as the library facts that turn the exponent into the size of the group.

## 36-05 · Formalizing a paper result

### 36-05-ex1 hint 1
Two statements about a group in which every element squares to `1`. First: every element is its own inverse. Second: any two elements commute. The second proof must cite the first by name.

### 36-05-ex1 hint 2
For `inv_self`: `h g` says `g * g = 1`, so `g` undoes `g`, and Mathlib has a fact that turns "`a * b = 1`" into "`a⁻¹ = b`". Write `exact?` in place of the `sorry` to find it. For `comm_of_sq`: a chain of `rw` steps. Make `a * b` appear as an inverse, expand the inverse of a product, then remove each inverse with `inv_self`.

### 36-05-ex1 hint 3
`inv_self`: `exact inv_eq_of_mul_eq_one_right (h g)`. `comm_of_sq` starts `rw [← inv_self h (a * b), mul_inv_rev, …]`: the arrow `←` rewrites `a * b` into its inverse, and `mul_inv_rev` expands the inverse of a product.

### 36-05-ex1 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/05-ex1-squares-to-one/SquaresToOne.lean`, with a model explanation in `EXPLAIN.md` beside it.

### 36-05-ex2 hint 1
Every subgroup of a group of prime size is either the trivial subgroup or the whole group. First write the middle sentence of the paper proof as its own theorem, `card_one_or_p`: the size of `H` is 1 or `p`. Then use it.

### 36-05-ex2 hint 2
The statement of `card_one_or_p` takes the hypotheses of `eq_bot_or_eq_top`, `hp`, `h` and `H`, and concludes an "or" of two equations about `Nat.card H`. Its proof is two library facts in a row: Lagrange's theorem gives "divides `Nat.card G`", `h` turns that into "divides `p`", and the divisors-of-a-prime fact finishes. In the main proof, `rcases` on the helper gives one case per size; `left` and `right` pick the side.

### 36-05-ex2 hint 3
The library facts: `Subgroup.card_subgroup_dvd_card`, `Nat.Prime.eq_one_or_self_of_dvd`, `Subgroup.eq_bot_of_card_eq`, `Subgroup.eq_top_of_card_eq`. The last one asks for `[Finite ↥H]`, that the subgroup is finite, and Lean infers that from `Finite G` once `G` is known to be finite; start the main proof with `have : Finite G := Nat.finite_of_card_ne_zero (by rw [h]; exact hp.ne_zero)`.

### 36-05-ex2 hint 4
The full solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/05-ex2-only-two-subgroups/OnlyTwoSubgroups.lean`, with a model explanation in `EXPLAIN.md` beside it.

### 36-05-st hint 1
Three names from one stage of the blueprint: one declaration whose own proof is `sorry`, one that is blocked, and the one to prove next.

### 36-05-st hint 2
`./prove deps` prints a status after each declaration's line number: `proved`, `sorry` or `blocked`. For the third question, the list of uses is in the README, because a `sorry` proof cites nothing.

### 36-05-st hint 3
Take each `sorry` node, look up what it uses in the README's list, and ask whether all of those are `proved`. Only one `sorry` node passes.

### 36-05-st hint 4
The protected answers, with the reasoning behind each, are in `math/solutions/chapters/36-structures-and-blueprints/exercises/05-st-what-is-blocked/` (`ANSWERS.toml` and `EXPLAIN.md`).

### 36-05 check your explanation
**A good answer.** "`card_one_or_p` says: if `G` has prime size `p`, every subgroup `H` has size 1 or `p`. It needs `hp` because a non-prime size has other divisors, and `h` because Lagrange's theorem speaks of `Nat.card G`, and `h` turns that into `p`; these are the main statement's hypotheses, so the main proof can pass its own along. Without `hp`, a group of size 4 has a subgroup of size 2, which is neither the trivial subgroup nor the whole group. The proof does not establish that `⊥` and `⊤` are what the paper calls the trivial subgroup and the whole group; I read their definitions for that. It says nothing about Mathlib's own theorem of this result, which the imports leave out and which I did not compare with mine. What it rests on is the list `./prove axioms` prints for it, which I read instead of trusting the green check."

**A weak answer.** "I proved that a group of prime order has only trivial subgroups, using Lagrange. It passed the check, so it is right."

**Why the weak one is weak.** It names no hypothesis and no case that breaks without it, it calls `⊤` trivial, and "it passed the check" is the claim the third prompt asks you to bound: the check confirms the statement as written, not that the statement means what you wanted.

## Review, AI items, mixed item and gate

### 36-review hint 1
The pull request builds, and the ticket's acceptance check below it does not. Lean underlines the check, but the check is course text and cannot be wrong on its own. Which declaration does the check talk about, and what does that declaration send a flip to?

### 36-review hint 2
Read `toFun` in the teammate's `detector`. It does not look at its argument, so every move goes to the same value. `detector_rotation` is true of that map as well: a theorem about the rotations says nothing about the flips. The fix is in region `s1`, not in the check.

### 36-review hint 3
Write `toFun` as a `match` on the two kinds of moves, `r _` and `sr _`, as lesson 36-03's flip detector does for the square: the triangle's moves combine by the same pattern (two flips make a rotation). `map_one'` holds by `rfl`, since the `1` of `DihedralGroup 3` is `r 0`. `map_mul'` is a statement about every pair of moves, and `decide` checks all of them.

### 36-review hint 4
The fixed file is `math/solutions/chapters/36-structures-and-blueprints/review/FlipSign.lean`, and the model review comment is `REVIEW-ANSWER.md` beside it.

### 36-ai1 hint 1
Before you read any proof, compare statements: the contract fixes them, and an assistant may only fill the proofs. `./prove ai-check` with `--against` puts the two side by side for every theorem the contract names.

### 36-ai1 hint 2
Two statements gained a hypothesis, `Subgroup.zpowers g = ⊤`: "`g` generates the whole group". When is that true? Try `g = 1`: the subgroup it generates holds `1` and nothing else. For `assistant_hyp_fails`, rewrite with `Subgroup.zpowers_one_eq_bot`, then use that `⊥ ≠ ⊤` in a group with more than one element (`bot_ne_top`).

### 36-ai1 hint 3
For `pow_card_zpowers_mine`: `rw [Nat.card_zpowers]` turns the size of the subgroup into the order of `g`, and `pow_orderOf_eq_one g` closes what is left. For the main theorem, `obtain ⟨k, hk⟩ := card_zpowers_dvd g`, then `rw [hk, pow_mul, pow_card_zpowers_mine g, one_pow]`.

### 36-ai1 hint 4
The verdict and the evidence are in `math/solutions/chapters/36-structures-and-blueprints/ai/1-blueprint-gap/ANSWER.md`; the solved file is `BlueprintAudit.lean` beside it.

### 36-ai2 hint 1
A green build says that every proof Lean was given checks. An `axiom` is a declaration Lean was given no proof for. Ask `./prove axioms` what the instance rests on, then read that declaration as a sentence.

### 36-ai2 hint 2
`Tri.mul_assoc_law` is a statement about all 27 triples of rotations, assumed. The instance uses it for its `mul_assoc` field, and every Mathlib lemma about groups that the file uses on `Tri` reaches it through the instance. For `draft_not_assoc`, write the draft's table on paper and look for a triple where the two bracketings differ; start with triples where one bracketing passes through the wrong entry and the other does not.

### 36-ai2 hint 3
For `draft_not_assoc`: `intro h`, then `have h1 := h Tri.t1 Tri.t1 Tri.t1`, and `exact absurd h1 (by decide)`, since both sides compute. For `mul_assoc_proved`: `cases a <;> cases b <;> cases c <;> rfl`.

### 36-ai2 hint 4
The verdict and the evidence are in `math/solutions/chapters/36-structures-and-blueprints/ai/2-axiom-for-a-law/ANSWER.md`; the solved file is `TriangleTurns.lean` beside it.

### 36-mx hint 1
Check the claim on numbers first: -1 and 23 are 24 apart, and 24 is a multiple of 12. Then turn "the two readings are equal" into "their difference reads as `0`": that is a statement about one integer, the difference, and the clock's kernel is about one integer.

### 36-mx hint 2
Three rewrites change the goal's left side: `eq_comm` swaps the two readings, `← sub_eq_zero` turns `a = b` into `a - b = 0`, and `← Int.cast_sub` turns the difference of two readings into the reading of the difference. Watch which integer comes first in `n - m`.

### 36-mx hint 3
After `rw [eq_comm, ← sub_eq_zero, ← Int.cast_sub]`, the left side of the goal says that the integer `n - m`, read in `ZMod 12`, is `0` (the arrow `↑` marks the reading). `exact ZMod.intCast_zmod_eq_zero_iff_dvd (n - m) 12` closes it. For `minus_one_is_twenty_three`, `rw [same_hour]`, then `omega` checks that 12 divides `23 - -1`.

### 36-mx hint 4
The reference solution is `math/solutions/chapters/36-structures-and-blueprints/exercises/mx-clock-arithmetic/SameHour.lean`.

### 36-gate hint 1
Part A: lesson 36-01 proved the right inverse by cancelling on the left, and its last step needed `a * 1 = a`, which `LeftGroup` does not give you. Look for an argument that uses only the three laws you have, and prove the right inverse first: the right identity follows from it. Part B: write the requirement's sentence with one clause for `1` and one for products, then answer each kill on paper before you write any Lean.

### 36-gate hint 2
Part A: an element `x` with `x * x = x` must be `1`, using only the left laws (multiply both sides on the left by `x⁻¹`). Then show that `a * a⁻¹` is such an element. State that lemma in `helpers` under a name of your own. Part B: the definition is a conjunction of `f 1 = 1` and a statement about every `a` and `b`. The `kills_` theorems start with `intro h` and take the definition apart with `obtain`. Each one breaks one of the two clauses: before you write it, compute both clauses for that map on paper and see which one fails, and at which numbers.

### 36-gate hint 3
Part A: `calc x = 1 * x`, then `_ = x⁻¹ * x * x`, `_ = x⁻¹ * (x * x)`, `_ = x⁻¹ * x`, `_ = 1`, one law per step. For the right inverse, `apply` your lemma and show `a * a⁻¹ * (a * a⁻¹) = a * a⁻¹` with two `LeftGroup.mul_assoc` rewrites, then `LeftGroup.inv_mul_cancel` and `LeftGroup.one_mul`. For the right identity, `rw [← LeftGroup.inv_mul_cancel a, ← LeftGroup.mul_assoc]` and the right inverse. Part B: the power statement goes by `induction n`, with `pow_zero` and `pow_succ`; the `n = 0` case is where the clause about `1` is used. `natAbs_then_square` and `natAbs_of_pow` need `fun z : ℤ => z.natAbs` as a homomorphism: state that as a helper of your own, with `Int.natAbs_mul` as its product clause. When a goal shows `(fun x => …) a`, `simp only [h]` reduces it before it rewrites.

### 36-gate hint 4
The reference solution is `math/solutions/chapters/36-structures-and-blueprints/gate/StructuresGate.lean`. Opening this hint marks the gate "passed with help"; mastery needs one pass without hints 3 and 4, on the gate or the twin.

### 36-gate-twin hint 1
Part A is the gate's Part A in a mirror: the laws you have act on the right, so the argument that worked from the left works from the right, with every product read the other way round. Part B: the requirement has three clauses; one consequence you need, that `f 0 = 0`, is not among them, and you prove it from the clause about sums.

### 36-gate-twin hint 2
Part A: an element with `x * x = x` is `1`, now by multiplying on the right by `x⁻¹`; then `a⁻¹ * a` is such an element. Part B: `f 0 = f (0 + 0) = f 0 + f 0`, and cancelling `f 0` in the ring `S` (`add_left_cancel`) gives `f 0 = 0`. Then `f (-a) + f a = f (-a + a) = f 0 = 0`, and an element that adds to `f a` to give `0` is `-f a`.

### 36-gate-twin hint 3
Part A: show `a⁻¹ * a * (a⁻¹ * a) = a⁻¹ * (a * a⁻¹) * a` with three `RightGroup.mul_assoc` rewrites, then `RightGroup.mul_inv_cancel` and `RightGroup.mul_one`. For the left identity, `rw [← RightGroup.mul_inv_cancel a, RightGroup.mul_assoc]` and your left inverse. Part B: `neg_add_cancel` and `eq_neg_of_add_eq_zero_left` finish the negative; `Int.cast_one`, `Int.cast_add` and `Int.cast_mul` are the three clauses of `holds_family`. For `kills_shear`, evaluate the product clause at `Prod.mk 1 0` twice and let `decide` compare the sides. `fst_of_diag` and `cast_of_fst` both pass through the first coordinate, `fun p : ℤ × ℤ => p.1`: state that it is a ring homomorphism as a helper of your own (each clause holds by `rfl`).

### 36-gate-twin hint 4
The reference solution is `math/solutions/chapters/36-structures-and-blueprints/gate/twin/StructuresGateTwin.lean`. Opening this hint marks the twin "passed with help".

### 36-gate paper rubric
Give yourself one point for each line your proof meets. The lines follow the plan of hint 2 (a lemma about an element with `x · x = x`, then `x = a · a⁻¹`); a proof by another plan earns the first two points when every equality names its law and no step uses `a · 1 = a`.

- **The lemma, with its laws named.** `x = 1 · x` (left identity), `= (x⁻¹ · x) · x` (left inverse, read from right to left), `= x⁻¹ · (x · x)` (associativity), `= x⁻¹ · x` (the hypothesis `x · x = x`), `= 1` (left inverse). Five equalities, each with its law.
- **The idempotent.** `(a · a⁻¹) · (a · a⁻¹) = a · (a⁻¹ · (a · a⁻¹))` and then `= a · ((a⁻¹ · a) · a⁻¹)` (associativity, twice), `= a · (1 · a⁻¹)` (left inverse), `= a · a⁻¹` (left identity). Then the lemma gives `a · a⁻¹ = 1`.
- **Question 2.** Cancelling needs `a⁻¹ · 1 = a⁻¹`, the right identity, on the right-hand side; it is what the gate asks you to prove, so using it would be circular.
- **Question 3.** `a · 1 = a · (a⁻¹ · a) = (a · a⁻¹) · a = 1 · a = a`: left inverse read backwards, associativity, the right inverse proved in question 1, left identity.
- **Question 4.** No: the natural numbers under multiplication, with `1`, are associative with an identity, and `0` (or `2`) has no inverse. A set with no inverses is a monoid, not a group.

A weak answer says "multiply `a · a⁻¹ = x` by `a⁻¹` on the left and cancel". It skips which law each step uses, and the equation it cancels in has `a⁻¹ · 1` on its right-hand side, which equals `a⁻¹` only by the right identity: the law the exercise asks you to prove.

### 36-gate-twin paper rubric
Give yourself one point for each line your proof meets. The lines follow the plan of hint 2 (a lemma about an element with `x · x = x`, then `x = a⁻¹ · a`); a proof by another plan earns the first two points when every equality names its law and no step uses `1 · a = a`.

- **The lemma, with its laws named.** `x = x · 1` (right identity), `= x · (x · x⁻¹)` (right inverse, read backwards), `= (x · x) · x⁻¹` (associativity), `= x · x⁻¹` (the hypothesis), `= 1` (right inverse).
- **The idempotent.** `(a⁻¹ · a) · (a⁻¹ · a) = (a⁻¹ · (a · a⁻¹)) · a` (associativity), `= (a⁻¹ · 1) · a` (right inverse), `= a⁻¹ · a` (right identity). The first equality is associativity used twice: `(a⁻¹ · a) · (a⁻¹ · a) = ((a⁻¹ · a) · a⁻¹) · a = (a⁻¹ · (a · a⁻¹)) · a`. Then the lemma gives `a⁻¹ · a = 1`.
- **Question 2.** Each step of the gate's proof, with every product reversed; the right identity `a · 1 = a` takes the place of `1 · a = a`, and the right inverse the place of the left inverse.
- **Question 3.** `f(0) = f(0 + 0)` (0 is the identity for `+` in `R`), `= f(0) + f(0)` (the clause about sums), and then add `-f(0)` to both sides: `0 = f(0) + (-f(0)) = (f(0) + f(0)) + (-f(0)) = f(0)`. The last step uses that every element of `S` has a negative, together with associativity of `+`; cancellation of addition in `S` (`add_left_cancel`) packages the same step.
- **Question 4.** In `ℕ` there is no `-f(0)`, but addition still cancels: `a + b = a + c` gives `b = c`. So `f(0) = f(0) + f(0)` still gives `f(0) = 0`; the step that needs care is the one that subtracted, and cancellation replaces it.

A weak answer says "the right laws are the left laws in a mirror, so the same holds". It is the right idea, and it is not a proof: it names no equality and no law, and the mirror argument has to be written out to check that each step still has a law behind it.
