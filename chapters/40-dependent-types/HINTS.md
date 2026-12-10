<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 40 · Dependent types in practice

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal (which index must compute, which value a type mentions, which dependency blocks a rewrite) and the move that handles it.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 40-00 · Values that carry proofs: subtypes and `Fin` from zero

### 40-00-ex1 hint 1
Five facts about `residue d n`, the remainder of `n` modulo `d` packed with its bound: what number it holds, that the number is below `d`, one value computed, that a positive divisor is at least 1, and that equal remainders give residues with equal numbers.

### 40-00-ex1 hint 2
`residue d n` is a pair whose first field is `n % d.1`, so any statement about `(residue d n).val` is a statement about `n % d.1` by computation: `rfl` and `exact` see through the definition. A value of `Fin d.1` carries its bound as its second field, `isLt`. A divisor carries its positivity as its second field too, `d.2` (printed `d.property`): take it apart with `obtain`, as the lab did, or use `d.2` directly.

### 40-00-ex1 hint 3
`residue_lt` is `exact (residue d n).isLt`. `one_le` starts `obtain ⟨v, hv⟩ := d`; for natural numbers, `0 < v` and `1 ≤ v` are the same statement. `residue_val_congr` is `exact h`.

### 40-00-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/00-ex1-a-positive-divisor/PositiveDivisor.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-00-ex2 hint 1
Write the hour one mark after `h`, going from 11 back to 0, then prove what number it holds and two sample hours. "Moves every hour somewhere else" is a statement about every hour `h`: the image of `h` is not `h`.

### 40-00-ex2 hint 2
A `Fin 12` is a pair: a number and a proof that it is below 12. One more than `h.val` is not always below 12, so wrap it with `% 12`; the proof that a remainder is below 12 is `Nat.mod_lt`, which needs a proof that 12 is positive, as `opposite` in the lesson did. `MovesEveryHour f` is `∀ h : Fin 12, f h ≠ h`. For `tick_ne`, compare numbers: from `e : tick h = h`, the term `congrArg Fin.val e` proves `(tick h).val = h.val` ({{lesson 07-02}}). For `kills_fullTurn`, a full turn leaves the hour 0 at 0, by computation.

### 40-00-ex2 hint 3
The body of `tick` follows `opposite` with `+ 1` for `+ 6`. The evaluations close by `rfl`. `tick_ne` starts `intro h e`, then `have hv : (tick h).val = h.val := congrArg Fin.val e`, then `rw [tick_val] at hv`; `omega` finishes, using the bound of `h`. `kills_fullTurn` is `intro hm`, then `exact hm 0 rfl`.

### 40-00-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/00-ex2-the-clock-face/ClockTick.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-00-ex2m hint 1
Write the residue of `a + b` modulo `d`, then prove what number it holds and two sample sums. "The order does not matter" compares `op d a b` with `op d b a`, for every `d`, `a` and `b`.

### 40-00-ex2m hint 2
The result is a pair: the number `(a.val + b.val) % d.1` and a proof that it is below the divisor. The lesson's `residue` builds that proof with `Nat.mod_lt`, which needs a proof that the divisor is positive; the divisor carries one. `OrderFree op` is `∀ d a b, (op d a b).val = (op d b a).val`; comparing the numbers keeps the proof to rewriting. For `addRes_comm`, rewrite both sides with your `addRes_val`, then the two sums differ only in order. For `kills_subRes`, one divisor and two residues where the order changes the difference are enough, and `decide` checks the closed equation.

### 40-00-ex2m hint 3
The proof part is `Nat.mod_lt _ d.2`. `addRes_val` and the evaluations close by `rfl`. `addRes_comm` is `intro d a b`, then one `rw` with three rules: `addRes_val` twice, then `Nat.add_comm`. `kills_subRes` is `intro h`, then `exact absurd (h ⟨5, by decide⟩ ⟨1, by decide⟩ ⟨0, by decide⟩) (by decide)`.

### 40-00-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/00-ex2m-adding-residues/AddResidues.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-00-st hint 1
Each answer is text you copy from the proof state after the `obtain` line. For the GAP: show that the residue plus one is at most the divisor, now that the divisor is a number and a proof.

### 40-00-st hint 2
`obtain` replaces a pair by its parts and writes the pair, built from those parts, wherever the old name stood. The goal's two sides are, by computation, the remainder of `n` and the number `k`; `show` states that simpler goal. `Nat.mod_lt` gives a bound on a remainder from a proof that the divisor is positive.

### 40-00-st hint 3
The GAP is `show n % k + 1 ≤ k`, then one `exact` with `Nat.mod_lt` and the proof part of the pair.

### 40-00-st hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/00-st-what-the-pair-holds/PairHolds.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 40-00 check your explanation
**A good answer, for 40-00-ex2 (the clock face):**

- *What I proved, and why the statement says what I meant:* "`tick` moves an hour one mark on and wraps from 11 to 0; it never returns the hour it was given. The result type `Fin 12` means every hour `tick` returns is on the face; `tick_val` pins down which hour, and the two samples check the ordinary case and the wrap."
- *Which hypothesis or definition, if changed, breaks it:* "Without `% 12` the result could not be built at all, since `h.val + 1` is not below 12 when `h` is 11. With `+ 0` for `+ 1`, `tick_ne` becomes false. The bound that `h` carries is what lets `omega` refute `(h.val + 1) % 12 = h.val`."
- *What this proof does not establish:* "Nothing about a real clock, time zones or twelve versus twenty-four hours, and nothing about how a `Fin 12` is stored."

**A good answer, for 40-00-ex2m (adding residues):**

- *What I proved, and why the statement says what I meant:* "`addRes` returns the remainder of the sum, as a residue: its type `Fin d.val` says it is below the divisor for every positive divisor. `addRes_val` says which number it holds; the samples check a sum that wraps and one that does not; `addRes_comm` says order does not matter."
- *Which hypothesis or definition, if changed, breaks it:* "If the divisor could be 0, `Nat.mod_lt` would have no proof of positivity to use, and `Fin 0` has no values to return. Without `%`, the bound fails at 3 + 4 modulo 5."
- *What this proof does not establish:* "Associativity, a zero, inverses, or any link with `ZMod`; and nothing about how residues are stored."

**A weak answer:** "I wrote the definition and the proofs were `rfl`."

**Why it is weak:** it names tactics, not claims; it does not say what the result type promises, what the divisor's proof is used for, or what the theorems leave out.

## 40-01 · Indexed families

### 40-01-ex1 hint 1
Three facts about `map`: mapping and then forgetting the length is forgetting and then mapping the list; mapping by `f` and then by `g` is mapping once by "`f`, then `g`"; and mapping by the function that returns its input changes nothing.

### 40-01-ex1 hint 2
`map` and `toList` are defined by recursion on the vector, so each proof is an induction on the vector, `induction xs with`, one case per constructor. In the `nil` case both sides compute to the same thing. In the `cons` case both sides compute to the same head in front of two tails that differ only by what the induction hypothesis states; write that computed form with `show`, then rewrite with the hypothesis.

### 40-01-ex1 hint 3
`toList_map` continues, in its `cons a xs ih` case, with `show f a :: (xs.map f).toList = f a :: xs.toList.map f`, then `rw [ih]`. The `nil` cases are `rfl`.

### 40-01-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/01-ex1-map-keeps-the-length/MapKeepsLength.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-01-ex2 hint 1
Write `snoc`: the batch with one new reading after all the others. Then show it on the empty batch and on the batch 12, 15. Write `AppendsAtEnd s`, the statement that a function `s` of the same type adds the reading at the end, prove it for your `snoc`, and refute it for `pushFront`.

### 40-01-ex2 hint 2
Match on the batch, as `toList` does: the empty batch becomes a batch of one; a batch with a first reading keeps that reading in front and puts the new one at the end of the rest, by calling `snoc` on the rest. Each case must produce the length the type promises; check that both compute, with the new reading counted as `+ 1` on the right. Say "at the end" through the lists: the list of `s xs a` is the list of `xs`, then `[a]`, for every `n`, `xs` and `a`. `toList_snoc` then starts by introducing them and is an induction on the batch, with the same `show` and `rw [ih]` shape as the lesson's `toList_append`. For the kill, apply your statement to a batch of one and a new reading, and let `decide` compare the two lists.

### 40-01-ex2 hint 3
The definition has the two lines `| nil, a => cons a nil` and `| cons b xs, a => cons b (xs.snoc a)`. The evaluations are `rfl`. The statement is `∀ {n : Nat} (xs : Vec Nat n) (a : Nat), (s xs a).toList = xs.toList ++ [a]`. `toList_snoc` starts `intro n xs a`, then `induction xs with`; the `cons b xs ih` case is `show b :: (xs.snoc a).toList = b :: (xs.toList ++ [a])`, then `rw [ih]`. The kill is `intro h`, then `exact absurd (h (Vec.cons 1 Vec.nil) 2) (by decide)`.

### 40-01-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/01-ex2-one-more-reading/OneMoreReading.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-01-ex2m hint 1
Write the sum of the entries of a vector of natural numbers, with 0 for the empty vector. Then show it on two vectors, say what it means to add up over a join, prove it for your sum, and prove that `n` entries equal to `a` sum to `n * a`.

### 40-01-ex2m hint 2
Match on the vector for `sum`, as `toList` does. `AddsOverJoins s` is `∀ {n m : Nat} (xs : Vec Nat n) (ys : Vec Nat m), s (xs.append ys) = s xs + s ys`. `sum_append` is an induction on the first vector, the one `append` takes apart, after `intro n m xs ys`; after unfolding `append` and `sum`, what is left is arithmetic about `+`. `sum_replicate` is an induction on `n`, because `replicate` recurses on `n`. Watch the products: multiplication computes on its second number, so `0 * a` and `(k + 1) * a` do not compute for an unknown `a`, and `rfl` refuses them.

### 40-01-ex2m hint 3
`sum` is `| nil => 0` and `| cons a xs => a + xs.sum`. `kills_largest` is `intro h`, then `exact absurd (h (Vec.cons 1 Vec.nil) (Vec.cons 1 Vec.nil)) (by decide)`: the largest entry of 1, 1 is 1, not 2. In `sum_append`, the `nil` case is `simp [Vec.append, Vec.sum]` and the `cons` case `simp only [Vec.append, Vec.sum, ih, Nat.add_assoc]`. In `sum_replicate`, the `succ k ih` case starts `show a + (Vec.replicate k a).sum = (k + 1) * a`, then `rw [ih, Nat.add_mul]`; `omega` closes the arithmetic that is left. The `zero` case is `simp [Vec.replicate, Vec.sum]`.

### 40-01-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/01-ex2m-sum-of-a-vector/SumOfAVector.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-01-st hint 1
Put the cursor at the end of the `induction xs` line, the one that ends `-- @at i1`, and read every goal. Each starts with a case name. In the `cons` case, find the hypothesis that is the tail, and read its type: the length is the last thing in it.

### 40-01-st hint 2
`induction xs` gives the parts of `cons` names with a dagger, `✝`, which you cannot type, because the teammate did not name them. The tail's length is one of those parts too: `cons` has an implicit length argument. The goal's first vector is `cons` applied to the head and the tail; the type of `cons` says what its length is. To use the induction hypothesis by name, name the hypotheses first, with `case`.

### 40-01-st hint 3
The dagger is typed `\dag`; the length of the tail is `n` with a dagger. The case `nil` is already closed in the file; the GAP starts `case cons a xs ih =>`, then the `show` and `rw [ih]` shape of the lesson's `toList_append`.

### 40-01-st hint 4
The protected answers are in `solutions/chapters/40-dependent-types/exercises/01-st-the-index-in-each-case/ANSWERS.toml`, and the full proof in `IndexInEachCase.lean` beside it.

### 40-01 check your explanation
**A good answer, for 40-01-ex2 (one more reading):**

- *What I proved, and why the statement says what I meant:* "`snoc` adds a reading at the end of a batch, and its type says the batch grows by exactly one. I proved two runs, the empty batch and the batch 12, 15, which put the new reading last, and for every batch that its list is the old list followed by the new reading. The last statement is about the order of the values, which the type does not say; the length needed no theorem, because Lean checked each case of the definition against `n + 1`."
- *Which hypothesis or definition, if changed, breaks it:* "If `snoc` put the reading in front, the type would still be satisfied and `kills_three` and `toList_snoc` would fail. A definition that dropped the old readings and returned the new one alone would be refused by Lean itself: a batch of one has length `0 + 1`, and the type asks for `n + 1`."
- *What this proof does not establish:* "Anything about time stamps, a batch that drops old readings, or how long `snoc` takes, which is a pass over the whole batch."

**A weak answer:** "I proved `snoc` is correct because the length is right."

**Why it is weak:** the length is the part Lean checked when it accepted the definition; any function of that type has it, including one that puts the reading in front. The answer does not say which statements were proved or what they add to the type.

**For 40-01-ex2m (the sum of a vector):** a good answer says that `sum_append` and `sum_replicate` describe the sum on joined vectors and on constant vectors, for every length; that a definition returning 0 would fail `kills_three` and `sum_replicate`; that the order `m + n` in `append` and the stuck `0 * a` decide which steps compute; and that nothing is proved about integers, overflow or other number types.

## 40-02 · Dependent pattern matching

### 40-02-ex1 hint 1
`head_map`: converting every value with `f` and then taking the first gives the same value as taking the first and converting it. `cons_head_tail`: the head put back in front of the tail is the vector you started with. `empty_reads_agree`: two functions out of `Fin 0` agree at every slot, and there are no slots.

### 40-02-ex1 hint 2
Neither side can compute while `xs` is an unknown vector: `head`, `tail` and `map` each look at the constructor first. So take `xs` apart. Its length is `n + 1`, so only one constructor can have built it (lesson 40-02, "What a match does when the type has an index"), and in that one case both sides compute to the same term. `induction xs` is refused here, because the index `n + 1` is not a variable. `empty_reads_agree` is a statement about every value of `Fin 0`, a type with no values: a function out of it needs no cases (lesson 40-02, "Empty types"). `omega` is turned off here, so the proof must use that.

### 40-02-ex1 hint 3
Each proof is `cases xs with`, then the one alternative `| cons a ys => rfl`. Do not add a `nil` alternative: Lean refuses it (`demos/NilNotNeeded.lean`). `empty_reads_agree` is `nofun`; `intro i` followed by `exact nomatch i` also works.

### 40-02-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/02-ex1-head-and-tail/HeadTail.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-02-ex2 hint 1
`get_zero` and `get_succ` are the two sentences of the description: slot 0 is the first reading, and slot `k + 1` is slot `k` of the readings after the first. `get_last` reads slot 2 of the batch 4, 8, 15. `ReadsCopies` is about every length `n`, every value `a` and every slot of `Vec.replicate n a`.

### 40-02-ex2 hint 2
Write `get` by equations that match the vector and the slot together, one row per sentence of the description. Match the slot itself with the anonymous-constructor pattern, not its number `i.val`: the second row needs the slot's proof to build the smaller slot for the rest (lesson 40-02, "An index that travels with the length"). No row for the empty vector is needed. With such rows, the first three theorems hold by computation. `ReadsCopies g` is `∀ (n a : Nat) (i : Fin n), g (Vec.replicate n a) i = a`. For `get_replicate`, after `intro n a i`, the length `n` is a plain variable: an induction on it carries `i` along, because the type of `i` mentions `n`. For `kills_getOrZero`, one batch of one copy of a nonzero value is enough. For `check_slot_zero`, `isCheckSlot` matches on an expression, `i.val % 3`: open it in `h`, then split on that expression and keep the equation, so that the case for a remainder other than 0 can use it against `h` (lesson 40-02, "Keeping the equation: `cases h : e`").

### 40-02-ex2 hint 3
The rows are `| cons a _, ⟨0, _⟩ => a` and `| cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩`. `get_zero`, `get_succ` and `get_last` are each `rfl`. `get_replicate` starts `intro n a i`, then `induction n with`; the `zero` case is `exact nomatch i` (not `nofun`: `i` is already in the context); the `succ k ih` case starts `rcases i with ⟨_ | j, h⟩`. `kills_getOrZero` is `intro h`, then `exact absurd (h 1 5 ⟨0, by decide⟩) (by decide)`. `check_slot_zero` is `unfold isCheckSlot at h`, then `cases hk : i.val % 3 with`; the `zero` case is `rfl`, the `succ j` case `simp [hk] at h`.

### 40-02-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/02-ex2-read-a-slot/SlotGet.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-02-ex2m hint 1
`dividesEach_nil`: every `d` divides each entry of the vector with no entries, because there are none. `dividesEach_cons`: for one entry more, `d` divides each entry exactly when it divides the first entry and each entry of the rest. `dvd_sum`: such a `d` divides the sum.

### 40-02-ex2m hint 2
"At every slot" is a `∀` over the slots that exist, `Fin n`, and the entry at slot `i` is `xs.get i`. Prove `dividesEach_cons` in two directions. Left to right: read your hypothesis at slot 0, and at slot `i.val + 1` for each slot `i` of the rest; `omega` proves that both are in range. Right to left: take the slot apart into its number and its proof, as `get` does. For `dvd_sum`, use induction on the vector: the hypothesis `h` is carried into each case because its type mentions the vector, and `dividesEach_cons` splits it. In the `nil` case the goal is `d ∣ 0`: by the definition of `∣`, a witness `c` with `0 = d * c`, and `c = 0` works, since `d * 0` computes to `0`. For `parity_zero`, `parity` matches on an expression, `k % 2`: open it in `hp`, then split on that expression and keep the equation, which the odd case needs against `hp` (lesson 40-02, "Keeping the equation: `cases h : e`").

### 40-02-ex2m hint 3
The body is `∀ i : Fin n, d ∣ xs.get i`. `dividesEach_nil` is `intro i`, then `exact nomatch i`. Right to left in `dividesEach_cons`: `intro h i`, then `rcases i with ⟨_ | k, hk⟩`. `dvd_sum` starts `induction xs with`; the `nil` case is `exact ⟨0, rfl⟩`, or `exact Nat.dvd_mul_right d 0` (`d * 0` computes to `0`); the `cons a ys ih` case starts `have h2 := (dividesEach_cons d a ys).mp h` and ends with `Nat.dvd_add`. `parity_zero` is `unfold parity at hp`, then `cases h : k % 2 with`; the `zero` case is `rfl`; the `succ j` case is `simp [h] at hp`.

### 40-02-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/02-ex2m-a-divisor-of-every-entry/DivisorEach.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-02-st hint 1
Put the cursor at the end of the line that ends `-- @at r1` and read the line that starts `i :`. Then do the same at `r2`: once with the cursor at the start of the line (before the split), once at its end (after it). Count the goals after the split.

### 40-02-st hint 2
`induction xs` carries `i` into each case, because the type of `i` mentions the length of `xs`; its type changes with the length. After the split, the second goal has a hypothesis about the number of the slot. To finish: in the first case both sides compute to the same value; in the second, `ih` is about every slot of the shorter batch, so give it a slot built from `k` and a proof made from `h`.

### 40-02-st hint 3
Copy each type from the state, with the mark `✝` (or `†`) on the made-up name. The first case is `rfl`; the second is `exact ih ⟨k, by omega⟩`.

### 40-02-st hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/02-st-where-the-index-changed/AppendSlot.lean`, and the protected answers are `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 40-02 check your explanation
**A good answer, for 40-02-ex2 (read a slot):**

- *What I proved, and why the statement says what I meant:* "My `get` returns the reading at slot `i` of a batch of exactly `n`: `get_zero` and `get_succ` are the two sentences of the description, so together they fix the value at every slot of every batch, by induction on the batch. `get_last` checks one real batch, and `get_replicate` holds for every length. The slot has type `Fin n`, so a slot outside the batch cannot even be written."
- *Which hypothesis or definition, if changed, breaks it:* "If `get` matched on `i.val` instead of `i`, the second row could not prove that `k` is below the length of the rest, and the definition would not compile (`demos/MatchForgetsFin.lean`). If the slot type were `Nat`, `get` would need a case for slots past the end, and `get_replicate` would be false for them or would need a hypothesis."
- *What this proof does not establish:* "That the batch the sensor sends has its readings in the order they were taken, or that `n` is the real batch size; the theorems are about my `get` on `Vec`, not about the device."

**A weak answer:** "I matched on cons and used omega, and the theorems were rfl."

**Why it is weak:** it lists moves, not claims. It does not say why no `nil` row was needed, what the bound `h` in the second row is for, or what the theorems leave out.

**For 40-02-ex2m (a divisor of every entry):** a good answer says that `DividesEach d xs` quantifies over `Fin n`, the slots that exist, so the empty vector holds it with no case to check and every slot of a longer vector is in range; that `dividesEach_cons` splits the statement into the first entry and the rest, and `dvd_sum` follows for every vector by induction; that a definition saying only "`d` divides the sum" makes `dvd_sum` immediate and fails `dividesEach_cons`; for the second prompt, that a `get` matching on `i.val` loses the bound its second row needs, and that with `Nat` for slots `get` would need some value for slots past the end, so the statement would talk about entries that do not exist; and that nothing is proved about integers, and the converse is false (2 divides 1 + 1 and neither entry).

## 40-03 · Motives

### 40-03-ex1 hint 1
Three goals, each with an equation you would like to rewrite with. In `same_slot`, two positions with equal numbers hold the same reading. In `doubled_length`, a batch of 3 listed twice lists 6. In `paired_nonempty`, a batch with two readings for each of at least one sensor is not empty. In each, `rw [h]` alone does not work; ask what mentions the term you would rewrite.

### 40-03-ex1 hint 2
`same_slot`: the thing that mentions `i` is the proof `hi`, so use a tool that may replace a proof by another proof of the same fact, or one that replaces `i` everywhere at once. `doubled_length`: the thing that mentions `n` is the vector `xs`; bring the length into sight with list facts and the lemma `toList_length` before you use `h`, or replace `n` everywhere at once first. `paired_nonempty`: `cases xs` cannot solve `2 * n = 0`; make the length a variable with `generalize`, and give the equation a name so that the empty case can use it.

### 40-03-ex1 hint 3
`same_slot` is `simp only [h]`. `doubled_length` starts `rw [List.length_append, toList_length]` and ends with `omega`. `paired_nonempty` starts `generalize hk : 2 * n = k at xs`, then `cases xs with`; the `nil` case is `omega`, the `cons` case `simp [Vec.toList]`.

### 40-03-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/03-ex1-three-ways-past-a-motive/ThreeWays.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-03-ex2 hint 1
Write `last`, the final value of a vector with at least one value. Then show what it does on one value, in front of a longer vector and on three readings; what it means to return the reading pushed last with `snoc`, and that `last` does; that the last value is at most the sum; and that a buffer whose configured size is `k + 1` can be read as a vector of length `k + 1` with the same readings.

### 40-03-ex2 hint 2
For `last`, list two cases: a vector of exactly one value, and a vector of at least two, where the answer is the last of the tail. `last_cons` needs the tail to be a `cons` before the second case applies: take `xs` apart first. `ReadsNewest l` is `∀ {n : Nat} (xs : Vec Nat n) (a : Nat), l (xs.snoc a) = a`. `last_snoc` is an induction on `xs`, whose length is a variable, after `intro n xs a`; for `kills_first`, one batch of one reading with a different reading pushed is enough. `last_le_sum` cannot be an induction on `xs`, whose length is `n + 1`; induct on `n`, and take `xs` apart in each case. In `config_last`, `cap` hides in the type of `buf`: replace it everywhere at once, and then `buf` is the vector the statement asks for.

### 40-03-ex2 hint 3
The definition is `| _, cons a nil => a` and `| _, cons _ (cons b rest) => (cons b rest).last`. `last_cons` is `cases xs with | cons b rest => rfl`. `last_snoc` has the step `simp only [Vec.snoc, last_cons, ih]`. `kills_first` is `intro h`, then `exact absurd (h (Vec.cons 1 Vec.nil) 2) (by decide)`. `last_le_sum` starts `induction n with`; its `succ k ih` case is `cases xs with | cons a rest =>`, then `rw [last_cons]`, `have hr := ih rest`, `simp only [Vec.sum]` and `omega`. `config_last` is `cases h`, then `exact ⟨buf, rfl, last_le_sum buf⟩`.

### 40-03-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/03-ex2-a-buffer-of-known-size/NewestReading.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-03-ex2m hint 1
Write `coeff c i hi`, the coefficient at position `i`, where `hi` proves that `i` is in range. Then show it on `3 + 5x + 7x²` and at position 0; say what happens to the positions when a constant term is put in front, and that `coeff` does it; that equal positions give equal coefficients, and pass divisibility on; and that the constant term is at most the sum of all coefficients.

### 40-03-ex2m hint 2
Match on `c`, `i` and `hi` together: position 0 of a vector with a first value is that value, and position `i + 1` is position `i` of the tail, with a new range proof. You need no case for the empty vector. `ShiftsUp co` is `∀ {n : Nat} (a : Nat) (c : Vec Nat n) (i : Nat) (h : i + 1 < n + 1) (hi : i < n), co (Vec.cons a c) (i + 1) h = co c i hi`; for `kills_constTerm`, a polynomial of two coefficients read at position 1 is enough. In `coeff_congr` and `dvd_coeff_of_eq`, `i` sits in the type of the proof `hi`: use a tool that can replace a proof, or replace `i` everywhere at once. In `coeff_zero_le_sum`, `n + m` sits in the type of `c` and in `h`, and the goal uses both; `generalize` must replace it in all of them at once.

### 40-03-ex2m hint 3
The definition is `match c, i, hi with`, with the cases `| Vec.cons a _, 0, _ => a` and `| Vec.cons _ rest, i + 1, h => rest.coeff i (by omega)`. `coeff_example` and `coeff_zero` are `rfl`; `coeff_succ` is `intro n a c i h hi`, then `rfl`; `kills_constTerm` is `intro h`, then `exact absurd (h 1 (Vec.cons 2 Vec.nil) 0 (by decide) (by decide)) (by decide)`. `coeff_congr` is `simp only [h]`; `dvd_coeff_of_eq` is `cases h`, then `exact hd`. `coeff_zero_le_sum` starts `generalize hk : n + m = k at c h`, then `cases c with`; the `nil` case is `omega`, and the `cons a rest` case is `rw [coeff_zero]`, `simp only [Vec.sum]`, `omega`.

### 40-03-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/03-ex2m-equal-positions/CoefficientAt.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-03-st hint 1
Put the cursor at the end of the `generalize` line, the one that ends `-- @at r1`, and read the context from the top. Count the hypotheses whose type starts with `Vec`, and find the one hypothesis besides `hk` that still says `n + m`. Then put the cursor on the `sorry` of the `nil` case and read `hk` there.

### 40-03-st hint 2
`generalize … at xs` replaces `n + m` in the type of `xs`, and in the goal because the goal uses `xs`, and keeps the equation as `hk`. It does not touch a hypothesis it was not told about. Unlike `rw [h] at xs` in the lesson, it leaves no old copy behind. In the `nil` case, `cases` has put `0` where `k` was, everywhere, `hk` included.

### 40-03-st hint 3
The answers are a number of vectors, the type with `k` in it, the name of the hypothesis about `0 < n + m`, and `hk` with `0` on its right side. The `nil` goal is false on its own; the case closes because `hk` and `h` clash, which `omega` sees. The `cons` case is `simp [Vec.toList, toList_length]`.

### 40-03-st hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/03-st-which-xs-the-goal-means/MergedLength.lean`, and the protected answers are `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 40-03 check your explanation
**A good answer, for 40-03-ex2 (a buffer of known size):**

- *What I proved, and why the statement says what I meant:* "`last` returns the final value of a non-empty vector: it is pinned down on one value, in front of a longer vector and on 1, 2, 3, and the value pushed with `snoc` is the last. The newest reading is at most the batch total. A buffer whose configured size is `k + 1` holds the same readings as a vector of length `k + 1` whose last value is at most its sum; the statement has to say it that way, because `buf.last` does not typecheck while `buf` has length `cap`."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : cap = k + 1` there is no vector of length `k + 1` with the readings of `buf`, so `config_last` is false for a buffer of another size. If `last` returned the first value, `last_three` and `last_cons` would fail. If `last` asked for `Vec α n` instead of `Vec α (n + 1)`, it would need a value for the empty vector."
- *What this proof does not establish:* "That the buffer's readings are recent, sorted or distinct, or that the real buffer keeps the newest reading last: the model is a vector of numbers."

**A weak answer:** "I used cases h because rw did not work, and induction for the rest."

**Why it is weak:** it names moves, not claims. It does not say why `rw [h]` failed (`cap` sits in the type of `buf`), why the statement needs the vector of length `k + 1`, or what the model leaves out.

**For 40-03-ex2m (equal positions):** a good answer says that `coeff c i hi` is the coefficient at position `i`, kept in range by the proof `hi`, and is pinned down at positions 0 and `i + 1` and on `3 + 5x + 7x²`; that `coeff_congr` and `dvd_coeff_of_eq` are one substitution on paper and need `simp only [h]` or `cases h` in Lean, because `i` also sits in the type of `hi`; that `coeff_zero_le_sum` needs `h : 0 < n + m` in its statement, since `c.coeff 0 h` cannot be written without it, so the theorem says nothing about the empty vector; that `generalize … at c h` must name `h`, because the goal uses `h` as a proof about `n + m`; and that the coefficients are natural numbers, so nothing covers negative or rational ones.


## 40-04 · `cast` and equality of types

### 40-04-ex1 hint 1
`toList_cast`: a batch moved along an equation between two lengths holds the same readings. `cast_self`: moving a vector along "this type equals itself" changes nothing. `nil_append_heq`: an empty batch in front gives back the same batch, compared with `HEq` because Lean writes the two lengths differently.

### 40-04-ex1 hint 2
In the first goal, `xs` has the type `Vec α p`, so `rw [h]` meets the motive problem of lesson 40-03. But `h : p = q` is an equation between two variables, and lesson 40-03 has the move that takes such an equation apart: afterwards there is one length, and the cast is along `rfl`. For the other two, ask whether both sides already compute to the same value of the same type; if they do, the move of lesson 07-01 closes the goal.

### 40-04-ex1 hint 3
`toList_cast` is `cases h`, then `rfl`. `cast_self` and `nil_append_heq` are each `rfl`: `cast` along `rfl` computes away, and `m + 0` computes to `m`.

### 40-04-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/04-ex1-move-a-vector-along-an-equation/MoveAlong.lean`, and the model answer is `EXPLAIN.md` beside it.

### 40-04-ex2 hint 1
Three batches merged in two groupings hold the same readings in the same order. Say it three ways: the left-hand merge moved along the equation between the two lengths equals the right-hand merge; the two merges are heterogeneously equal; the two merges have the same list of readings, for every three batches.

### 40-04-ex2 hint 2
`append` takes its first vector apart, so the first two proofs are an induction on `xs`, as `append_nil_cast` and `append_nil_heq` are in lesson 40-04's worked file. In the `nil` case both sides compute to `ys.append zs`. In the `cons` case use the supplied helper (`cast_cons` for the cast, `cons_heq` for `HEq`) at the regrouping equation one size down, and the induction hypothesis. Lean cannot guess that equation from the goal: give it explicitly. `SameReadings app` is `∀ {n m k : Nat} (xs : Vec Nat n) (ys : Vec Nat m) (zs : Vec Nat k), (app (app xs ys) zs).toList = (app xs (app ys zs)).toList`; for `kills_appendBump`, the batches `0`, `0` and the empty batch are enough. The third proof needs no induction: turn both lists into lists joined by `++`.

### 40-04-ex2 hint 3
The `cons` case of the cast form is `exact (cast_cons (Nat.add_assoc k m _).symm a _).trans (congrArg (Vec.cons a) ih)`; of the `HEq` form, `exact cons_heq (Nat.add_assoc k m _).symm a _ _ ih`. The list form is `intro n m k xs ys zs`, then `simp [toList_append]`. `kills_appendBump` is `intro h`, then `exact absurd (h (Vec.cons 0 Vec.nil) (Vec.cons 0 Vec.nil) Vec.nil) (by decide)`.

### 40-04-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/04-ex2-regroup-three-batches/RegroupBatches.lean`, and the model answer is `EXPLAIN.md` beside it.

### 40-04-ex2m hint 1
`sum_cast`: moving a vector along an equation between two lengths keeps its sum. `dvd_sum_cast`: a divisor of the sum of `xs` divides the sum of the moved vector. `EmptyKeepsSum app`: for every vector, appending the empty vector with `app` keeps the sum, an equation between two numbers.

### 40-04-ex2m hint 2
`sum_cast` has the shape of the warm-up's `toList_cast`: the equation is between two variables, so take it apart first, and the cast computes away. `dvd_sum_cast` should not repeat that work: rewrite the goal with `sum_cast`, which turns it into a statement about `xs`. `EmptyKeepsSum app` is `∀ {n : Nat} (xs : Vec Nat n), (app xs Vec.nil).sum = xs.sum`, an equation between two numbers; for `kills_appendBump`, the vector `0` is enough. For `sum_append_nil`, split the sum of the append with `sum_append`, and the sum of the empty vector is 0.

### 40-04-ex2m hint 3
`sum_cast` is `cases h`, then `rfl`. `dvd_sum_cast` is `rw [sum_cast h]`, then `exact hd` (without the `h`, `rw` leaves `p = q` as a second goal). `sum_append_nil` is `intro n xs`, then `simp [sum_append, Vec.sum]`. `kills_appendBump` is `intro h`, then `exact absurd (h (Vec.cons 0 Vec.nil)) (by decide)`.

### 40-04-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/04-ex2m-a-sum-ignores-the-cast/SumIgnoresCast.lean`, and the model answer is `EXPLAIN.md` beside it.

### 40-04-st hint 1
Put the cursor at the end of the line that ends `-- @at k1`, and list the context from the top: which names were there before the line, and which are left? Then do the same at `-- @at k2`.

### 40-04-st hint 2
`cases` on an equation between two variables replaces one variable by the other everywhere, in every type that mentions it, and the equation leaves the context. `cases` on an `HEq` between two values of one type does the same to the two values. The goal after the second line compares `Vec.cons a` of something with itself; the type of `Vec.cons` says one more than the length of its tail.

### 40-04-st hint 3
After `k1`, `q` is gone and `ys` has the type `Vec α p`. After `k2`, `ys` is gone. Both sides of the goal are `Vec.cons a xs`, of type `Vec α (p + 1)`. The proof finishes with `rfl`.

### 40-04-st hint 4
The protected answers are in `solutions/chapters/40-dependent-types/exercises/04-st-what-cases-took-away/ANSWERS.toml`, and the full proof in `WhatCasesTook.lean` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 40-04 check your explanation
**A good answer, for 40-04-ex2 (regroup three batches):**

- *What I proved, and why the statement says what I meant:* "Merging three batches as `(xs, ys), zs` or as `xs, (ys, zs)` gives the same readings in the same order. Lean cannot state that with `=` on the vectors, because the lengths are written `k + (m + n)` and `k + m + n`; so I stated it three ways: the first merge moved along `Nat.add_assoc` equals the second, the two are heterogeneously equal, and their lists are equal. All three quantify over every three batches."
- *Which hypothesis or definition, if changed, breaks it:* "There are no hypotheses. If `append` recursed on its second vector, the inductions would have to be on `zs`, and the lengths would compute differently. Leaving out the regrouping equation in the `cons` case (writing `_`) fails, because Lean cannot guess it."
- *What this proof does not establish:* "That later proofs about the cast form are cheap: each one still has to remove the cast with a lemma about variable lengths. Nothing about time stamps or real sensors."

**A weak answer:** "I proved append is associative with cast and HEq and toList."

**Why it is weak:** it does not say why `=` alone could not state the fact (the two lengths differ by computation), and it does not compare the three statements, which is what the lesson is about.

**For 40-04-ex2m (a sum ignores the cast):** a good answer says that `sum_cast` holds for every equation between lengths because `cases` can take an equation between two variables apart, that `dvd_sum_cast` shows why the lemma pays (one `rw` instead of a motive error), that `sum_append_nil` needs no cast because both sides are numbers, and that nothing is proved about other number types or about overflow.

## 40-05 · Choosing a design

### 40-05-ex1 hint 1
Three times the same fact: joining a batch with the empty batch on the right gives back the batch. In the subtype design that is an equation between batches; in the vector design it is an equation between the lists underneath; for a plain list it is `xs ++ [] = xs`.

### 40-05-ex1 hint 2
A value of the subtype is a pair of a list and a proof; take `xs` apart into the two with `obtain`, then let `simp` open `VecS.append` and `VecS.nil` and compare the lists. The vector statement follows the recursion of `append` and `toList`, so it is an induction on `xs`, one case per constructor. The list statement is an induction on the list too, or a library rule you met in lesson 07-05.

### 40-05-ex1 hint 3
`VecS.append_nil` starts `obtain ⟨l, h⟩ := xs`, then `simp [VecS.append, VecS.nil]`. `Vec.toList_append_nil` is `induction xs with`, `| nil => rfl`, and in the `cons a ys ih` case `simp [Vec.append, Vec.toList, ih]`. `list_append_nil` can be `exact List.append_nil xs`.

### 40-05-ex1 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/05-ex1-the-same-fact-two-ways/EmptyOnTheRight.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-05-ex2 hint 1
Write the rotation of a list of readings by `k` places to the left, one place at a time: one place takes the first reading and puts it at the back. Then check it on four real batches, on zero places and on the empty batch. Write `KeepsLength r`, the statement that a rotation `r` never changes the number of readings, prove it for your `rotateBy`, and refute it for `dropFirst`.

### 40-05-ex2 hint 2
Rotating one place moves the first reading to the back; rotating by `k + 1` places is one place and then `k` more; an empty batch stays empty. Define `rotateBy` by matching on `k` and `xs` together: three rows, for zero places, for an empty list, and for `k + 1` places on `a :: as`, which calls `rotateBy` again on a shorter count and a rotated list. `KeepsLength` quantifies over every `k` and every list. Its proof follows the recursion: an induction on `k`, and because the step rotates a different list than `xs`, the induction hypothesis must hold for every list (lesson 08-04), so introduce `k` alone before the induction. Inside the step, one case per shape of the list. For the kill, one batch of one reading and zero places is enough; `decide` compares the two lengths.

### 40-05-ex2 hint 3
The last row of the definition is `| j + 1, a :: as => rotateBy j (as ++ [a])`. The examples and `rotateBy_zero` are `rfl`; `rotateBy_nil` is `cases k <;> rfl`. The statement is `∀ (k : Nat) (xs : List Nat), (r k xs).length = xs.length`. `length_rotateBy` starts `intro k`, then `induction k with`; the `zero` case is `intro xs; rfl`; the `succ k ih` case is `intro xs`, then `cases xs with`, `| nil => rfl`, `| cons a as => simp [rotateBy, ih]`. The kill is `intro h`, then `exact absurd (h 0 [3]) (by decide)`.

### 40-05-ex2 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/05-ex2-choose-for-a-rotation/RotateBeside.lean`; the model answer to the design question is `EXPLAIN.md` in the same folder.

### 40-05-ex2m hint 1
Write "multiply every coefficient by `c`" twice, for a vector and for a list, check it on two polynomials, and prove that the sum of the coefficients, the value at 1, is multiplied by `c`; for lists, say it first, for every factor and list. Then the length of the scaled list, and that the scaled value at 1 is a multiple of `c`. Last, truncation: keep the first `k` coefficients of a list, and say how many are left.

### 40-05-ex2m hint 2
Each definition matches on its input: the empty case gives the empty vector or list, and the other case multiplies the first coefficient and scales the rest. `ScalesSum sc` is `∀ (c : Nat) (xs : List Nat), sumL (sc c xs) = c * sumL xs`; for `kills_scaleHead`, the factor 2 and the list `[1, 1]` are enough. Each sum theorem is an induction on the input; in the step, open the definitions, use the induction hypothesis, and let multiplication distribute over the sum of the first coefficient and the rest. For the divisibility, rewrite the sum with `sum_scale` first; `c * s` is a multiple of `c` by a library rule. `truncL` matches on `k` and the list together, as `rotateBy` does in the code variant. `length_truncL` is an induction on the list, for every `k` (the step truncates the rest by `k - 1`), with one case per shape of `k` inside; `simp` with the definition and the induction hypothesis turns the step into a fact about `min` it can finish.

### 40-05-ex2m hint 3
`Vec.scale` has the rows `| Vec.nil => Vec.nil` and `| Vec.cons a ys => Vec.cons (c * a) (ys.scale c)`. The `cons` case of `sum_scale` is `simp [Vec.scale, Vec.sum, ih, Nat.mul_add]`; `sumL_scaleL` is `intro c xs` and the same induction with `scaleL` and `sumL`. `kills_scaleHead` is `intro h`, then `exact absurd (h 2 [1, 1]) (by decide)`. `dvd_sum_scale` is `rw [sum_scale]`, then `exact Nat.dvd_mul_right c xs.sum`. `truncL` has the rows `| 0, _ => []`, `| _ + 1, [] => []` and `| j + 1, a :: as => a :: truncL j as`. `length_truncL` starts `induction xs generalizing k with`; the `nil` case is `cases k <;> rfl`; the `cons a as ih` case is `cases k with`, `| zero => simp [truncL]`, `| succ j => simp [truncL, ih]`.

### 40-05-ex2m hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/05-ex2m-coefficients-inside-or-beside/ScaleTwoWays.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-05-ex3 hint 1
`reverse_snoc`: put `a` at the end of a batch and reverse it, and you get `a` in front of the reversed batch. `reverse_reverse`: reversing twice gives back the batch you started with.

### 40-05-ex3 hint 2
Both are inductions on `xs`, one case per constructor; the empty cases compute. In the step of `reverse_snoc`, open `snoc` and `reverse` and use the induction hypothesis. In the step of `reverse_reverse`, opening `reverse` once leaves the reverse of a `snoc`, which is exactly the left side of `reverse_snoc`.

### 40-05-ex3 hint 3
The `cons b ys ih` case of `reverse_snoc` is `simp only [Vec.snoc, Vec.reverse, ih]`. The `cons a ys ih` case of `reverse_reverse` is `simp only [Vec.reverse, reverse_snoc, ih]`. Both `nil` cases are `rfl`.

### 40-05-ex3 hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/05-ex3-reverse-twice/ReverseTwice.lean`, and the model answer for `NOTES.md` is `EXPLAIN.md` beside it.

### 40-05-ex4m hint 1
A tuple is a function out of `Fin n`, so `scaleT c a` is the function that sends each index `i` to `c` times the value of `a` at `i`. The two evaluations are closed terms: Lean can compute both sides.

### 40-05-ex4m hint 2
For `sum_scaleT`, open `scaleT` and look for a Mathlib lemma that takes a constant factor out of a finite sum. For `sum_snoc`, look for a lemma that splits a sum over `Fin (n + 1)` into the indices below `n` and the last one, then for what `Fin.snoc` gives at each of them.

### 40-05-ex4m hint 3
`sum_scaleT` is `simp only [scaleT]` and then `rw [Finset.mul_sum]`. `sum_snoc` starts with `rw [Fin.sum_univ_castSucc]`; the two lemmas that finish it are `Fin.snoc_castSucc` and `Fin.snoc_last`.

### 40-05-ex4m hint 4
The full solution is `math/solutions/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/TupleSums.lean`, with `EXPLAIN.md` beside it.

### 40-05-st hint 1
Put the cursor at the end of the line that ends `-- @at c1` and count the goals the Infoview lists; then do the same at `c2`. Read the case name above each goal, and the hypotheses in the first goal after `c2`.

### 40-05-st hint 2
`cases` makes one goal for each constructor that could have built the value (lesson 40-02). A vector of type `Vec α (n + 1)` cannot be `nil`, whose length is 0; a list can be empty, and then `h` says something false about the empty list. A false hypothesis closes its goal; the other goals compute.

### 40-05-st hint 3
The vector proof is `rfl`. In the list proof the first GAP is `exact absurd rfl h` and the second is `rfl`. The type the `✝` vector has uses the `n` from the theorem's header.

### 40-05-st hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/05-st-two-designs-one-goal/FirstOfTwoBatches.lean`, and the protected answers are `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 40-05 check your explanation
**A good answer, for 40-05-ex2 (choose for a rotation):**

- *What I proved, and why the statement says what I meant:* "`rotateBy k xs` rotates the readings left by `k` places, one at a time. The three examples pin the order and the wrap-round, `rotateBy_zero` and `rotateBy_nil` pin the edge cases, and `length_rotateBy` says that no reading is lost or invented, for every `k` and every list."
- *Which hypothesis or definition, if changed, breaks it:* "If the definition dropped the first reading instead of moving it, `length_rotateBy` would be false; if it stopped at the end of the batch, `rotateBy_four` would be false. Without `generalizing xs` the induction hypothesis talks about the wrong list and the step does not go through."
- *What this proof does not establish:* "That the ring buffer really starts at slot `k`, or anything about speed: one place at a time walks the batch once per place."
- *(Optional) Which design I would ship:* "Plain lists with `length_rotateBy` beside them, rotating by slicing: the vector type would follow one place at a time with `snoc`, but slicing gives lengths `n - k` and `min k n`, and the vector version would carry a cast."

**A weak answer:** "I wrote rotateBy with a match and used induction and simp; vectors are better because they check lengths."

**Why it is weak:** it names moves, not claims, does not say which theorems pin the rotation down or what breaks them, and states a preference without the cost: which operation's length computes, and which does not.

**For 40-05-ex2m (coefficients inside or beside):** a good answer says that `Vec.scale` and `scaleL` multiply every coefficient by `c`, and that `sum_scale` and `sumL_scaleL` say the value at 1 is multiplied by `c`, with the same proof; that the list design owes one more theorem, `length_scaleL`, which the vector design gets from the type of `Vec.scale`; that a `scale` that drops a coefficient is refused by Lean in the vector design and breaks `length_scaleL` in the list design, while one that multiplies only the first coefficient breaks `sum_scale` in both; for the optional prompt, which design it would ship and why (scaling keeps the length along its own recursion, so here the index costs nothing); and that nothing is said about multiplying two polynomials, where the number of coefficients changes.

## 40-mx · Mixed

### 40-mx hint 1
Two facts about the device's loop `sumAcc`, which carries a running total `acc`: from any starting total it returns that total plus the sum of the batch, and from 0 it returns the sum.

### 40-mx hint 2
The loop hands `acc + a`, not `acc`, to the rest of the batch. An induction on `xs` with `acc` fixed gives an induction hypothesis about the wrong starting total, so make the hypothesis hold for every starting total (lesson 08-04). The vector is an inductive family, and `induction` on it works as on a list (lesson 40-01).

### 40-mx hint 3
Start `sumAcc_eq` with `induction xs generalizing acc with`. In the `cons` case, unfold one step of each definition with `simp only [Vec.sumAcc, Vec.sum, ih]`; the arithmetic left is for `omega`. `sumAcc_zero` is `rw [sumAcc_eq]`, then `omega`: `exact sumAcc_eq xs 0` is refused, because it proves `xs.sumAcc 0 = 0 + xs.sum`, and `0 + xs.sum` does not compute to `xs.sum` while `xs.sum` is unknown (lesson 07-01).

### 40-mx hint 4
The full solution is `solutions/chapters/40-dependent-types/exercises/mx-a-running-total/RunningTotal.lean`, with `EXPLAIN.md` beside it.

## 40-review · A length theorem for `reverse`

### 40-review hint 1
The teammate's theorem builds, and what it says is true. The question is whether it says anything that the type `Vec α n → Vec α n` had not already said, and whether a caller can use it to learn which reading comes first.

### 40-review hint 2
The length of the list of any `Vec α n` is `n` (`toList_length`, lesson 40-01). A theorem whose proof uses only that fact holds for every function with the same type, so it cannot tell `reverse` from a function that changes nothing. Step 2 of `REVIEW.md` tries exactly that. A useful statement relates the readings of `xs.reverse` to the readings of `xs`, through their lists, the one type in which both can be compared: the list of the reversed batch is the list of the batch, reversed. The step of its proof needs the file's `toList_snoc`.

### 40-review hint 3
State `xs.reverse.toList = xs.toList.reverse` with the same name and arguments, and prove it by `induction xs with`. The `nil` case is `rfl`. In the `cons` case, `reverse` puts the head after the reversed tail: `simp [Vec.reverse, Vec.toList, toList_snoc, ih]` finishes it.

### 40-review hint 4
The fixed file is `solutions/chapters/40-dependent-types/review/VecReverse.lean`, and a model review comment is in `solutions/chapters/40-dependent-types/review/REVIEW-ANSWER.md`.

## 40-ai1 · A correct proof full of casts

### 40-ai1 hint 1
Two questions, kept apart: is the assistant's proof correct, and is its statement the one the team should keep? The first is answered by the build and the axiom list; the second by what it costs to use the theorem, which GAPs `g1` to `g3` measure.

### 40-ai1 hint 2
The two groupings have lengths `n + (m + p)` and `n + m + p`, so `=` between them needs a cast (lesson 40-04). A statement about their lists has no such problem: both sides are `List α`. For `g1`, rewrite every `toList` of an `append` into a list append, then regroup the lists. For `g2`, the cast disappears once the equation of lengths is taken apart (lesson 40-03). For `g3`, rewrite the right-hand side into the assistant's cast form, then remove the cast with `toList_cast`.

### 40-ai1 hint 3
`g1`: `rw [toList_append, toList_append, toList_append, toList_append, List.append_assoc]`. `g2`: `cases h` then `rfl`. `g3`: `rw [← append_assoc_cast xs ys zs, toList_cast (Nat.add_assoc n m p).symm]`; without the explicit equation, `rw` leaves it as a goal of its own.

### 40-ai1 hint 4
The full solution is `solutions/chapters/40-dependent-types/ai/1-cast-soup/CastSoup.lean`, and the verdict with its evidence is `solutions/chapters/40-dependent-types/ai/1-cast-soup/ANSWER.md`.

### 40-ai1 review rubric
**A complete review has these three parts.** If one is missing, reread lesson 40-04 (`cast` and why to avoid it) and lesson 40-05 (choosing a design), then rewrite that part.

1. The verdict, with evidence: the proof is correct. It builds, it uses no `sorry`, `./prove axioms` shows no axiom outside the standard list, and its statement is associativity, cast so that `=` typechecks.
2. The cost, concretely: every theorem that uses `append_assoc_cast` must take the cast apart again. Name what it took you: a lemma such as `toList_cast` and the length equation written out again, against one line of rewrites for the list statement.
3. The recommendation: keep the list statement (or the `HEq` form `append_assoc_heq`) as the theorem callers use, or a design without the length in the type, and say why. A review that prefers the list statement because of the axiom lists misreads them: both are within the standard list, and the difference says how a proof was built, not what it says.

**A weak review:** "The proof uses casts and HEq, which are hard to read, so it is probably wrong. Rewrite it without casts."

**Why it is weak:** it judges correctness by appearance and gives no evidence (the build and the axiom list say the proof is correct); it never says what a caller pays; and "without casts" is not possible for this statement with `=`, so it asks for something that cannot be done instead of naming the statement to keep.

## 40-gate · An evaluator whose terms carry their type

### 40-gate hint 1
`eval` gives a term its value: a `Nat` for a number term, a `Bool` for a flag term. `fold` replaces a sum of two literals by one literal, after folding its two sides, and otherwise keeps each constructor. `KeepsValue f` and `TwiceIsOnce f` are statements about any folder `f`, for every term of either type; the kills say each one must be false for one of the two earlier folders.

### 40-gate hint 2
`Term.eval` returns `t.denote`, and `Ty.denote` is an `abbrev`, so in the `add` case the values are `Nat`s that `+` accepts, and in the `le` case `decide` turns `≤` into a `Bool`. A `match` on a `Term Ty.num` lists only the constructors whose type can be `Term Ty.num` (lesson 40-02). In `fold`, the `add` case matches on the folded sides, not on `a` and `b`. Write the statements with `∀ {t : Ty} (e : Term t)`, so that they cover both types. In the proofs, `intro` the type and the term, then `induction e with`; in the `add` case, `cases` on `a.fold` and `b.fold` takes the `match` apart (so does `split`; `grind` is refused). For the kills, `cases` on an equation between terms built from different constructors leaves no case.

### 40-gate hint 3
`KeepsValue f` can be `∀ {t : Ty} (e : Term t), (f e).eval = e.eval`. For `eval_fold`, after `intro t e` and `induction e with`, the `add` case starts `simp only [Term.fold, Term.eval]`, then `rw [← iha, ← ihb]`, then `cases a.fold with` and, inside the literal case, `cases b.fold with`; each case is `rfl`. The `le` and `ite` cases are `simp only` with the definitions and the induction hypotheses. `fold_fold` has the same outline; in its `add` case, after `simp only [Term.fold]`, write `revert iha ihb` before you take `a.fold` and `b.fold` apart, so that the two induction hypotheses are split together with the goal. `kills_keepLeft` starts `intro h` and applies `h` to one small term, for example `Term.add (Term.lit 1) (Term.lit 2)`; `absurd` and `decide` finish it. In `kills_padZero`, `h (Term.lit 1)` is an equation between two terms that differ in a constructor inside them, and `cases` on that equation closes the goal.

### 40-gate hint 4
The reference solution is `solutions/chapters/40-dependent-types/gate/TypedEval.lean`. Before you open it, run `./prove check --gate 40` and read which check and which statement the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 40-gate paper rubric
**A complete answer contains these four parts.** Parts 1 and 2 answer question 1 of `gate/PAPER.md`, part 3 answers question 2 and part 4 answers question 3. If one is missing, reread lesson 40-02 (dependent pattern matching) and lesson 08-03 (structural induction), then rewrite that part.

1. The base cases and the simple steps: `fold (lit n)` is `lit n` and `fold (bool b)` is `bool b`, so their values are unchanged. For `le a b`, `fold` gives `le (fold a) (fold b)`, whose value compares the values of `fold a` and `fold b`, which the two induction hypotheses turn into the values of `a` and `b`. For `ite c a b`, the same with three hypotheses: the flag, and both branches.
2. The `add` case in full, with the two situations. If `fold a` is `lit x` and `fold b` is `lit y`, then `fold (add a b)` is `lit (x + y)`, whose value is `x + y`; the hypotheses say the value of `a` is `x` and the value of `b` is `y`, so this is the value of `add a b`. Otherwise `fold (add a b)` is `add (fold a) (fold b)`, whose value is the value of `fold a` plus the value of `fold b`, and the hypotheses finish it. The second situation needs no further split: there `fold` returns `add (fold a) (fold b)` whatever the two folded sides are, so one argument covers all of them. Only the Lean proof splits, because a `match` computes only when it can see the constructors.
3. What the index did: a `match` on a `Term Ty.num` lists `lit`, `add` and `ite` only, because `bool` and `le` build flag terms, so `eval` never meets a sum of a number and a flag. An evaluator without the index must return something for `add (lit 1) (bool true)`, an error value or an `Option`, and every theorem about it must carry that case as a hypothesis or an extra branch.
4. What the statements leave open: both hold for the folder that changes nothing, so neither says that `fold` folds anything. A good answer names such a property, for example "a sum of two literals becomes one literal", and says how far the gate covers it: the hidden checks run `fold` on a few small terms and compare the result, which pins that property on those terms only, not for every term. A property no check covers, such as "`fold` never makes a term larger", is a correct answer too, if it says so.

**A weak answer:** "By induction on `e`. All cases follow from the induction hypotheses. The `add` case is the same as the others. The types make it impossible to add a flag."

**Why it is weak:** it names the method but never writes a case; "the same as the others" skips the only case where `fold` changes the term, and the two situations in it; and the last sentence names the benefit of the index without saying what the `match` lists or what an untyped evaluator would have to return.

## 40-gate-twin · `zip` and `transpose` for vectors

### 40-gate-twin hint 1
`zip` pairs slot by slot, `unzip` splits the pairs, `zipWith f` combines slot by slot with `f`, and `transpose` turns `m` rows into `n` columns. `GetTranspose tr` says what `tr` puts in each slot of each column, for every grid; the kill says the old transposer breaks it.

### 40-gate-twin hint 2
Each function recurses on its first vector, and the type tells you the other one has the same length, so a `match` on both lists only the two rows `nil, nil` and `cons, cons` (lesson 40-02). `transpose` of no rows must still produce `n` columns, each empty: `replicate` makes them. For a row `r` on top of the rows `rs`, each column of the result is a value of `r` put on top of a column of `transpose rs`. In the proofs, take the slot apart with `rcases i with ⟨_ | k, h⟩`, and close a slot of the empty vector with `exact nomatch i`.

### 40-gate-twin hint 3
`transpose` can be `match rows with | nil => replicate n nil | cons r rs => zipWith cons r rs.transpose`. Prove a lemma first, in `helpers`: slot `i` of `zipWith f xs ys` is `f` of the two slots `i`, by induction on `xs`. `get_transpose` then starts `intro m n rows i j` and `induction rows with`, and each case of the slot is `simp only [Vec.transpose, get_zipWith]` followed by `rfl` or the induction hypothesis. The kill applies `h` to the grid with rows `[1]` and `[2]`.

### 40-gate-twin hint 4
The reference solution is `solutions/chapters/40-dependent-types/gate/twin/VecZip.lean`. Run `./prove check --gate 40 --twin` first and read which check the report names.

### 40-gate-twin paper rubric
**A complete answer contains these four parts.** Parts 1 and 2 answer question 1 of `gate/twin/PAPER.md`, part 3 answers question 2 and part 4 answers question 3. If one is missing, reread lesson 40-01 (indexed families) and lesson 40-02, then rewrite that part.

1. The hand computation: with rows `[1, 2, 3]` and `[4, 5, 6]`, `transpose` of the second row alone is the three columns `[4]`, `[5]`, `[6]` (each value put on an empty column from `replicate`), and adding the first row puts `1`, `2`, `3` on top of them: `[1, 4]`, `[2, 5]`, `[3, 6]`.
2. The induction: for no rows there is no slot `i`, so nothing to prove. For a row `r` on top of `rs`, column `j` of the result is `r`'s slot `j` on top of column `j` of `transpose rs` (the `zipWith` lemma). If `i` is the first slot, that is `r`'s slot `j`, which is slot `j` of row `i`. If `i` is slot `k + 1`, it is slot `k` of column `j` of `transpose rs`, which the induction hypothesis turns into slot `j` of row `k` of `rs`, that is, of row `i` of the grid.
3. The empty grid: the type `Vec (Vec α m) n` asks for `n` columns whatever `m` is, so with `m = 0` the result is `n` empty columns. A result with no columns would not have this type unless `n = 0`; columns of another length would not have it either, so the case cannot go wrong silently.
4. What the types did and did not do: a `zip` that pairs each value with the other batch's value in another slot (for example from a reversed batch) still compiles and is refused by `get_zip` and the hidden checks; a property left unstated, such as `transpose (transpose rows) = rows`, which can be stated with the file's definitions because both sides have type `Vec (Vec α n) m`.

**A weak answer:** "Transpose swaps rows and columns, so slot `i` of column `j` is slot `j` of row `i`. The types make sure the lengths are right, so nothing can go wrong."

**Why it is weak:** the first sentence restates the claim instead of proving it, with no induction and no use of the `zipWith` lemma; the second confuses the lengths, which the types fix, with the values in each slot, which only the theorems fix.
