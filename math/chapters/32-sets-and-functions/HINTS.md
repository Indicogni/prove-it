<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 32 · Sets, functions and classical logic

Four hints for every exercise, the Mixed item, the review, the AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal (an equation of sets, an inclusion, a membership, a negation, an existence) and the move that opens it.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 32-01 · A set is a predicate

### 32-01-ex1 hint 1
`six_sub_two`: every number that six divides is a number that two divides. `fourteen_mem`: 14 is in the set of even numbers, which means 14 is `r + r` for some `r`.

### 32-01-ex1 hint 2
`six_sub_two` is an inclusion, `∀ x, x ∈ s → x ∈ t` underneath, so it opens with `intro`, as the model does. After that, `hn` is `6 ∣ n` and the goal is `2 ∣ n`, by definition. Divisibility chains: from `2 ∣ 6` and `6 ∣ n` you get `2 ∣ n`. `fourteen_mem` is a membership, so it is the predicate `Even 14`, an `∃`: give a witness and a proof of the equation, as an anonymous pair.

### 32-01-ex1 hint 3
The first line of `six_sub_two` is `intro n hn`, as in the model. The model's `⟨2, rfl⟩` proves `2 ∣ 4` because `4 = 2 * 2`; ask which number `c` makes `6 = 2 * c`. For `fourteen_mem`, which `r` makes `14 = r + r`?

### 32-01-ex1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/01-ex1-multiples-inside-multiples/MultiplesInside.lean`.

### 32-01-ex2 hint 1
`odds_two_ways`: a number has remainder 1 on division by 2 exactly when it is odd, so the two sets have the same members. `evens_shift`: if `n` is even, then `n + 1` is odd.

### 32-01-ex2 hint 2
`odds_two_ways` is an equation of sets: `ext n` turns it into `n ∈ {n | n % 2 = 1} ↔ n ∈ {n | Odd n}`. Take each predicate out of its box, then use the library fact that links `Odd n` and remainders. `evens_shift` is an inclusion: take an element and its membership. The membership is `Even n`, an `∃`, so it can be taken apart into a witness `r` and an equation; the goal `Odd (n + 1)` is an `∃` too.

### 32-01-ex2 hint 3
`odds_two_ways` starts `ext n`, then `rw [Set.mem_ofPred_eq, Set.mem_ofPred_eq]`; `Nat.odd_iff` (its card is in the lesson) finishes it. `evens_shift` starts `rintro n ⟨r, hr⟩`, which leaves `hr : n = r + r`. `Odd (n + 1)` asks for a `k` with `n + 1 = 2 * k + 1`; give `r`, and `omega` proves the equation from `hr`.

### 32-01-ex2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/01-ex2-odd-numbers-two-ways/OddTwoWays.lean`.

### 32-01-st hint 1
In the demo, follow the goal step by step: it starts as a membership in `below 5`, and the teammate expected the numbers under 5 to be in it. For your proof: 3 is under 5, and every number under 5 is under 7.

### 32-01-st hint 2
Read the goal after `unfold below` (anchor `b1`): the parameter 5 has disappeared from it. Each `n` inside the braces is the bound one, and the editor's warning on `def below` says the parameter is never used. In `BelowFixed.lean`, a membership in `below 5` is `m < 5` by definition; `omega` cannot see that until the goal or the hypothesis says it in arithmetic.

### 32-01-st hint 3
After `unfold below` the goal is `3 ∈ {n | n < n}`, so no number is in the set; after the `rw` line it is the false inequality `3 < 3`. In your proof, `change 3 < 5` restates the first goal. For `below_mono`, start `intro m hm`, then name the fact with `have h : m < 5 := hm` and restate the goal with `change m < 7` before `omega`.

### 32-01-st hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/01-st-the-captured-name/BelowFixed.lean`, and the answers with their reasons are in `EXPLAIN.md` in the same folder.

### 32-01 check your explanation
**A good answer, for 32-01-ex2 (odd numbers two ways):**

- *What I proved, and why the statement says what I meant:* "The numbers with remainder 1 on division by 2 are exactly the odd numbers: an equation of two sets of natural numbers, proved by showing that every `n` is in one exactly when it is in the other. And every even number is one less than an odd number: the even numbers sit inside the set of `n` with `n + 1` odd."
- *Which hypothesis or definition, if changed, breaks it:* "With remainder 0 in place of 1, the first equation is false: 1 is odd, and its remainder is not 0. If `Odd` meant `∃ k, n = 2 * k` the first equation would fail, and the second needs the `+ 1`: an even `n` is not odd itself."
- *What this proof does not establish:* "It rests on Mathlib's definitions of `Even` and `Odd` and on `Nat.odd_iff`, and its axioms include those of `Set.ext`. It is about `ℕ` only, and it does not list or count the odd numbers."

**A weak answer:** "I used ext and rw and omega, and the two sets came out equal."

**Why it is weak:** it names moves, not the claim; it does not say what membership in each set means or which definition the proof depends on, and it says nothing about what is left out.

## 32-02 · Set algebra by element chasing

### 32-02-ex1 hint 1
`union_swap_sub`: take any `x` that is in `s` or in `t`, and show that it is in `t` or in `s`. `diff_sub_self`: take any `x` that is in `s` and not in `t`, and show that it is in `s`.

### 32-02-ex1 hint 2
Both goals are inclusions, so the first move takes an element and its membership: `rintro x <pattern>`, as in the worked `inter_swap_sub`. Membership in a union is an "or", so its pattern has two alternatives and gives one goal per side; each goal is then an "or" you prove by choosing a side. Membership in a difference is an "and" (in `s`, not in `t`), so its pattern has two halves, and you need only the first.

### 32-02-ex1 hint 3
`union_swap_sub` starts `rintro x (hs | ht)`; in the case `hs : x ∈ s`, the side of `t ∪ s` you can prove is the right one. `diff_sub_self` starts `rintro x ⟨hs, _⟩`.

### 32-02-ex1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/02-ex1-swap-the-union/UnionSwap.lean`.

### 32-02-ex2 hint 1
`diff_union_eq`: an element of `s` that is in neither `t` nor `u` is the same as an element of `s` not in `t` that is also an element of `s` not in `u`. `suspended_editors_disjoint`: no user is both an editor who is not suspended and a suspended user, so the intersection has no elements, like `∅`.

### 32-02-ex2 hint 2
Both goals are equations of sets: `ext x` turns each into an "iff" about one element, and `constructor` splits the "iff" into two directions. Each direction is a chase: take the hypothesis apart with a `rintro` pattern, build the goal with `⟨_, _⟩`. A "not" in the goal, such as `¬x ∈ t`, is a function into `False` (lesson 05-03): build it with `fun ht => …`. A "not" in a hypothesis is that function: apply it. For `∅`, a membership `x ∈ ∅` is `False` by definition, and `False` has no cases: `rintro ⟨⟩` on an arrow out of it (or `cases h` on a hypothesis `h : x ∈ ∅`) closes the goal. Or, after `ext x`, rewrite each membership into connectives with `simp only` and the lemmas from the lesson's table for the operations in the goal (`Set.mem_sdiff`, `Set.mem_union`, `Set.mem_inter_iff`), and finish with `tauto`.

### 32-02-ex2 hint 3
`diff_union_eq`, left to right: `rintro ⟨hs, htu⟩`, where `htu : ¬x ∈ t ∪ u`; then `fun ht => htu (Or.inl ht)` proves `¬x ∈ t`. Right to left: `rintro ⟨⟨hs, hnt⟩, ⟨_, hnu⟩⟩`, then `refine ⟨hs, ?_⟩` and split the remaining `x ∈ t ∪ u` with `rintro (ht | hu)`. `suspended_editors_disjoint`, left to right: `rintro ⟨⟨_, hns⟩, hs⟩`; the other direction is `rintro ⟨⟩`, because the membership `u ∈ ∅` it takes apart is `False`.

### 32-02-ex2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/02-ex2-minus-a-union/MinusUnion.lean`.

### 32-02-st hint 1
The teammate's goal is an equation between two sets of users. One tactic turned it into a statement about one user, and the next one failed. Find where the form of the goal changed, then read the goal that `tauto` printed when it failed.

### 32-02-st hint 2
Put the cursor at the end of the `ext u` line, then at the end of the `tauto` line, and read the Infoview each time. Before the first line the goal has `=` between sets; after it, `↔` between memberships. In the goal `tauto` received, look for `∧`, `∨` or `¬`: there are none, only `∈` of a `\` and of a `∪`. The table in REASON of lesson 32-02 names the lemma for each operation.

### 32-02-st hint 3
The first answer is the tactic on the first line of the proof. The second is the lemma in the row of `s \ t` of the lesson's table. For the proof, keep the teammate's two lines and put a `simp only […]` with the two membership lemmas between them.

### 32-02-st hint 4
The full solution, its answers and its explanation are in `math/solutions/chapters/32-sets-and-functions/exercises/02-st-what-tauto-saw/`.

### 32-02 check your explanation
**A good answer, for 32-02-ex2 (minus a union, and the share-policy fact):**

- *What I proved, and why the statement says what I meant:* "Removing `t ∪ u` from `s` leaves exactly the elements that removing `t` and removing `u` both leave; and in the share policy, no user is both an editor who is not suspended and a suspended user. Each is an equation of sets, so it says the two sides have the same elements for every element, which `ext` makes explicit."
- *Which hypothesis or definition, if changed, breaks it:* "If the right side of the first law were `(s \ t) ∪ (s \ u)`, the equation would be false: an element of `s` in `t` but not in `u` is on the right and not on the left. If the second statement used `editors` in place of `editors \ suspended`, it would be false for any suspended editor."
- *What this proof does not establish:* "Anything about how a service stores users or checks membership, or about finite sets. The proofs rest on Mathlib's definitions of `∩`, `∪`, `\` and `∅`, and on `propext` and `Quot.sound`, which `ext` brings in."

**A weak answer:** "I used `ext`, took the hypotheses apart and built the other side, and Lean accepted it."

**Why it is weak:** it lists tactics instead of saying what the equation means for one element, names no change that would make a statement false, and says nothing about what the sets leave out.

## 32-03 · Functions

### 32-03-ex1 hint 1
`image_inter_sub`: if `x` is in both `s` and `t`, then `f x` is an output of an input from `s`, and also of an input from `t`. `sub_preimage_image`: a point `x` of `s` is sent to `f x`, and `f x` is an output of an input from `s`.

### 32-03-ex1 hint 2
The first goal is an inclusion, so its first move takes a point and its membership: `rintro y ⟨x, hx, rfl⟩`, as in the worked proof. Here `hx` would be a membership in `s ∩ t`, an "and", so you can split it inside the pattern. The goal is then a membership in an intersection: build it with `⟨_, _⟩`, one image membership per side. The second goal is an inclusion into a preimage: take a point and its membership with `intro`, and read the goal as the worked `preimage_union_eq` taught you, a membership of the value `f x`.

### 32-03-ex1 hint 3
`image_inter_sub` starts `rintro y ⟨x, ⟨hs, ht⟩, rfl⟩`; each side of the goal is then `⟨x, _, rfl⟩`. `sub_preimage_image` starts `intro x hx`; the goal `x ∈ f ⁻¹' (f '' s)` is `f x ∈ f '' s`, which `⟨x, hx, rfl⟩` builds, as in `image_sub_image_union`.

### 32-03-ex1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/03-ex1-image-of-an-intersection/ImageInter.lean`.

### 32-03-ex2 hint 1
You are proving that some set is never `f a`, whatever `a` is. Which set could disagree with every `f a`, each in its own place?

### 32-03-ex2 hint 2
The plan, in three steps. (1) The goal is a negation, so it is an arrow into `False` (lesson 05-03): assume that `f` is surjective and aim for `False`. (2) A surjective `f` hits any set you name. Name the diagonal set, the elements that are not in the set `f` gives them, and get the `a` that `f` sends to it. (3) Do not split on whether `a ∈ f a`: that split uses excluded middle, and this item refuses it. First show `a ∉ f a`, by assuming `a ∈ f a` and reaching `False` from what `ha` says about the diagonal set; then use that fact twice: it shows that `a` is in the diagonal set, and so in `f a`, which it says is impossible (the lesson's "On paper" box, figure I102, and `demos/IffNotSelf.lean`).

### 32-03-ex2 hint 3
`intro hf`, then `obtain ⟨a, ha⟩ := hf {x | x ∉ f x}`. Now `ha : f a = {x | x ∉ f x}`. Prove `have h1 : a ∉ f a` first: assume `h : a ∈ f a`, and `rw [ha] at` a copy of `h` to learn that `a` is in the diagonal set, which says `a ∉ f a`. Then `h1` itself shows `a` is in the diagonal set; `rw [ha]` turns the goal `a ∈ f a` into exactly that.

### 32-03-ex2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/03-ex2-cantors-theorem/Cantor.lean`.

### 32-03-st hint 1
The teammate claims that two integers with the same square are equal. Before you look for the next line, ask whether that is true.

### 32-03-st hint 2
Put the cursor at the end of the `simp only at h` line and read the Infoview. The state holds two integers `a` and `b`, one equation between their squares, and the goal `a = b`. If some `a` and `b` make the equation true and the goal false, no next line exists. For the proof, `¬ Function.Injective …` is an arrow into `False`: assume injectivity, and give it two different inputs with equal squares.

### 32-03-st hint 3
The first answer is `no`. For the second, square `3` and look for another integer with the same square. For the proof: `intro h`, then `have h1 : (1 : ℤ) = -1 := h (by norm_num)`, which asks `h` to turn "equal squares" into "equal inputs".

### 32-03-st hint 4
The full solution, its answers and its explanation are in `math/solutions/chapters/32-sets-and-functions/exercises/03-st-squares-collide/`.

### 32-03-ex3 hint 1
Going back along `f` and then forward again lands you in `t`. For a surjective `f`, it also reaches every point of `t`.

### 32-03-ex3 hint 2
The goal is an equation of sets: `ext y`, then `constructor` for the two directions. Left to right, take the image membership apart with `rintro ⟨x, hx, rfl⟩`; `hx` is a preimage membership, which is `f x ∈ t` by definition. Right to left, you hold `y ∈ t` and need some `x` with `f x = y`: that is what `hf y` gives.

### 32-03-ex3 hint 3
Right to left: `intro hy`, then `obtain ⟨x, rfl⟩ := hf y`, which replaces `y` by `f x` everywhere; finish with `exact ⟨x, hy, rfl⟩`. Left to right closes with `exact hx` after the `rintro`.

### 32-03-ex3 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/03-ex3-image-of-a-preimage/ImagePreimage.lean`.

### 32-03 check your explanation
**A good answer, for 32-03-ex2 (Cantor's theorem):**

- *What I proved, and why the statement says what I meant:* "For every type `α` and every `f : α → Set α`, some set of elements of `α` is not `f a` for any `a`; that is what `¬ Function.Surjective f` says. The proof names the set: the elements not in their own image set. If `f a` were that set, `a` would be in it exactly when it is not."
- *Which hypothesis or definition, if changed, breaks it:* "If the codomain were `α` instead of `Set α`, the statement would be false: the identity map is surjective. If the diagonal set were `{x | x ∈ f x}`, the argument would fail, because asking whether `a` is in it produces no clash."
- *What this proof does not establish:* "Only the half of 'α is smaller than its power set' that says no map is onto; with the one-to-one map sending `a` to `{a}` it gives the strict inequality, which I did not state, and it says nothing about the real numbers directly. The proof assumes surjectivity and derives `False` without a case split, so it uses no classical step."

**A weak answer:** "I took the diagonal set and got a contradiction, so `f` is not surjective."

**Why it is weak:** it does not say which set is missed or why `f a` cannot be it, names no change that would break the theorem, and says nothing about what the theorem leaves out.

## 32-04 · Choice and `noncomputable`

### 32-04-ex1 hint 1
`nonneg_of_forall`: a real number that is never below `-ε`, however small the positive `ε`, is not negative. `in_image_of_forall`: if every id missing from the image of `s` differs from `n`, then `n` is not missing, so it is in the image.

### 32-04-ex1 hint 2
Both goals are hard to reach going forward: no single `ε` gives `0 ≤ x`, and to use `h` for `in_image_of_forall` you would first have to know whether `n` is in the image. Neither goal is a negation. `contrapose! h` swaps the goal and `h`, negates both and pushes the negations in, exactly as in the ε squeeze and the missing id worked above each GAP. Read the new goal in the Infoview before the next line.

### 32-04-ex1 hint 3
In `nonneg_of_forall`, after `contrapose! h` the goal asks for a positive `ε` with `x < -ε`; half of `-x` works, and `linarith` proves each of its two facts. In `in_image_of_forall`, after `contrapose! h` the hypothesis says `n ∉ f '' s` and the goal asks for an `m` missing from the image with `m = n`: give `n` itself, then `h`, then `rfl`.

### 32-04-ex1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/04-ex1-turn-it-around/TurnItAround.lean`. Compare each GAP with the worked theorem above it: the first line is the same.

### 32-04-ex2 hint 1
Build a function `g` that goes back from `β` to `α` and lands on a point that `f` sends to the right place, for every `b`. Then show that `g` never sends two different points to the same place.

### 32-04-ex2 hint 2
The goal is an `∃` with a conjunction inside. `hf` has the shape `∀ b, ∃ a, f a = b`, the shape the `choose` tactic turns into a function and its property, as in the right inverse. So: build `g` and its property from `hf` first, give the first two parts of the goal and leave injectivity as a goal of its own (`refine` with a `?_`). For injectivity, `intro` takes `b₁`, `b₂` and the equation `g b₁ = g b₂`; each `b` can be written as `f (g b)`, by the property of `g`, so rewrite the goal that way, from right to left, then use the equation. That last part uses no choice: any right inverse is injective, and only its existence needs choice.

### 32-04-ex2 hint 3
Start with `choose g hg using hf`, then `refine ⟨g, hg, ?_⟩`. For injectivity: `intro b₁ b₂ h`, then rewrite the goal right to left with `hg b₁` and `hg b₂`, and finish with `h`.

### 32-04-ex2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/04-ex2-a-right-inverse-is-injective/RightInverseInjective.lean`. Its first line is the right inverse's first line, `examples/RightInverse.lean`.

### 32-04-st hint 1
The teammate's statement: if `y` is at most `x + ε` for every positive `ε`, then `y` is at most `x`. Their attempt turns it around, then commits to the witness `y - x`.

### 32-04-st hint 2
Read the goal at each anchor of `demos/SqueezeAttempt.lean`. A goal is provable when some proof of it exists, not only when you have one. At `w1`, is there some positive `ε` with `x + ε < y` when `x < y`? At `w2`, try `x := 0` and `y := 1` in each part of the goal.

### 32-04-st hint 3
The step is the `use`: `x + (y - x)` is `y`, and `y < y` is false. For the proof, turn the statement around as the teammate did, then give a witness strictly between `0` and `y - x`: `exact ⟨(y - x) / 2, by linarith, by linarith⟩`.

### 32-04-st hint 4
The answers and the proof are in `math/solutions/chapters/32-sets-and-functions/exercises/04-st-the-witness-that-touches/` (`ANSWERS.toml` and `Squeeze.lean`); the ε squeeze in lesson 32-04 has the same shape.

### 32-04 check your explanation
**A good answer, for 32-04-ex2 (a right inverse is injective):**

- *What I proved, and why the statement says what I meant:* "Every surjection `f` has a function `g` going back with `f (g b) = b` for every `b`, and that `g` is injective. The statement says a `g` exists with both properties; it is about every surjection between any two types."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hf` there is nothing to choose from: a function that misses some `b` has no `g` with `f (g b) = b`. The injectivity part uses only the property `f (g b) = b`, so it holds for every right inverse, chosen or computed."
- *What this proof does not establish:* "How to compute `g`. The proof rests on `Classical.choice`, so `g` is a function nobody can run; a program that needs it must build one, for example by searching a finite domain, and prove it correct."

**A weak answer:** "I proved that the inverse of `f` is injective, using `choose`." It says "the inverse", as if there were one, and misses that `g` is only a right inverse, one of possibly many; and it says nothing about choice or about computing `g`, which is what this lesson is about.

## 32-05 · `Finset` versus `Set`, relations and quotients

### 32-05-ex1 hint 1
Two things to show. First, that "same hour" is reflexive, symmetric and transitive, as "same remainder" is in the model. Second, that 3600 and 7199 fall in the same hour while 3599 and 3600 do not.

### 32-05-ex1 hint 2
`sameHour a b` is an `∃` with an "and" inside: some hour `h` with `a / 3600 = h` and `b / 3600 = h`. The model's term was about an equation, so each field needs a new proof: reflexive names the hour `a / 3600`; symmetric takes the hour apart and swaps its two facts; transitive takes two hours apart, and `omega` shows that the first hour holds the third timestamp. For `sameHour_example`, `decide` has no algorithm for an `∃` over every natural number, the same kind of problem as `2 ≈ 7` in lesson 32-05.

### 32-05-ex1 hint 3
For `g1`: `constructor`, then `intro a` and `exact ⟨a / 3600, rfl, rfl⟩`; `rintro a b ⟨h, ha, hb⟩` and `exact ⟨h, hb, ha⟩`; `rintro a b c ⟨h, ha, hb⟩ ⟨k, hb', hc⟩` and `exact ⟨h, ha, by omega⟩`. For `g2`: `constructor`; the first half is `⟨1, by decide, by decide⟩`; the second starts `rintro ⟨h, h1, h2⟩` and ends with `omega`.

### 32-05-ex1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/05-ex1-same-hour/SameHour.lean`; the model's plan, one goal per field after `constructor`, is the minute buckets in `examples/MinuteBuckets.lean`.

### 32-05-ex2 hint 1
Three facts about classes of "same value under `f`": two classes are equal exactly when `f` agrees on the two elements; `classValue f` on the class of `a` is `f a`; and two classes with the same `classValue` are the same class.

### 32-05-ex2 hint 2
`mk_eq_iff` is an "if and only if": `constructor` gives two arrows, one for each of the quotient's two rules. In `kerSetoid f`, `a ≈ b` is `f a = f b` by definition, so `Quotient.sound` and `Quotient.exact` apply. Introduce the hypothesis by name first and pass it to the rule (`intro h`, then `exact Quotient.sound h`): Lean then checks `h` against `a ≈ b` by unfolding the relation. `classValue_mk` is a computation. For `classValue_injective`, after `intro x y h` the classes `x` and `y` are not yet the class of anything you can name; `Quotient.ind` turns each into one.

### 32-05-ex2 hint 3
`classValue_mk` is `rfl`. For injectivity: `intro x y h`, then `induction x using Quotient.ind`, then `induction y using Quotient.ind`. The elements come out with names Lean made up (`a✝`); to name them yourself, write `induction x using Quotient.ind with | _ a => …`. Then `h` says `f a = f b`, and one rule finishes.

### 32-05-ex2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/05-ex2-classes-of-a-function/KernelClasses.lean`; `two_eq_seven` and `two_ne_three` in `demos/QuotientParts.lean` use the same two rules.

### 32-05-st hint 1
The teammate wants "within one second" to be an equivalence. An equivalence needs three fields: reflexive, symmetric, transitive. Two of them went through.

### 32-05-st hint 2
Read the state after the line that ends `-- @at t2`. It holds two hypotheses and asks for a third fact. Try to break it: pick `y` within one of `x`, and `z` within one of `y`, as far from `x` as you can.

### 32-05-st hint 3
The transitive field fails on 0, 1 and 2. For the proof, take the assumed equivalence apart into its three fields and keep the last: `rintro ⟨-, -, htrans⟩`. Then apply `htrans` to those numbers: `have h02 : WithinOne 0 2 := htrans (y := 1) ⟨by omega, by omega⟩ ⟨by omega, by omega⟩`. Then unfold `WithinOne` in `h02`.

### 32-05-st hint 4
The answers and the proof are in `math/solutions/chapters/32-sets-and-functions/exercises/05-st-close-is-not-equal/` (`ANSWERS.toml` and `CloseIsNotEqual.lean`).

### 32-05 check your explanation
**A good answer, for 32-05-ex2 (classes of a function):**

- *What I proved, and why the statement says what I meant:* "For any function `f`, two classes of 'same value under `f`' are equal exactly when `f` agrees on the two elements, and reading `f` off a class tells different classes apart. The statements use only `Quotient.mk`, so they talk about classes, never about a chosen element."
- *Which hypothesis or definition, if changed, breaks it:* "The relation inside `kerSetoid f` must be exactly `f a = f b`. With a coarser relation, such as 'always related', `classValue` could not be defined, because `Quotient.lift` needs `f` to agree on related elements; with a finer one, `mk_eq_iff` fails in the direction from `f a = f b` to equal classes."
- *What this proof does not establish:* "Which values `classValue f` reaches: injective is not onto. Nor anything about deciding, in a program, whether two classes are equal. An equation of classes rests on `Quot.sound`, an axiom of Lean's quotient types."

**A weak answer:** "I proved the quotient is injective." A quotient is a type, not a function; the injective map is `classValue f`, and the answer says nothing about which axiom the equation of classes uses or what the relation has to be.

## Mixed, review, AI items and gate

### 32-mx hint 1
For every `n`, twice the `n`-th triangle number is `n * (n + 1)`. Membership in the set is that equation.

### 32-mx hint 2
A statement about every natural number, where `triangle (n + 1)` is defined from `triangle n`: that is induction on `n`. In the step, the hypothesis is a membership too; read it as the equation it is, and make the goal show what `triangle (k + 1)` unfolds to.

### 32-mx hint 3
`induction n with`, then `| zero => rfl`. In `| succ k ih =>`: `change 2 * (triangle k + (k + 1)) = (k + 1) * (k + 1 + 1)`, then `have ih' : 2 * triangle k = k * (k + 1) := ih`. Distribute the `2` with `rw [Nat.mul_add]`, rewrite with `ih'`, and let `ring` check the rest. `omega` cannot: the equation multiplies `k` by itself.

### 32-mx hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/exercises/mx-triangles-in-a-set/TriangleSet.lean`.

### 32-review hint 1
The docstring promises that, for a one-to-one map, the image of an intersection equals the intersection of the images. The report shows two messages about this one lemma: a warning on the hypothesis `hf`, and an error in the course check below it. Read both before you read the proof.

### 32-review hint 2
Compare the docstring with the statement word by word: `=` is "equals", `⊆` is "is a subset of". An equation of sets is two inclusions, and lesson 32-03 proves one of them for every map. A hypothesis that the proof never uses is a sign that the statement asks for less than its author meant (lesson 12-02 reads this warning; 12-01 is about statements that say less than the spec).

### 32-review hint 3
State `=`, then `ext y` and `constructor`. The teammate's two lines prove the first direction. For the second, `rintro ⟨⟨a, ha, rfl⟩, ⟨b, hb, hab⟩⟩` names the two preimages; `hf hab` says `b = a`.

### 32-review hint 4
The fixed proof is `math/solutions/chapters/32-sets-and-functions/review/ImageInter.lean`, and a model review comment is `math/solutions/chapters/32-sets-and-functions/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

### 32-ai1 hint 1
The spec says every even number is in `S`. Read the assistant's definition the same way: for every what, what holds? The two definitions should agree on every set, and the theorems test them on four sets and two families.

### 32-ai1 hint 2
In `∀ x : S, …` the set `S` stands where a type is expected, so `x` ranges over the subtype of `S`: elements of `S` with their proofs of membership (lesson 32-01). The definition is about the elements of `S`, not about the even numbers. Which inclusion between `S` and the evens does each version state? On which set do the two agree?

### 32-ai1 hint 3
Your definition: `∀ n, Even n → n ∈ S`. For a kill, `intro h` and apply `h` to an even number that is missing, such as `h 0 ⟨0, rfl⟩`. For a family, `obtain ⟨r, rfl⟩ := hn` names the half, `change` shows the membership as an inequality, and `omega` closes it. For `assistant_empty`, a value `x` of the empty subtype carries `x.2`, a proof of `False`.

### 32-ai1 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/ai/1-set-type-confusion/EvenSets.lean`, and the verdict with its evidence is `ANSWER.md` in the same folder. Write your own verdict before you open it.

### 32-ai2 hint 1
The ticket claims a bijection: one-to-one and onto. Read the assistant's statement without its name and say which of the two it states.

### 32-ai2 hint 2
`Function.Bijective f` is a conjunction (lesson 32-03), so `constructor` splits it into `Function.Injective f` and `Function.Surjective f`. Paste the assistant's theorem over the region, and the statement lock (lesson 00-05) names the difference. The second half is an "every `b` has some `a`" statement: introduce `b`, then name the `a`.

### 32-ai2 hint 3
After `constructor`: for the first goal, the assistant's lines (`intro a b h`, `have h' : a + 3 = b + 3 := h`, `omega`). For the second, `intro b`, `exists b - 3`, then `change b - 3 + 3 = b` and `omega`.

### 32-ai2 hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/ai/2-bijection-half/ShiftByThree.lean`, and the verdict with its evidence is `ANSWER.md` in the same folder.

### 32-gate hint 1
Part A asks for five facts about maps: one-to-one after one-to-one is one-to-one; image and union commute; cutting `s` down by a preimage before the image is cutting the image down after it; no `f : α → α → Bool` reaches every Boolean test; a left inverse of an onto map is also a right inverse. Part B asks you to say "equal up to sign" in Lean, to show that your sentence holds and fails where the prose says it does, and that it relates only integers with the same square.

### 32-gate hint 2
Law 1 ends in `Function.Injective`: `intro a b h` introduces two inputs and the equation of their values (lesson 32-03). Laws 2 and 3 are equations of sets: `ext`, then chase an element in each direction, opening each image's `∃` with an `rfl` pattern (32-01, 32-02, 32-03). Law 4 is Cantor's diagonal (32-03) with `!` (Boolean "not") where the set version had `∉`. Law 5 ends in a `∀`: take `y`, and use that `f` is onto to name the `x` that `y` comes from. For `UpToSign`, "one or the other" is `∨`; the kills unfold it and leave linear arithmetic to `omega`, `equiv` needs the three fields of an equivalence relation (32-05), and `sound` takes your definition apart into its cases (`rcases`), rewrites with the equation in each, and lets `ring` compare the squares.

### 32-gate hint 3
Law 4 starts `intro hf`, then `obtain ⟨a, ha⟩ := hf (fun x => !(f x x))`. Then use the two facts of "Other diagonals" in lesson 32-03 (`examples/AtAPoint.lean`): apply both sides of `ha` to `a` with `congrArg (fun g => g a) ha`, as `agree_at_three` does at 3; the resulting equation says a Boolean equals its own negation, which fails for each of the two Booleans, as `not_ne_self` shows: `revert` it and split on `f a a` with `cases`. Law 5: `intro y`, then `obtain ⟨x, rfl⟩ := hf y`, and rewrite with `h x`.

### 32-gate hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/gate/SetsAndFunctions.lean`. Opening this hint, or hint 3, marks the gate "passed with help".

### 32-gate-twin hint 1
The twin restates the gate's laws for relations, where one input may have no output or many. Read each supplied definition aloud first: `OneToOne r`, `relComp r s`, `relImage r s` and `relPreimage r t`. Law 3 states only an inclusion, because the equation fails for relations. Part B asks you to say "a multiple of 4 apart": the difference of the two integers is 4 times some integer.

### 32-gate-twin hint 2
`unfold` a supplied definition to see its body; `rintro` with an anonymous-constructor pattern takes apart `∃ b, r a b ∧ s b c` in one step (32-02). Laws 2 and 3 are the gate's element chases with `∃ a, a ∈ s ∧ r a b` in place of the image. Law 4 is the diagonal with `¬ r x x` in place of the Boolean "not". Law 5 takes an output `b`, asks `hr` for an input, and builds the pair. For `FourApart`, write the `∃` the prose describes; a proof that it holds gives the multiple first (`⟨k, _⟩`), a proof that it fails, including the two families `kills_family` and `kills_family2`, takes it apart (`rintro ⟨k, hk⟩`), and `omega` handles the linear arithmetic that is left.

### 32-gate-twin hint 3
Law 4: `intro h`, `obtain ⟨a, ha⟩ := h (fun x => ¬ r x x)`, and `ha a` is `r a a ↔ ¬ r a a`. First show `¬ r a a` from it, then use the other direction. Law 1: after `rintro a₁ a₂ c ⟨b₁, h1, h1'⟩ ⟨b₂, h2, h2'⟩`, `hs` says `b₁ = b₂`. Law 3: `rintro b ⟨⟨a, ha, hr⟩, hb⟩`; the input `a` is in the preimage of `t` through `b` itself. `equiv`: transitivity adds the two multiples.

### 32-gate-twin hint 4
The full solution is `math/solutions/chapters/32-sets-and-functions/gate/twin/RelationLaws.lean`. Opening this hint, or hint 3, marks the twin "passed with help".

### 32-gate paper rubric
**A complete answer contains these five parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The missed test is the diagonal flipped: `d x = !(f x x)`, "at `x`, answer the opposite of what the test `f x` answers at `x` itself". [32-03, Cantor's theorem]
2. If `f a = d` for some `a`, then the two functions agree at every input, in particular at `a` itself: `f a a = d a = !(f a a)`. The proof looks at one input, the diagonal one, not at all of them. [32-03]
3. The contradiction is checkable: a Boolean is `true` or `false`, and neither equals its own negation (`true ≠ false`, `false ≠ true`). [01-02, Booleans]
4. The table: entry `(a, x)` is `f a x`; `d` reads the diagonal entries `(x, x)` and flips each one, so `d` differs from row `a` at column `a`, for every `a`. [32-03]
5. Why no classical axiom: the case split is on a Boolean value, `f a a`, which has exactly two constructors, so `cases` needs no excluded middle. In the `Set α` version the contradiction is a statement of the form "`p` if and only if not `p`": from it, `¬p` follows (assuming `p` gives `¬p` and `p`), and then `p` follows too, with no case split at all. [05-03, 05-06, 32-03]

For question 4: for a one-element type, the theorem says that one test (`f` of the only element) cannot be both Boolean tests, which there are two of. For an infinite `α` it says only that no map from `α` reaches every test; it does not count the tests or compare their number with any other infinite size.

**A weak answer:** "Take the diagonal and negate it. It can't be in the list, so `f` isn't surjective. No axioms because Cantor is constructive."

**Why it is weak:** it does not say which function is built or at which input the clash happens, "can't be in the list" assumes a list where `α` may be uncountable, and "Cantor is constructive" repeats the conclusion without saying which step could have needed a classical principle and why it does not.

### 32-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. A counterexample: inputs `{0}`, outputs `{1, 2}`, `r` relating 0 to 1 and 0 to 2; `s = {0}` and `t = {1}`. Then 0 is in `s` and in the preimage of `t` (through 1), so every output of 0 is in `relImage r (s ∩ relPreimage r t)`, 2 included; but 2 is not in `t`. Any example where one input of `s` reaches an output in `t` and another outside `t` works. [32-02, 32-03]
2. The repair: `r` must relate each input to at most one output (it is *functional*: `r a b₁` and `r a b₂` give `b₁ = b₂`). Proof: take `b` on the left side; some `a ∈ s` has `r a b`, and `a` is in the preimage of `t` through some `b' ∈ t`; the hypothesis gives `b = b'`, so `b ∈ t`, and `b` is in `relImage r s` through `a`. This is the mirror image of `OneToOne`, which bounds the inputs of each output, not the outputs of each input. [32-03]
3. The diagonal predicate is `fun x => ¬ r x x`. If row `a` matched it, then at the input `a` itself `r a a ↔ ¬ r a a`. [32-03]
4. Why that is contradictory without excluded middle: assuming `r a a` gives `¬ r a a` and so `False`; that proves `¬ r a a`; the other direction then gives `r a a`, and the two clash. No case split on `r a a` is needed. [05-03, 05-04]

**A weak answer:** "Relations can be many-valued so the image law fails. Make `r` injective. Cantor works the same way."

**Why it is weak:** it gives no concrete counterexample to check, "injective" names the wrong side (the repair bounds the outputs of each input, not the inputs of each output), and "works the same way" skips the step that makes the relational version constructive.
