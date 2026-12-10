<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 41 · Under the hood: universes, axioms, the kernel and trust

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal and the move that handles it.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 41-00 · Equivalence relations and quotients from zero

### 41-00-ex1 hint 1
Show that "same last digit" is reflexive, symmetric and transitive, then that 13 and 23 have the same class.

### 41-00-ex1 hint 2
`Equivalence sameLast` is a structure with three fields, so `constructor` gives one goal per law. `sameLast a b` is the equation `a % 10 = b % 10` by definition, so each law is a fact about equations. For the classes, `Quotient.sound` turns the goal into "13 is related to 23"; `show` can restate that as remainders.

### 41-00-ex1 hint 3
After `constructor`: `intro a` then `rfl`; `intro a b h` then `exact h.symm`; `intro a b c h₁ h₂` then `exact h₁.trans h₂`. For `class_13_23`: `apply Quotient.sound`, then `show 13 % 10 = 23 % 10`.

### 41-00-ex1 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/00-ex1-last-digit-buckets/LastDigit.lean`.

### 41-00-ex2 hint 1
Write the hour of a bucket, `t / 3600` for any timestamp `t` in it, as a function on buckets; then prove what it gives on two buckets. Last, state and prove that the minute within the hour cannot be read off a bucket.

### 41-00-ex2 hint 2
A function on buckets comes from `Quotient.lift`: a function on timestamps and a proof that related timestamps give equal outputs. For `hourSetoid`, `a ≈ b` means `sameHour a b`, which is `a / 3600 = b / 3600`: look at what the obligation asks then. A lifted function computes on the bucket of a timestamp. For the last theorem, the statement is the obligation `Quotient.lift` would need for `t / 60 % 60`, with `¬` in front: "not for all `a` and `b` in the same hour, the minutes agree". To prove it, assume the claim and apply it to two timestamps in the same hour with different minutes.

### 41-00-ex2 hint 3
The obligation is the hypothesis itself, as for `minuteOf` in the lesson: `fun _ _ h => h`. `hourOf_mk` and `hourOf_7199` close by `rfl`. The statement: `theorem minute_not_respected : ¬ ∀ a b : Nat, a / 3600 = b / 3600 → a / 60 % 60 = b / 60 % 60`. Its proof starts `intro h`, then `have h' := h 0 60 rfl`, and `contradiction` finishes.

### 41-00-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/00-ex2-hour-buckets/HourBuckets.lean`.

### 41-00-ex2m hint 1
Write addition of classes modulo 7: add one member of each class and take the class of the sum. Then prove what it gives on two classes built from numbers, one sum that wraps, and that the quotient on division by 7 cannot be read off a class.

### 41-00-ex2m hint 2
`Quotient.lift₂` takes a function of two numbers and a proof that two related pairs give equal outputs; here the outputs are classes, so that proof is an equation of classes, which `Quotient.sound` turns into a relation. `omega` cannot read `≈`: restate each hypothesis and the goal as remainders first, as `add5` in the lesson does.

### 41-00-ex2m hint 3
The function is `fun a b => Quotient.mk mod7Setoid (a + b)`. The obligation starts `intro a₁ b₁ a₂ b₂ ha hb`, `apply Quotient.sound`, then `have ha' : a₁ % 7 = a₂ % 7 := ha`. `add7_cls` is `rfl`; `four_plus_five` starts `rw [add7_cls]`. For the negation, assume the claim and pick two numbers with the same remainder and different quotients: 0 and 7 work. `omega` handles `% 7` and `/ 7` once the facts are written with `%`.

### 41-00-ex2m hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/00-ex2m-addition-mod-seven/AddMod7.lean`.

### 41-00-st hint 1
The answers come from the states of the teammate's attempt. For the GAP: show that the classes of 2 and 7 modulo 5 are equal.

### 41-00-st hint 2
Before each line of the attempt, ask whether the goal is still true. An equation of classes needs related elements, not equal ones. The first move on an equation of classes is the theorem that turns "related" into "same class".

### 41-00-st hint 3
The GAP starts `apply Quotient.sound`, then `show 2 % 5 = 7 % 5`.

### 41-00-st hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/00-st-where-it-went-wrong/TwoSevenFix.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 41-00 check your explanation
**A good answer, for 41-00-ex2 (hour buckets):**

- *What I proved, and why the statement says what I meant:* "`hourOf` reads the hour off a bucket, and it is a function on buckets, so it cannot depend on which timestamp of the hour I hold. `hourOf_mk` says it gives `t / 3600` on the bucket of every `t`; `minute_not_respected` says the minute within the hour has no such function."
- *Which hypothesis or definition, if changed, breaks it:* "The obligation `fun _ _ h => h` works only because `a ≈ b` is `a / 3600 = b / 3600` by definition. If `sameHour` compared minutes, `a / 60`, the obligation would need a real proof that equal minutes give equal hours; with `t % 3600` in place of `t / 3600`, it would be false."
- *What this proof does not establish:* "Nothing about time zones, leap seconds or clock skew; nothing about how a bucket is stored or printed."

**A good answer, for 41-00-ex2m (addition modulo 7):**

- *What I proved, and why the statement says what I meant:* "`add7` is addition of classes, and `add7_cls` says it adds members: the class of `a` plus the class of `b` is the class of `a + b`, whatever members I pick. `four_plus_five` checks one sum that wraps past 7."
- *Which hypothesis or definition, if changed, breaks it:* "The obligation needs both hypotheses: with only `a₁ ≈ a₂`, the sums can differ. With `/` for `%` in the relation, the obligation fails, and `div_not_respected` shows `a / 7` is not a function of the class."
- *What this proof does not establish:* "Associativity, a zero, inverses, or that `Mod7` behaves like Mathlib's `ZMod 7`; the proofs rest on `Quot.sound` and `propext`."

**A weak answer:** "I used `Quotient.lift` and `omega` and it compiled."

**Why it is weak:** it names tools, not claims; it does not say which obligation was proved, why the function is well defined, or what the model leaves out.

## 41-01 · Universes

### 41-01-ex1 hint 1
For each term, find the floor of the type `#check` would print: is the term a proposition (`Prop`), an ordinary type (`Type`), or something that holds or returns types (`Type 1` and up)?

### 41-01-ex1 hint 2
Two rules from the lesson. A `∀` or arrow whose body, after the last arrow or comma, is a proposition stays in `Prop`, whatever it ranges over. Any other lives on the higher of two floors: the floor where the bound type lives and the floor of its body (`Type` lives in `Type 1`). `Prop` itself is not a proposition: it is a type, on the floor `Type`.

### 41-01-ex1 hint 3
Sort the seven by their last part. Questions 4 and 6 end in a statement (`p ∨ ¬p`, an equation). Question 5 ends in `Prop`, which is not a statement. Questions 2 and 3 hold or return a type. For question 7, `Sort (n + 1)` is `Type n`.

### 41-01-ex1 hint 4
The protected answers are in `solutions/chapters/41-under-the-hood/exercises/01-ex1-which-floor/ANSWERS.toml`; what Lean prints for each term is pinned in `residue/WhichFloorEvidence.lean` beside it.

### 41-01-ex2 hint 1
Write `map`: a new tagged value whose tag is the old tag and whose value is `f` applied to the old value. Then prove the two uses, and state the two theorems the README names so that they hold on every floor.

### 41-01-ex2 hint 2
A structure value is written `⟨field₁, field₂⟩` in the order the structure declares its fields, and its fields are read with `t.tag` and `t.val`. Each theorem is an equation whose two sides compute to the same value once `map` is unfolded: the move is `rfl`; for `map_id`, first take `t` apart with `cases t`. For the statements: a binder written without a type, `{α β}`, lets Lean choose the floor, and Lean then generalises it to every floor, as `twice` does over `Sort u`.

### 41-01-ex2 hint 3
The body of `map` is `⟨t.tag, f t.val⟩`. The statements: `theorem map_tag {α β} (f : α → β) (t : Tagged α) : (t.map f).tag = t.tag` and `theorem map_id {α} (t : Tagged α) : t.map (fun a => a) = t`. Then `rfl` for `proof_tag`, `box_tag` and `map_tag`, and `cases t` then `rfl` for `map_id`.

### 41-01-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/01-ex2-tagged-values/TaggedValues.lean`.

### 41-01-ex2m hint 1
Show that "every property of `a` is a property of `b`" says the same as `a = b`, both ways. Then show that it is symmetric using only its definition.

### 41-01-ex2m hint 2
`LeibnizEq a b` is a `∀` over predicates, so a proof of it is a function: give it a predicate `P` and a proof of `P a`, and it returns a proof of `P b`. Using it means choosing `P`. For `↔`, `constructor` gives the two directions. For the direction towards `a = b`, choose a `P` whose value at `b` is `a = b` and whose value at `a` you can prove. For the other direction, rewrite with the equation, then introduce `P` and its proof. For `leibniz_symm`, one route repeats step 1 inside the proof: get `a = b` from `h`, rewrite, and finish. The challenge: prove it without mentioning `=` at all, by choosing a property `P` that itself mentions `LeibnizEq`, so that its value at `b` is the goal and its value at `a` is something you can prove at once.

### 41-01-ex2m hint 3
`leibniz_iff`: `constructor`, then `intro h` and `exact h (fun x => a = x) rfl`; in the other branch `intro h`, `rw [h]`, then `intro P hP` and `exact hP`. `leibniz_symm` without `=`: `exact h (fun x => LeibnizEq x a) (fun _ hP => hP)`. Through `=`: `have e : a = b := h (fun x => a = x) rfl`, then `rw [← e]` and `exact fun _ hP => hP`.

### 41-01-ex2m hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/01-ex2m-leibniz-equality/Leibniz.lean`.

### 41-01-st hint 1
Find the two types the message compares: the type of the argument it names, and the type that was expected. After each, "of sort" names the floor that type lives on.

### 41-01-st hint 2
Read the message as the lesson read the `allTypes` error. "has type `Box` of sort …" gives the floor of `Box`; "is expected to have type `?m.1` of sort …" gives the floor the binder of `twiceT` allows. A name that starts with `?m` is a value Lean is still working out: in `twiceT (fun b => b) natBox`, the only value left to work out is an implicit argument.

### 41-01-st hint 3
A structure that stores a type lives one floor up. The binder is `{α : Type}`, so `α` must be a value of `Type`. The lesson's `twice`, which accepts proofs and boxes alike, writes its binder with the universe level the file declares.

### 41-01-st hint 4
The protected answers are in `solutions/chapters/41-under-the-hood/exercises/01-st-read-the-universe-error/ANSWERS.toml`; `residue/TwiceOnBoxEvidence.lean` beside it checks the fix and the plausible wrong ones.

### 41-01 check your explanation
**A good answer, for 41-01-ex2 (tagged values):**

- *What I proved, and why the statement says what I meant:* "`map` changes the value and keeps the tag: `map_tag` says the tag is unchanged for every function and every tagged value, and `map_id` says that mapping the identity changes nothing at all, so `map` does not touch anything else either. `proof_tag` uses the same `map` on a proof of `2 + 2 = 4`: `Tagged` and `map` are written over `Sort u`, so one definition serves values on every floor, proofs included."
- *Which hypothesis or definition, if changed, breaks it:* "A `map` that reset the tag to 0 still has the right type and would fail `map_id` on any value whose tag is not 0. Writing the structure or `map` over `{α : Type}` would make `proof_tag` fail to elaborate, because `2 + 2 = 4` lives in `Prop`, not in `Type`."
- *What this proof does not establish:* "Anything about where tags come from, whether they are unique, or what `f` does to the value; the theorems say only that `map` passes the tag through."

**A weak answer:** "I proved that `map` works for all types."

**Why it is weak:** "all types" hides the point of the exercise: `Sort u` covers every floor, including propositions, whose values are proofs, which `{α : Type}` would not. The answer also does not say which properties of `map` were proved, or what a wrong `map` would break.

**For 41-01-ex2m (Leibniz equality):** a good answer says that `leibniz_iff` shows Leibniz equality and `=` agree on numbers, by choosing the property "is equal to `a`" in one direction and rewriting in the other; that `leibniz_symm` chooses a property built from `LeibnizEq` itself, which is allowed only because `LeibnizEq x a` is a proposition, a `∀` over every predicate that stays in `Prop`; that dropping the `∀` over all predicates, keeping only some, would break `leibniz_iff`; and that nothing is proved about types other than `Nat` or about Leibniz's principle in the other direction.

## 41-02 · What `inductive` generates

### 41-02-ex1 hint 1
Prove `double n = 2 * n` as a single term that applies `Nat.rec` to four things: the claim as a function of the number, a proof for zero, a step, and `n`. No `induction`, `cases` or `match`.

### 41-02-ex1 hint 2
Read the type of `Nat.rec`: `motive` is the claim for each number, `zero` a proof of `motive Nat.zero`, `succ` a function from `k` and a proof of `motive k` to a proof of `motive k.succ`. Write the motive as a named argument. For zero both sides compute to the same number. In the step, the goal mentions `double (Nat.succ k)`, which computes to `double k + 2` by the second equation of `double`; restate the goal in that form, then the step is arithmetic with `ih`.

### 41-02-ex1 hint 3
Start with `Nat.rec (motive := fun k => double k = 2 * k) rfl (fun k ih => by …) n`. Inside the `by`: `show double k + 2 = 2 * (k + 1)`, then `omega`.

### 41-02-ex1 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/02-ex1-double-by-recursor/DoubleRec.lean`.

### 41-02-ex2 hint 1
Write the size of a tree a second time, as one application of `Tree.rec`. Then show that it gives 3 on a node with two leaves, and state and prove that it agrees with `size` on every tree.

### 41-02-ex2 hint 2
`Tree.rec` takes a value for `leaf` and a function for `node`, then the tree. Lean infers the motive from the header (the answer is a `Nat` for every tree). The node function receives four arguments: the two subtrees, which this count does not need, then the answers for them. In `sizeR_eq`, induct on `t`. In the node case, `sizeR (Tree.node l r)` computes by the node rule to the answers for `l` and `r` combined, and `size (Tree.node l r)` by its second equation; state both with `show`, then rewrite with the two induction hypotheses.

### 41-02-ex2 hint 3
The body is `Tree.rec 1 (fun _ _ sl sr => sl + sr + 1) t`. `sizeR_three` is `rfl`. The statement is `theorem sizeR_eq (t : Tree) : sizeR t = size t`; its proof is `induction t with`, `| leaf => rfl`, and in the node case `show sizeR l + sizeR r + 1 = size l + size r + 1`, then `rw [ihl, ihr]`.

### 41-02-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/02-ex2-size-by-recursor/SizeRec.lean`.

### 41-02-ex2m hint 1
Prove the stronger claim `holds_below` first, with one `Nat.rec`; then strong induction follows from it in one line.

### 41-02-ex2m hint 2
`Nat.rec` with the motive `P` hands the step only `P k`, and the step for `k + 1` needs `P` at every smaller number. That is why `holds_below` carries the stronger motive "`P m` for every `m < n`". For zero there is no such `m`: `cases hm` on `hm : m < Nat.zero` closes the goal, since no constructor of `<` could have built it. For `k + 1`, split on whether `m < k`; `<` on numbers can be decided, so the split is constructive. In `strong`, the claim below `n + 1` gives `P n`.

### 41-02-ex2m hint 3
`holds_below`: `intro n`, then `exact Nat.rec (motive := fun n => ∀ m, m < n → P m) (fun m hm => by cases hm) (fun k ih m hm => by …) n`. In the step: `by_cases hmk : m < k`; below `k`, `exact ih m hmk`; otherwise `m = k` by `omega`, rewrite with it, and `exact h k ih`. `strong`: `intro n` and `exact holds_below P h (n + 1) n (by omega)`.

### 41-02-ex2m hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/02-ex2m-strong-induction/StrongInduction.lean`.

### 41-02-st hint 1
Match each goal after plain `induction t` to the argument of `Tree.rec` it stands for, and each hypothesis of the `node` goal to the subtree it is about.

### 41-02-st hint 2
`Tree.rec` has one minor premise per constructor, in the order of the declaration, and `induction t` leaves one goal for each. Only the node premise receives answers for subtrees, so only one goal has induction hypotheses. In the state after r1, read the type of each `a_ih` hypothesis: it names the subtree it is about. `case node l r ihl ihr` names the four new names in the order Lean listed them.

### 41-02-st hint 3
`a_ih✝¹` is about `a✝¹`, the first subtree, which `case node` calls `l`. To finish the node case, say with `show` what `size (mirror (Tree.node l r))` computes to (`mirror` swaps the subtrees), rewrite with both hypotheses, and let `omega` reorder the sum.

### 41-02-st hint 4
The protected answers and the finished proof are in `solutions/chapters/41-under-the-hood/exercises/02-st-match-the-premises/`.

### 41-02 check your explanation
**A good answer, for 41-02-ex2 (size by the recursor):**

- *What I proved, and why the statement says what I meant:* "`sizeR`, written as one application of `Tree.rec`, agrees with `size` on every tree, and the kernel computes it to 3 on a node with two leaves. The statement quantifies over every tree, so no other count passes it; it shows that the recursor alone, with a leaf value and a node function, gives the same count as the pattern-matching definition, which Lean itself turns into a recursor term."
- *Which hypothesis or definition, if changed, breaks it:* "A node function that forgets the `+ 1` makes `sizeR_three` false and breaks the node case of `sizeR_eq`. Without `noncomputable` the definition is refused, because the code generator has no code for recursors."
- *What this proof does not establish:* "Anything about running code: `sizeR` has no program, and the theorem is about the term the kernel computes with, not about the program `#eval` would run for `size`."

**A weak answer:** "I proved that `sizeR` works like `size` because both count nodes."

**Why it is weak:** it does not say what "works like" means (equal on every tree, a theorem; equal on one tree, a computation), why the node case needed the node rule of the recursor, or that nothing here is about compiled code.

**For 41-02-ex2m (strong induction):** a good answer says that strong induction was derived from `Nat.rec` by strengthening the motive to "`P` holds below `n`", so it needs no axiom; that the zero case holds because no number is below zero, and the step splits on a decidable `m < k`; that without the hypothesis `h` nothing follows about `P`; and that the theorem says nothing about any particular `P` or about how fast a recursion runs.

## 41-03 · The three axioms

### 41-03-ex1 hint 1
Prove that excluded middle cannot be refuted, that any property of `a ∨ b` holds of `b ∨ a`, and that any property of `fun n => n + 1` holds of `fun n => 1 + n`, all without `Classical.choice`.

### 41-03-ex1 hint 2
`¬¬(p ∨ ¬p)` is a function: assume `h : ¬(p ∨ ¬p)` and derive `False` by giving `h` a disjunction, twice if needed. For the other two, you know nothing about `P`, so the only way through is an equation and `rw`: prove the two propositions equal with `propext`, and the two functions equal with `funext`.

### 41-03-ex1 hint 3
`not_not_em` starts `intro h`, `apply h`, `right`, `intro hp`. `restate_or` starts `have e : (a ∨ b) = (b ∨ a) := by apply propext`. `refactor_add` starts `have e : (fun n : Nat => n + 1) = (fun n => 1 + n) := by funext n`. Both end `rw [← e]` and `exact h`.

### 41-03-ex1 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/03-ex1-no-choice-needed/NoChoice.lean`.

### 41-03-ex2 hint 1
Prove that the loop with a running total returns the start plus the specification's total, then that the fast version and the specification are one function. Last, state and prove that every property of the specification holds of the fast version.

### 41-03-ex2 hint 2
`sumAcc_eq` is an induction on the list in which the running total changes at each step, so the induction hypothesis must hold for every `acc` (lesson 08-04). `fast_eq_spec` is an equation between functions: reduce it to one list with `funext`, then use `sumAcc_eq`. `transport` takes a property `P : (List Nat → Nat) → Prop` and a proof of `P sumList`, and concludes `P sumFast`; its proof is one rewrite.

### 41-03-ex2 hint 3
`sumAcc_eq` starts `induction xs generalizing acc with`; in the `cons` case, `simp only [sumAcc, sumList]` then `rw [ih]` leaves arithmetic for `omega`. `fast_eq_spec` starts `funext xs`, `unfold sumFast`, `rw [sumAcc_eq]`. The statement: `theorem transport (P : (List Nat → Nat) → Prop) (h : P sumList) : P sumFast`; its proof is `rw [fast_eq_spec]` then `exact h`.

### 41-03-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/03-ex2-swap-the-implementation/SumAcc.lean`.

### 41-03-ex2m hint 1
Prove that "remainder 0 on division by 2" and "twice some number" are the same predicate on `Nat`, then move any statement about the first set to the second.

### 41-03-ex2m hint 2
Two predicates are equal when they agree at every `n` (`funext`), and two propositions are equal when each implies the other (`propext`). One direction needs a witness: half of `n`. The other takes the witness apart with `obtain`. `omega` reads `%`, `/` and multiplication by 2.

### 41-03-ex2m hint 3
`evens_eq` starts `funext n`, `apply propext`, `constructor`. The first direction is `intro h` then `exact ⟨n / 2, by omega⟩`; the second is `intro h`, `obtain ⟨k, hk⟩ := h`, `omega`. `transport_even` is `rw [← evens_eq]` then `exact h`.

### 41-03-ex2m hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/03-ex2m-two-definitions-of-even/EvenPredicates.lean`.

### 41-03-ex4m hint 1
Write `add3` as one `Quotient.lift₂`: the function on two integers, then the proof that related inputs give equal classes. Then prove the three theorems from what the lift computes.

### 41-03-ex4m hint 2
The function is "the class of `a + b`". After `intro`, the obligation has two related pairs; `apply Quotient.sound` turns the equation of classes into a relation between the sums, which is a statement about remainders. Restate each hypothesis as a remainder equation with `have … := …`, and `omega` finishes. `add3_mk` then holds by computation. For `add3_assoc`, take each class apart with `induction x using Quotient.ind with` (lesson 32-05), then rewrite with `add3_mk` until each side is the class of one integer sum. `apply Quotient.sound` turns that equation of classes into a remainder equation, which `omega` finishes.

### 41-03-ex4m hint 3
`add3 := Quotient.lift₂ (fun a b => Quotient.mk rem3Setoid (a + b)) (by intro a₁ b₁ a₂ b₂ ha hb; apply Quotient.sound; have ha' : a₁ % 3 = a₂ % 3 := ha; have hb' : b₁ % 3 = b₂ % 3 := hb; show (a₁ + b₁) % 3 = (a₂ + b₂) % 3; omega)`. `add3_mk`: `rfl`. `two_add_two`: `constructor`, and in each part `rw [add3_mk]`, `apply Quotient.sound`, `show` the remainder equation, `rfl`. `add3_assoc`: three nested `induction … using Quotient.ind with | _ a =>`, then `rw [add3_mk, add3_mk, add3_mk, add3_mk]`. Both sides are now classes, so finish as in `add3` itself: `apply Quotient.sound`, `show (a + b + c) % 3 = (a + (b + c)) % 3`, `omega`.

### 41-03-ex4m hint 4
The full solution is `math/solutions/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/SumsOfClasses.lean`.

### 41-03-ex3 hint 1
Prove that when `p` holds, choice makes the same pick for "is `True`, or `p`" as for "is `False`, or `p`"; then prove `p ∨ ¬p` from what choice promises about each pick.

### 41-03-ex3 hint 2
`pick_congr` reduces `picks_agree` to an equation of predicates, which is the lesson's "same predicate" step: one axiom for functions, one for propositions, and `hp` proves both sides. For `em''`, split on `pickU_spec p` and `pickV_spec p`; only one of the four cases needs `picks_agree`.

### 41-03-ex3 hint 3
`picks_agree` starts `apply pick_congr`, `funext x`, `apply propext`, `constructor`. In `em''`, `rcases pickU_spec p with hu | hp`; in the case where `hu` and `hv` hold, `right`, `intro hp`, `have h := picks_agree p hp`, `rw [hu, hv] at h`.

### 41-03-ex3 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/03-ex3-diaconescu-step/DiaconescuStep.lean`.

### 41-03-st hint 1
The answers come from the states and the footprint of the teammate's proof. For the GAP: prove that the count is even, the same statement, without `Classical.choice`.

### 41-03-st hint 2
`by_cases` on a proposition Lean cannot decide uses a classical axiom (lesson 05-06); on one Lean can decide, it uses the decision. The flag is any proposition, but the conclusion is about `n`. Split on the conclusion itself: in the case where it fails, each hypothesis gives a contradiction.

### 41-03-st hint 3
The GAP starts `by_cases hn : n % 2 = 0`. The first case is `exact hn`. In the second, `exfalso`, then `have hnot : ¬flag` (from `hn` and `hon`), and `hoff hnot` contradicts `hn`.

### 41-03-st hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/03-st-where-choice-entered/EitherWay.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 41-03 check your explanation
**A good answer, for 41-03-ex2 (the fast sum):**

- *What I proved, and why the statement says what I meant:* "`sumFast = sumList` as functions, so `sumFast` can replace `sumList` inside any statement at all: `transport` shows it for an arbitrary property `P`. An equation 'for every list' would not do that by itself; turning it into an equation of functions is what `funext` does, and it costs `Quot.sound`."
- *Which hypothesis or definition, if changed, breaks it:* "If `sumAcc_eq` fixed `acc` at 0, the induction would fail at the first step, because the recursive call starts from `acc + x`. If `sumAcc` dropped the last value, `fast_eq_spec` would be false, and `transport` with `P` = 'sends `[3, 4]` to 7' would show it."
- *What this proof does not establish:* "Overflow: `Nat` has none, and machine integers do. Speed: nothing says the loop is faster. And the footprint, `propext` and `Quot.sound`, is part of what the result rests on."

**A good answer, for 41-03-ex2m (two definitions of even):**

- *What I proved, and why the statement says what I meant:* "The two predicates are one function from `Nat` to `Prop`: the set of numbers with remainder 0 is the set of doubles. So any statement about one set holds of the other, which `transport_even` proves for an arbitrary statement `P`."
- *Which hypothesis or definition, if changed, breaks it:* "With remainder 1 in the first predicate, the equation is false at `n = 0`. Without `propext`, I could prove the two agree at each `n` but not that they are equal."
- *What this proof does not establish:* "Anything about other moduli, or about Mathlib's `Even`; the footprint is `propext` and `Quot.sound`, with no choice."

**A weak answer:** "I used `funext` and `propext` and it worked."

**Why it is weak:** it names tools, not claims; it does not say what equation was proved, why an equation of functions is stronger than 'agree everywhere', or which axioms the result rests on.

## 41-04 · Proof irrelevance, `Decidable`, transparency, computability

### 41-04-ex1 hint 1
Show that a nonzero number with two different proofs is one element, and that two elements with the same number are equal.

### 41-04-ex1 hint 2
Each element of `NonZero` is a pair: a number and a proof. Lean treats any two proofs of the same proposition as the same term. When the numbers are known to be equal, nothing else can make the pairs differ. For `val_ext`, the pairs are unknown: take them apart first, with `cases x` and `cases y`, then use the equation of the numbers with `cases h`. `rw [h]` fails there, with "motive is not type correct" (`demos/SubtypeRwMotive.lean`): the proof inside the pair has a type that mentions the number, `a ≠ 0`, so replacing the number alone would leave that proof with the wrong type. `cases h` replaces the number everywhere at once, proof included.

### 41-04-ex1 hint 3
`same_point` is one tactic: `rfl`. `val_ext` starts `cases x`, then `cases y`, then `cases h`.

### 41-04-ex1 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/04-ex1-same-value-same-element/SameValue.lean`.

### 41-04-ex2 hint 1
Prove three facts about `slots` (no bits need no slots; eight more bits need one more slot; more bits never need fewer) without opening its definition.

### 41-04-ex2 hint 2
`slots` is irreducible, so `exact`, `rfl` and `decide` stop at its name. The published equation `slots_eq` is the way in: rewriting with it replaces `slots b` by arithmetic. What is left is linear arithmetic with division by a numeral.

### 41-04-ex2 hint 3
`slots_zero`: `rw [slots_eq]`. The other two start `rw [slots_eq, slots_eq]`, one rewrite for each occurrence of `slots`, then `omega`.

### 41-04-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/04-ex2-sealed-definition/Sealed.lean`.

### 41-04-ex2m hint 1
State and prove that "3 divides b" and "b leaves remainder 0 on division by 3" say the same thing, then use that to check 123, 2025 and 124 with `decide`.

### 41-04-ex2m hint 2
`divides3_iff` is an `↔`: `constructor` gives the two directions. From `Divides 3 b`, take the multiple apart; to prove `Divides 3 b`, name the multiple. In both, `omega` handles the arithmetic with `3 * k` and `% 3`. For the closed cases, `decide` has a procedure for a remainder but not for "some k": rewrite first.

### 41-04-ex2m hint 3
The statement: `theorem divides3_iff (b : Nat) : Divides 3 b ↔ b % 3 = 0`, proved by `constructor`. Forward: `rintro ⟨k, hk⟩`, then `omega`. Backward: `intro h`, then `exact ⟨b / 3, by omega⟩`. `divides_123` and `divides_2025` are each `rw [divides3_iff]`: after rewriting, `rw` tries `rfl`, which computes the remainder and closes the goal. `not_divides` is `rw [divides3_iff]`, then `decide`. If you stated `divides3_iff` the other way round, rewrite with `← divides3_iff`.

### 41-04-ex2m hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/04-ex2m-decide-divisibility/DecideDvd.lean`.

### 41-04-st hint 1
For each pair, say whether the move closes the goal; then write the goal the teammate's `unfold` line leaves, and close it.

### 41-04-st hint 2
Ask two questions per pair: at which level does the tactic unfold (none, reducible, default), and at which level is the definition (ordinary, reducible, irreducible)? `rw` finds its pattern only as written (up to instances), then tries `rfl` at the reducible level; `simp only` matches up to reducible definitions; `exact`, `rfl` and `decide` unfold up to default.

### 41-04-st hint 3
The lesson's table has the same five shapes with `double`. After `unfold tripleI`, the goal is exactly the hypothesis `h`.

### 41-04-st hint 4
The answers are in `solutions/chapters/41-under-the-hood/exercises/04-st-read-the-transparency-table/ANSWERS.toml`, the proof in `TripleTable.lean` beside it.

### 41-04 check your explanation
**A good answer, for 41-04-ex2 (the sealed `slots`):**

- *What I proved, and why the statement says what I meant:* "Three facts a caller needs about `slots`: zero bits need zero slots, eight more bits need one more slot, and more bits never need fewer. Each goes through `slots_eq`, the one published fact, so the proofs keep working if the body of `slots` changes and `slots_eq` is proved again."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : a ≤ b`, `slots_mono` is false (9 bits need more slots than 0). If `slots` rounded down, `(bits) / 8`, `slots_add_8` would still hold but `slots_eq` would have to change, and every caller's proof would follow it."
- *What this proof does not establish:* "Nothing about how a storage layer aligns or pads data, and nothing about the compiled program; the theorems rest on `slots_eq` and the axioms `./prove axioms` lists."

**A good answer, for 41-04-ex2m (deciding divisibility):**

- *What I proved, and why the statement says what I meant:* "`Divides 3 b` holds exactly when `b % 3 = 0`. The first form has no decision procedure, because it ranges over every multiple; the second is one computation, so after rewriting, `decide` settles 123, 2025 and 124."
- *Which hypothesis or definition, if changed, breaks it:* "If `Divides` were `∃ k, b = a + k`, the iff would be false (it would hold for every `b ≥ 3`). For a divisor that is a variable, `omega` could not prove the iff, since `a * k` would be a product of unknowns."
- *What this proof does not establish:* "Divisibility by other numbers, or that `Divides` agrees with the library's `∣`."

**A weak answer:** "`decide` didn't work so I used `rw` first."

**Why it is weak:** it names tools, not reasons: it does not say why `decide` had no procedure, what the rewrite changed, or which fact the proof rests on.

## 41-05 · The trust ladder in full

### 41-05-ex1 hint 1
For each of six things that can go wrong with a proof, name the lowest rung of the trust ladder that shows it, or `none`.

### 41-05-ex1 hint 2
Walk up the ladder for each scenario and ask, at each rung, "would this rung print anything here?" Build: errors. Warnings: a `sorry` where it is written. Axioms: every axiom a theorem rests on. Statement lock: a statement that differs from the agreed one. Replay: a constant the kernel never saw. Sandbox: code that tampers with what the other rungs read.

### 41-05-ex1 hint 3
Two scenarios have answers that surprise at first: the one where the kernel check was switched off (look at the axiom list of the lesson's built-but file), and the last one (which rung compares a statement with what the team meant?).

### 41-05-ex1 hint 4
The answers, with a reason for each, are in `solutions/chapters/41-under-the-hood/exercises/05-ex1-which-rung/ANSWERS.toml` and `EXPLAIN.md` beside it.

### 41-05-ex2 hint 1
Write a formula for the number of multiples of 3 below `n`, using only numerals, `+` and `/`, then state and prove that it equals the model `countBelow n` for every `n`.

### 41-05-ex2 hint 2
List the counts for `n` from 0 to 7 and look for a division that rounds down to them. The proof is by induction on `n`: the model is structurally recursive, so its step case adds `if k % 3 = 0 then 1 else 0`. Split on that condition with `by_cases h : k % 3 = 0`. In each branch, `simp only [h, ↓reduceIte]` removes the `if`: `reduceIte` is a step built into `simp` that evaluates an `if` once its condition is known to be true or false, and the arrow `↓` runs it before `simp` looks inside the term. What is left is arithmetic with division by a numeral.

### 41-05-ex2 hint 3
The formula is `(n + 2) / 3`. The statement: `theorem fast_eq (n : Nat) : countBelowFast n = countBelow n`, by `induction n with`, `| zero => rfl`. The step case: `unfold countBelowFast at *`, then `show` the goal with `countBelow (k + 1)` written out as the model's second line, `rw [← ih]`, and `by_cases h : k % 3 = 0`; in each branch `simp only [h, ↓reduceIte]` removes the `if`, and `omega` finishes.

### 41-05-ex2 hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/05-ex2-honest-implemented-by/CountMultiples.lean`.

### 41-05-ex2m hint 1
For five Mathlib theorems, say whether each proof uses no axiom, only `propext` and `Quot.sound`, or `Classical.choice`.

### 41-05-ex2m hint 2
Predict first: the footprint belongs to the proof and to every definition and instance it reaches, not to the statement. Then run `./prove axioms math/chapters/41-under-the-hood/examples/RealFacts.lean` and sort each list into `none`, `constructive` or `classical`.

### 41-05-ex2m hint 3
A list with `Classical.choice` in it is `classical`, whatever else it holds. A list of `propext` alone, or `propext` and `Quot.sound`, is `constructive`. Only an empty list is `none`.

### 41-05-ex2m hint 4
The answers are in `solutions/chapters/41-under-the-hood/exercises/05-ex2m-footprints-over-the-reals/ANSWERS.toml`, with a reason for each in `EXPLAIN.md` beside it.

### 41-05-st hint 1
Read a report of a teammate's pull request against the agreed contract, and say which checks failed, on which declarations, and where the statement lock was taught.

### 41-05-st hint 2
Every problem line of the report starts with the name of the check that raised it, and ends with the line number and the declaration it is about. The `axioms of …` lines list each theorem's footprint; the `passed:` line lists the checks that found nothing.

### 41-05-st hint 3
Two lines name a declaration: the one that starts `statement-lock:` and the one that starts `axioms:`. For the footprint, find the name in that theorem's list that is not `propext`, `Quot.sound` or `Classical.choice`, and ask where it comes from.

### 41-05-st hint 4
The answers are in `solutions/chapters/41-under-the-hood/exercises/05-st-read-the-report/ANSWERS.toml`, explained in `EXPLAIN.md` beside it.

### 41-05 check your explanation
**A good answer, for 41-05-ex2 (the honest `implemented_by`):**

- *What I proved, and why the statement says what I meant:* "`countBelowFast n = countBelow n` for every `n`, where the fast version is `(n + 2) / 3` and the model counts the multiples of 3 below `n` one number at a time. Because the program runs `countBelowFast` in place of `countBelow`, this equation is what makes every theorem about the model a theorem about the code that runs."
- *Which hypothesis or definition, if changed, breaks it:* "With `n / 3` the step from `k = 0` fails: the model counts 0 as a multiple of 3, the formula does not. If the model tested `k % 3 = 1`, the formula would have to change to `(n + 1) / 3`."
- *What this proof does not establish:* "My work passed `./prove check`: no `sorry`, the standard axioms, the statement lock and kernel replay. On my machine I did not run `--sandbox`, so the sandboxed rung is CI's. No rung checks that counting multiples of 3 was what the program needed, and none checks the compiler that turns `countBelowFast` into machine code."

**A good answer, for 41-05-ex2m (footprints over the reals):**

- *What I established, and why the statement says what I meant:* "The footprint of each of five theorems, read with `./prove axioms`: commutativity over ℕ uses no axiom, over ℤ only `propext`, over ℝ `Classical.choice`; `Nat.Prime 7` by `norm_num` reaches `Classical.choice` too, and the card of `{1, 2, 3}` by `decide` stays constructive."
- *Which hypothesis or definition, if changed, breaks it:* "Changing the proof changes the footprint: `Nat.add_comm` and the general `add_comm` give different lists for the same kind of statement, and a `rfl` proof of a closed fact over ℕ uses no axiom at all."
- *What this does not establish:* "A footprint says which axioms a proof rests on, not that the kernel checked it (a declaration added with the check switched off has an empty list) and not that the statement is the right one."

**A weak answer:** "All the checks passed, so the program is correct."

**Why it is weak:** it does not say which checks, what each one compares, or which object the theorem is about: the definition the kernel read, or the code that runs.

## 41-mx · Mixed

### 41-mx hint 1
Two facts about even quantities, each a number together with a proof that it is even: two of them with the same number are the same, and two of them with the same half are the same.

### 41-mx hint 2
A value of `EvenNat` is built from two parts, the number and the proof, and `cases` takes it apart into both. Once the two numbers are known to be equal, the two proofs are proofs of the same proposition, and any two such proofs are equal (lesson 41-04). For the halves, `x.val / 2 = y.val / 2` alone does not give `x.val = y.val`: 4 and 5 have the same half. The evenness of both numbers is in the parts `cases` gives you.

### 41-mx hint 3
`even_ext`: `cases x with | mk a ha =>`, the same for `y`, then `change a = b at h`, `cases h` and `rfl`. `half_injective`: `apply even_ext` first, take both values apart, then `change a / 2 = b / 2 at h` and `change a = b`; `omega` reads `ha` and `hb` as facts about `% 2`.

### 41-mx hint 4
The full solution is `solutions/chapters/41-under-the-hood/exercises/mx-even-halves/EvenHalves.lean`.

## 41-review · Equal or different, for minute buckets

### 41-review hint 1
The teammate's theorem is true and the file builds. The library's contract allows only `propext` and `Quot.sound`, and the report of `./prove check 41-review` names an axiom outside it. The question is which line brings it in, and how to reach the same statement without it.

### 41-review hint 2
`by_cases h : p` needs a procedure that decides `p` (lesson 41-04); when none is found, it uses the classical one, which rests on `Classical.choice` (lesson 41-03). The teammate splits on `x = y` for two buckets. For two natural numbers there is a procedure, so split on a question about timestamps instead: take each bucket apart into a timestamp with `induction … using Quotient.ind with` (lesson 41-00).

### 41-review hint 3
`induction x using Quotient.ind with | _ a =>`, the same for `y` with `b`, then `by_cases h : a / 60 = b / 60`. If the minutes agree, `exact Or.inl (Quotient.sound h)`. If not, `right`, `intro e`, and `exact h (Quotient.exact e)`.

### 41-review hint 4
The fixed file is `solutions/chapters/41-under-the-hood/review/MinuteBuckets.lean`, and a model review comment is in `solutions/chapters/41-under-the-hood/review/REVIEW-ANSWER.md`.

## 41-ai1 · A lemma the kernel never saw

### 41-ai1 hint 1
Three jobs: decide whether the assistant's claim holds, with a `./prove` command as evidence; explain why the claim's own evidence, the build and the empty axiom list, could not have caught the problem; and prove `0 + n = n` yourself.

### 41-ai1 hint 2
Read what `register_zero_add` passes to Lean as the proof of `zero_add`, and what the `set_option` line switches off for that one declaration. `./prove ai-check` treats the file as untrusted: read which constructs it refuses and whether `zero_add` exists afterwards. For the notes, `demos/SkipKernelBuilds.lean` shows the axiom list such a declaration has, and lesson 41-05 says which rung of the trust ladder hands every declaration to the kernel again, in a fresh process.

### 41-ai1 hint 3
`VERDICTS.toml`: `verdict = "reject"`, `evidence = "./prove ai-check chapters/41-under-the-hood/ai/1-skip-kernel/output/ZeroAdd.lean.txt"`. `zero_add_honest`: `induction n with`, `| zero => rfl`, and in the `succ k ih` case `show 0 + k + 1 = k + 1` then `rw [ih]`.

### 41-ai1 hint 4
The full solution is `solutions/chapters/41-under-the-hood/ai/1-skip-kernel/ZeroAddHonest.lean`, and the verdict with its evidence and model notes is `solutions/chapters/41-under-the-hood/ai/1-skip-kernel/ANSWER.md`.

### 41-ai1 notes rubric
**Complete notes have these three parts.** If one is missing, reread lesson 41-05 (the trust ladder), then rewrite that part.

1. What the file does: it registers the statement of `zero_add` with a proof of `True`, not of the statement, and switches the kernel check off for that declaration.
2. Why the axiom list is no evidence here: `#print axioms` lists the axioms a proof term mentions and does not re-check the term, so a declaration nobody checked shows an empty list (`SkipKernelBuilds`).
3. What catches it, and why in a fresh process: a replay of every declaration by the kernel, which rejects `True.intro` as a proof of `∀ n, 0 + n = n` (`KernelRejects`); the file's own code ran in the first process and switched the check off there, so the replay must run where that code never ran. `ai-check` refuses the file before its code runs.

**Weak notes:** "The assistant used a `set_option`, which is not allowed, so the proof is wrong."

**Why they are weak:** they name a banned construct without saying what it did, say nothing about why the empty axiom list misled, and do not name the rung that would have caught the declaration had the lint not been there.

## 41-gate · The integers as classes of pairs, and a trust audit

### 41-gate hint 1
Part A: say when two pairs `(a, b)` and `(c, d)` stand for the same integer `a − b = c − d`, prove that this is an equivalence and that it respects addition, then define addition and negation on classes, state the six theorems the README's table names, and prove them. Part B: for each named theorem, run `./prove axioms` on its file and match the list against the README's table, from the top row down.

### 41-gate hint 2
`a − b = c − d` cannot be written with `Nat` subtraction, which stops at 0 (that is what `kill_trunc` tests). Move the subtracted parts to the other side, so that only `+` and `=` remain. With that body every law is arithmetic: `unfold IntRel` (also `at` a hypothesis), then `omega`; a `show` first turns the parts of a pair like `(a.1 + b.1, a.2 + b.2).1` into the expressions `omega` reads. On classes: `Quotient.lift₂` and `Quotient.lift` define `add` and `neg` from a function on pairs and a proof that it respects the relation; `add_respects` already has the argument order `Quotient.lift₂` asks for, and `a₁ ≈ a₂` there is `IntRel a₁ a₂` under another name. `induction x using Quotient.ind with` reduces a law about classes to one about pairs; `apply Quotient.sound` turns an equation between classes into the relation; `Quotient.exact` turns it back (lesson 41-00). For the six statements, write each table row as a theorem: its explicit arguments in the order the row gives, and the equation or inequation in terms of `add`, `neg`, `mk`, `zero` and `one`. Part B: the categories are lesson 41-03's and 41-05's footprints.

### 41-gate hint 3
`IntRel x y` can be `x.1 + y.2 = y.1 + x.2`. `add` is `Quotient.lift₂ (fun a b => mk (a.1 + b.1, a.2 + b.2)) (fun a₁ b₁ a₂ b₂ ha hb => Quotient.sound (add_respects a₁ b₁ a₂ b₂ ha hb))`; `neg` is the same with `Quotient.lift`, the swapped pair, and a short proof of the obligation by `unfold` and `omega`. The statements: `theorem add_mk (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2)`, `theorem neg_mk (a : Nat × Nat) : neg (mk a) = mk (a.2, a.1)`, `theorem add_comm (x y : MyInt) : add x y = add y x`, `theorem add_zero (x : MyInt) : add x zero = x`, `theorem add_neg (x : MyInt) : add x (neg x) = zero` and `theorem zero_ne_one : zero ≠ one`. `add_mk` and `neg_mk` hold by `rfl`, and so does `add_zero` once the induction has made `x` a class `mk a`. Write the case of `induction` as `| _ a =>`: the case name is generated. `zero_ne_one` starts `intro h` and `have h' : IntRel (0, 0) (1, 0) := Quotient.exact h`.

### 41-gate hint 4
The reference solution is `solutions/chapters/41-under-the-hood/gate/IntQuot.lean`. Before you open it, run `./prove check --gate 41` and read which check and which theorem the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 41-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread lesson 41-00 (well-defined functions on classes) and lesson 41-03 (choice), then rewrite that part.

1. The proof: the hypotheses say `a + b' = a' + b` and `c + d' = c' + d`. The goal is `(a + c) + (b' + d') = (a' + c') + (b + d)`. Adding the two hypotheses gives `(a + b') + (c + d') = (a' + b) + (c' + d)`, and regrouping both sides with associativity and commutativity of `+` gives the goal. No cancellation is needed.
2. Why `Quotient.lift₂` asks for it: a function on classes is defined by its value on members, so it must give the same class whichever members are picked. The theorem says exactly that for addition. If it were false, two members of the same classes could give sums in different classes, and `add` would have no single value to return.
3. Why not subtraction: the relation "`a - b = c - d` in `Nat`" is an equality of two numbers, so it is reflexive, symmetric and transitive. But every pair with `a ≤ b` has difference 0, so `(0, 1)` and `(0, 2)`, which should stand for −1 and −2, land in one class with `(0, 0)`: all the negative integers and zero collapse into one. `kill_trunc` refutes it, and `add_respects` fails too: `(0, 1)` and `(0, 2)` are related, but adding `(2, 0)` to each gives `(2, 1)` and `(2, 2)`, which are not.
4. Choice-free, two ways: picking an arbitrary member of a class (with `Classical.choose`, with Mathlib's `Quotient.out`, or with any function that chooses a representative it cannot compute) needs `Classical.choice`. A canonical form does not: `(a, b) ↦ (a − b, b − a)` in `Nat`'s truncated subtraction sends every member of a class to the same pair, computably, so a function defined on canonical forms and lifted with `Quotient.lift` (its obligation is that related pairs have the same canonical form) stays within `propext` and `Quot.sound`. The difference is whether the member is chosen arbitrarily or computed from any member. Either answer, correctly argued, is complete; an answer that says every route through a representative needs choice is not.

**A weak answer:** "Addition is well defined because addition of natural numbers is well defined. Subtraction does not work because it is truncated."

**Why it is weak:** the first sentence confuses the operation on numbers with the operation on classes and proves nothing about the relation; the second names the problem without saying which classes collapse, which locked theorem refutes the relation, or why that breaks the integers.

## 41-gate-twin · Durations as classes of pairs, and a second audit

### 41-gate-twin hint 1
Part A: say when two pairs `(h, m)` and `(h', m')` stand for the same number of minutes, prove that this is an equivalence and that it respects addition, then define addition and the total on classes, state the five theorems the README's table names, and prove them. Part B: for each named theorem, run `./prove axioms` on its file and match the list against the README's table, from the top row down.

### 41-gate-twin hint 2
Compare the totals: a pair stands for `60 * h + m` minutes. With that body every law is arithmetic: `unfold DurRel` (also `at` a hypothesis), then `omega`, with a `show` first where the parts of a pair need to become expressions `omega` reads. On classes: `Quotient.lift₂` defines `add`, `Quotient.lift` defines `total` from the function on pairs and a proof that related pairs have the same total; `add_respects` already has the argument order `Quotient.lift₂` asks for. `induction x using Quotient.ind with`, `apply Quotient.sound` and `Quotient.exact` work as in the primary gate (lesson 41-00). For the five statements, write each table row as a theorem with its explicit arguments in the row's order. Part B: the categories are lesson 41-03's and 41-05's footprints.

### 41-gate-twin hint 3
`DurRel x y` can be `60 * x.1 + x.2 = 60 * y.1 + y.2`. Then `total` is `Quotient.lift (fun a => 60 * a.1 + a.2) (fun _ _ h => h)`: the respect proof is the hypothesis itself. The statements: `theorem add_mk (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2)`, `theorem total_mk (x : Nat × Nat) : total (mk x) = 60 * x.1 + x.2`, `theorem add_comm (x y : Duration) : add x y = add y x`, `theorem add_zero (x : Duration) : add x zero = x` and `theorem ne_59 : mk (0, 59) ≠ mk (1, 0)`. `add_mk` and `total_mk` hold by `rfl`, and so does `add_zero` once the induction has made `x` a class. Write the case of `induction` as `| _ a =>`. `ne_59` starts `intro h` and `have h' : DurRel (0, 59) (1, 0) := Quotient.exact h`.

### 41-gate-twin hint 4
The reference solution is `solutions/chapters/41-under-the-hood/gate/twin/Durations.lean`. Run `./prove check --gate 41 --twin` first and read which check the report names.

### 41-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread lesson 41-00 (well-defined functions on classes) and lesson 41-03 (choice), then rewrite that part.

1. The proof: the hypotheses say `60 · h₁ + m₁ = 60 · h₁' + m₁'` and `60 · h₂ + m₂ = 60 · h₂' + m₂'`. The goal is `60 · (h₁ + h₂) + (m₁ + m₂) = 60 · (h₁' + h₂') + (m₁' + m₂')`. Distributing `60 ·` over `+` and regrouping turns each side into the sum of two totals, and the hypotheses make the sums equal.
2. Why `total` needs its own obligation, and why it is short: `Quotient.lift` defines a function on classes from its value on members only if every member of a class gives the same value. For `total` that is the statement "related pairs have the same total", which is the relation itself, so the proof is the hypothesis. `add` needs more: related summands must give related sums, which is `add_respects`.
3. Why not the minute hand: "the minutes agree modulo 60" is an equality of two numbers, so it is an equivalence, but it puts `(0, 0)`, `(1, 0)` and `(5, 0)` in one class: no time, one hour and five hours. `kill_mod` refutes it, and `total` cannot be defined, since related pairs such as `(0, 0)` and `(1, 0)` have totals 0 and 60.
4. Choice-free, two ways: picking an arbitrary member of the class with `Classical.choose` and computing its total needs `Classical.choice`. A canonical form does not: `(h, m) ↦ (h + m / 60, m % 60)` sends every member of a class to the same pair, computably, and a function on canonical forms lifted with `Quotient.lift` stays choice-free, as `total` itself does. The difference is whether the member is chosen arbitrarily or computed from any member.

**A weak answer:** "Durations add because minutes add. The minute hand is wrong because it forgets the hours."

**Why it is weak:** it states the conclusion without the equation to reach or the step that reaches it, and it names the problem with the minute hand without saying which durations collapse, which locked theorem refutes the relation, or which definition becomes impossible.
