<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 06 · Quantifiers: ∀ is a function, ∃ is a sealed pair

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the goal's main quantifier or connective, or the hypothesis you must use, and the move that proves or uses it. The moves are the rows of the state/prove/use grid: figure I10 in chapter 05 for the connectives, and figure I601 in 06-04 and the table at the top of `CONCEPTS.md` for `∀` and `∃`.
- **Hint 3** gives the first line, the witness, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 06-01 · ∀ is a function

### 06-01-ex1 hint 1
`use_at_three`: `h` says that every number with `P` has `Q`, and `h3` says that 3 has `P`. You must show that 3 has `Q`. `any_value`: show that every number with `P` has `P`.

### 06-01-ex1 hint 2
A `∀` in a hypothesis is used by giving it a value: `h 3` is what `h` says about 3 (the "use" side of the `∀` row in `CONCEPTS.md`). A `∀` in the goal is proved with `intro`, which names an arbitrary number; an arrow after it is a `∀` too, so the same `intro` can name its hypothesis.

### 06-01-ex1 hint 3
`use_at_three` is one line that starts `exact h 3`. `any_value` starts `intro n hn`.

### 06-01-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/01-ex1-give-it-a-value/ForallBasics.lean`. Compare `use_at_three` with the worked `use_at_two` above it.

### 06-01-ex2 hint 1
`owner_or_editor_can_edit`: in each case you hold one user `u` and one fact about `u` (an owner, or an editor), and must show that `u` may edit. `suspended_team_cannot_edit`: everyone on the team is suspended, and a suspended status overrides every role; show that the edit check says `false` for everyone on the team.

### 06-01-ex2 hint 2
The rules are `∀` facts: use each one by applying it to the user you hold, then to the fact about that user. The goal of `suspended_team_cannot_edit` is a `∀ u ∈ team`, so it starts with `intro`, which names an arbitrary user and gives the fact that the user is on the list. `allSuspended` is used the same way: apply it to that user and that fact.

### 06-01-ex2 hint 3
GAP g1 is one line that starts `exact ownerRule u`. GAP g3 starts `intro u hu`, and its last line starts `exact suspended_cannot_edit u.role u.status`.

### 06-01-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/01-ex2-every-user-can-edit/EveryUserRule.lean`.

### 06-01-ex2m hint 1
`divisors_bounded`: given that `n` is positive, show that every number that divides `n` is at most `n`. `thirty_bound`: every divisor of 30 is at most 30, which is the first theorem at `n := 30`.

### 06-01-ex2m hint 2
The goal of `divisors_bounded` is a `∀` followed by an arrow: prove it with `intro`, naming the number and its hypothesis, then use the library fact that ends in `≤`. A theorem is a function of everything before its colon, so `thirty_bound` is `divisors_bounded` applied to a number and to one proof.

### 06-01-ex2m hint 3
GAP g1 starts `intro d hd` and ends `exact Nat.le_of_dvd hn hd`. GAP g2 is one line that starts `exact divisors_bounded 30`; the last argument is a proof of `0 < 30`, and `decide` can give it.

### 06-01-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/01-ex2m-every-divisor/DivisorsBounded.lean`.

### 06-01-st hint 1
The goal is a pair: `alice` can edit, and `bob` can edit. `h` says that every user can edit, so it covers both, if you keep it general.

### 06-01-st hint 2
In the demo, look at the context of the second goal after `constructor`: which facts about users are left? `specialize` replaces the `∀` hypothesis by one value of it, so it is a CHOICE. In your proof, split the goal with `constructor` and use `h` once per user, by applying it.

### 06-01-st hint 3
The goal became unprovable at `specialize h alice`: after it, the only fact left is `h : canEdit alice`, which says nothing about `bob`. Your proof starts `constructor`, and each case is one line that starts `exact h`.

### 06-01-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/01-st-the-specialize-that-forgot/BothCanEdit.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-01 check your explanation
**A good answer, for 06-01-ex2 (the share policy over users):**

- *What I proved, and why the statement says what I meant:* "If owners may edit and editors may edit, then every user who is an owner or an editor may edit; and if everyone on a team is suspended, the edit check `canEdit` says `false` for everyone on that team. The statements say what I meant because each starts with `∀ u`, so it speaks about every user, and the proof named an arbitrary `u` instead of checking particular users."
- *Which hypothesis or definition, if changed, breaks it:* "If `editorRule` were dropped, the editor case of the first theorem would have nothing to conclude `canEdit` from. If `allSuspended` spoke only about the first user on the list, the second theorem would be false for the others; and if a suspended row of `canEdit` said `true`, it would be false for that role."
- *What this proof does not establish:* "That the rules of the first theorem are right, or that a deployed service calls `canEdit` before every edit, or that `team` lists every real user."

**A good answer, for 06-01-ex2m (bounded divisors):**

- *What I proved:* "Every divisor of a positive number `n` is at most `n`, for every such `n`, and in particular every divisor of 30 is at most 30."
- *What breaks it:* "Without `hn` the first statement is false: 5 divides 0, and 5 is not at most 0. `thirty_bound` would also break if 30 were not positive, because then no proof could be passed to the first theorem."
- *What it does not establish:* "Anything about `Int`, or which numbers divide 30. It rests on the library lemma `Nat.le_of_dvd`."

**A weak answer:** "I used intro and then the rule, and Lean accepted it."

**Why it is weak:** it describes the tactics instead of the statement, does not say that the variable was arbitrary or what that buys, names no hypothesis whose change would break the proof, and says nothing about what the theorem leaves out.

## 06-02 · Bound and free names

### 06-02-ex1 hint 1
`refl_and_succ`: after the supplied `intro k`, prove that the parameter is at most itself and that the bound number is below the next one. `succ_and_refl`: the same two facts in the other order, with an `intro` you write.

### 06-02-ex1 hint 2
Both goals are pairs, built with `⟨_, _⟩` (lesson 03-02), and each half is a library fact from lesson 06-01: `Nat.le_refl` and `Nat.lt_add_one`, each applied to a number. In `refl_and_succ` the supplied `intro k` reuses the parameter's name, so the state shows the parameter as `k✝`. Typing `k` now reaches only the new number; to pass the parameter, write `_` and let Lean read it off the goal (lesson 03-03). In `succ_and_refl`, pick a name that is not already in the state, as the worked `le_ten_and_refl` does with `m`, and both numbers keep names you can type.

### 06-02-ex1 hint 3
The first GAP is `exact ⟨Nat.le_refl _, Nat.lt_add_one k⟩`. The second is two lines: `intro j`, then `exact ⟨Nat.lt_add_one k, Nat.le_refl j⟩` (any fresh name works in place of `j`).

### 06-02-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/02-ex1-a-fresh-name/FreshNameWarmup.lean`. Compare `succ_above_fresh`, `succ_above_same` and `param_needed_same` in `examples/FreshNames.lean`: the same kind of proof with a fresh name, with a reused one, and with a reused one where the parameter is still needed.

### 06-02-ex2 hint 1
`every_number_under_100_false`: `hall` claims that every number is at most 100. Find one number where that fails, and turn the failure into `False`. `requests_under_limit`: a request within the limit is within 100, because the limit itself is.

### 06-02-ex2 hint 2
`hall` is a `∀` hypothesis, so you use it by applying it to a number of your choice (lesson 06-01): `hall 101` is a proof of a claim about 101. That claim is false and closed, so `decide` proves its negation, and `absurd` (lesson 05-03) turns a proof and its negation into any goal, `False` included. In `requests_under_limit`, `intro` names the request and its bound, and then two bounds chain into one: `Nat.le_trans` (lesson 06-01) takes them in chain order, first `r ≤ limit`, then `limit ≤ 100`.

### 06-02-ex2 hint 3
The first GAP is `exact absurd (hall 101) (by decide)`. The second starts `intro r hr`; the last line applies `Nat.le_trans` to `hr` and `h`.

### 06-02-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/02-ex2-the-limit-that-hid/LimitShadow.lean`.

### 06-02-ex2m hint 1
`inner_claim_false_at_zero`: `hall` claims that every number that divides itself is positive. 0 divides itself, and 0 is not positive. `divisors_renamed`: `d` divides `a`, and `a` is positive, so `d` is positive.

### 06-02-ex2m hint 2
`hall` is a `∀` over `a` followed by an arrow, so it takes a number and then a proof that the number divides itself: `Nat.dvd_refl 0` is a proof of `0 ∣ 0`. What comes out is a proof of `0 < 0`, which is false and closed, so `decide` proves its negation, and `absurd` (lesson 05-03) gives `False`. In `divisors_renamed`, `intro` names the divisor and its hypothesis, then `Nat.pos_of_dvd_of_pos` takes the divisibility first and the positivity second.

### 06-02-ex2m hint 3
The first GAP is `exact absurd (hall 0 (Nat.dvd_refl 0)) (by decide)`. The second starts `intro d hd`; the last line applies `Nat.pos_of_dvd_of_pos` to `hd` and `h`.

### 06-02-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/02-ex2m-the-divisor-that-hid/DivisorShadow.lean`.

### 06-02-st hint 1
In the demo, compare the context before and after `intro x`: one variable has a new label, and `h` follows it. For your proof: if 5 ≤ x and x ≤ y, then 5 ≤ y.

### 06-02-st hint 2
After `intro x` the parameter is shown as `x✝`, `h` is about `x✝`, and the goal is about the new, arbitrary `x`, so `exact h` offers a fact about the wrong number. Rename the bound variable to read the claim: every number `y` is greater than 5, which fails at 0. In your proof, `y ≥ x` is notation for `x ≤ y` (typed `\ge`), so `h` and the hypothesis you introduce form the chain 5 ≤ x ≤ y; `Nat.le_trans` (lesson 06-01) joins it.

### 06-02-st hint 3
The demo's goal became unprovable before the proof began: the statement is false. Your proof is `intro y hy`, then `exact Nat.le_trans h hy`.

### 06-02-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/02-st-which-x/WhichX.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-02 check your explanation
**A good answer, for 06-02-ex2 (the limit that hid):**

- *What I proved, and why the statement says what I meant:* "If the limit is at most 100, every request whose cost is within the limit is within 100. The request has its own name, `r`, so the `∀` ranges over requests and `h` stays about the limit. The teammate's version reused `limit` for the bound variable, which turned it into 'every number is at most 100', and I refuted that at 101."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h`, a limit of 500 would let a request of 300 through, so the conclusion fails. Without the condition `r ≤ limit`, the statement says every request is within 100, the same false claim as the teammate's."
- *What this proof does not establish:* "That any real service enforces the limit, or that a request's cost is a natural number of milliseconds: the model is one `Nat` per request. The witness shows only that a limit of 50 satisfies `h`."

**A good answer, for 06-02-ex2m (the divisor that hid):**

- *What I proved:* "If `a` is positive, then every divisor of `a` is positive. The divisor is named `d` and bound by the `∀`; `a` stays the parameter that `h` is about."
- *What breaks it:* "Without `h`, `a = 0` gives a counterexample: 0 divides 0. Reusing `a` as the bound name makes the inner claim 'every number is positive', which fails at 0, as `inner_claim_false_at_zero` shows."
- *What it does not establish:* "Anything about `Int`, or how large a divisor can be; it rests on `Nat.pos_of_dvd_of_pos` and on `decide` for the witness."

**A weak answer:** "I renamed the variable and then used le_trans."

**Why it is weak:** it names moves, not the claim. It does not say which number each name stands for, why the teammate's statement was false, or what the theorem leaves out.

## 06-03 · ∃ is a sealed box

### 06-03-ex1 hint 1
`counterexample_refutes`: some number fails `P`, but you are not told which one. Show that this rules out "every number has `P`". After the supplied `intro hall` you are assuming that every number has `P`, and you must reach `False`.

### 06-03-ex1 hint 2
`h` is an `∃` hypothesis, so open it: `obtain` with a pattern of two names, one for the number and one for what is known about it (a SAFE move). `hall` is a `∀`, so use it by applying it to a number: the one the box handed you. A negation applied to a proof of its statement gives `False` (05-03). The rows for `∀` and `∃` are in the table at the top of `CONCEPTS.md`.

### 06-03-ex1 hint 3
The first line is `obtain ⟨n, hn⟩ := h`. Then `hall n` is a proof of `P n`, and `hn` is a proof of `¬ P n`.

### 06-03-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/03-ex1-open-the-box/OpenTheBox.lean`.

### 06-03-ex2 hint 1
Some user is an editor. Editors can edit, and whoever can edit can view. Show that "no user can view" is false: after the supplied `intro hall` you are assuming that no user can view, and you must reach `False`.

### 06-03-ex2 hint 2
`h` is an `∃`: open it with `obtain` first. `editorRule`, `viewRule` and `hall` are all `∀`s, so each is used by applying it to a user, and the only user you know anything about is the one the box handed you. Follow the chain at that user: editor, then can edit, then can view, then `False`.

### 06-03-ex2 hint 3
`obtain ⟨u, hu⟩ := h`. Then `viewRule u (editorRule u hu)` is a proof that `u` can view, and `hall u` turns such a proof into `False`.

### 06-03-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/03-ex2-someone-can-view/SomeoneCanView.lean`.

### 06-03-ex2m hint 1
Some number `d` divides `n` and is neither 1 nor `n`. Show that `n` is not prime: after the supplied lines you are assuming that every divisor of `n` is 1 or `n` (`hdiv`), and you must reach `False`.

### 06-03-ex2m hint 2
`h` is an `∃` whose body is an "and" of three facts, so one `obtain` with four names opens it. `hdiv` is a `∀`: use it at the divisor from the box, with the proof that it divides `n`. The result is an "or", so split it with `rcases`. In each case a `≠` fact clashes with an equation: `d ≠ 1` is `¬ (d = 1)`, a negation you apply to a proof of `d = 1`.

### 06-03-ex2m hint 3
`obtain ⟨d, hd, h1, hn⟩ := h`, then `rcases hdiv d hd with h' | h'`.

### 06-03-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/03-ex2m-a-proper-divisor/ProperDivisor.lean`.

### 06-03-st hint 1
Some user cannot edit, so "every user can edit" is false. For the notes: find the step in the teammate's attempt after which the goal `False` could no longer be reached.

### 06-03-st hint 2
Look for a CHOICE badge in the step list. Compare `hall` before and after that step, and ask which user `hu` talks about once the box is open. For your own proof: assume the `∀`, open the box, and only then use the `∀`, at the box's user.

### 06-03-st hint 3
The step is `specialize hall admin`. Your proof starts `intro hall`, then `obtain ⟨u, hu⟩ := h`.

### 06-03-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/03-st-the-wrong-user-first/LockedOut.lean`, and a model answer for the notes is in `EXPLAIN.md` in the same folder.

### 06-03 check your explanation
**A good answer, for 06-03-ex2 (someone can view):**

- *What I proved, and why the statement says what I meant:* "If some user is an editor, then it is not the case that no user can view. The hypothesis is an `∃`, so it claims an editor exists without naming one, and the conclusion `¬ ∀ u, ¬ canView u` says exactly 'not nobody can view'. The proof opens the box and follows the two rules at the user inside it."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h` the statement is false when there are no users at all: then 'no user can view' holds with nobody to check. Without `viewRule`, an editor might be unable to view, and nothing would clash with `hall`."
- *What this proof does not establish:* "Which user can view: the proof never learns who the editor is. That the two rules describe a real sharing service: they are assumptions."

**A good answer, for 06-03-ex2m (a proper divisor):**

- *What I proved:* "A natural number with a divisor other than 1 and itself is not prime, with prime meaning the course definition `IsPrime`."
- *What breaks it:* "If the box allowed `d = 1` or `d = n`, there would be no clash: every number has those divisors. If `IsPrime` dropped its second half, nothing would speak about divisors at all."
- *What it does not establish:* "It does not find a divisor; it starts from one. It does not decide primality of any number: the witness at 9 supplies the divisor 3, and `decide` cannot settle `¬IsPrime 9` at all (`demos/PrimeNotDecided.lean`)."

**A weak answer:** "I used obtain to get u and then exact with the rules."

**Why it is weak:** it lists moves, not the claim. It does not say why the `∀`s must be used at the box's user, which hypothesis the result depends on, or what the theorem leaves out.

## 06-04 · Building witnesses

### 06-04-ex1 hint 1
`seven_divides_91`: show that 91 is 7 times some natural number. `big_member`: show that one of 3, 8 and 5 is greater than 6.

### 06-04-ex1 hint 2
Both goals are `∃` statements (`7 ∣ 91` unfolds to one), so you prove them by naming a witness (the `∃` row of figure I601): `exists w`, or the pair `⟨w, …⟩`. For a divisibility the witness is the quotient; for `∃ x ∈ xs, P x` it is a member of the list. `exists` then tries to close what is left by itself.

### 06-04-ex1 hint 3
The quotient of 91 by 7 is 13, so `exists 13`. The member above 6 is 8, so `exists 8`.

### 06-04-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/04-ex1-name-a-witness/NameAWitness.lean`.

### 06-04-ex2 hint 1
Each statement says that some position of a log holds a certain entry. Find the position. In `has_server_error` you also say which code sits there. In `head_is_an_entry` the log is unknown except for its first entry `x`.

### 06-04-ex2 hint 2
Each goal is an `∃`, so name the witness with `exists` (the `∃` row of figure I601). `∃ i c, …` is two `∃`s, and `exists` takes both witnesses separated by a comma. Positions count from 0. After the witnesses, what is left is a fact about one call of `entryAt`, which `exists` can settle by computing when everything in it is known.

### 06-04-ex2 hint 3
301 sits at position 1, so `exists 1`. The code 500 sits at position 3: `exists 3, 500`. The first entry of any non-empty log is at position 0.

### 06-04-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/04-ex2-find-the-entry/FindTheEntry.lean`.

### 06-04-ex2m hint 1
`dvd_of_eq_mul`: you know that `b` equals `a` times `k`, and must show that `a` divides `b`. `common_multiple_4_6`: find one number that is above 0, a multiple of 4, a multiple of 6 and below 24.

### 06-04-ex2m hint 2
`a ∣ b` is an `∃`: "there is a `c` with `b = a * c`". Prove it with a pair, a witness and a proof of the equation at that witness (the `∃` row of figure I601). In `dvd_of_eq_mul` the equation you need is already a hypothesis. In `common_multiple_4_6`, name the number with `exists`; it then checks the four conditions itself, the two divisibilities among them.

### 06-04-ex2m hint 3
`dvd_of_eq_mul` is `exact ⟨k, h⟩`. The common multiple is 12: `exists 12`.

### 06-04-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/04-ex2m-divisibility-witnesses/DivisibilityWitnesses.lean`.

### 06-04-st hint 1
You know that some user is an owner, and that every owner can edit. Show that some user can edit.

### 06-04-st hint 2
The goal is an `∃`, so at some point you name a user. The hypothesis `h` is also an `∃`: open it with `obtain` (06-03) and you hold a user `u` with `hu : owner u`. Which user can you show can edit? Open the box before you choose; in the demo, the choice came first.

### 06-04-st hint 3
For `NOTES.md`: compare the goal after `exists guest` with what the opened box says, at `s2` in `demos/WitnessBeforeBox.lean`. For the proof, the first line is `obtain ⟨u, hu⟩ := h`, and `rule u hu` proves `canEdit u`.

### 06-04-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/04-st-the-witness-chosen-too-soon/SomeoneCanEdit.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-04 check your explanation
**A good answer, for 06-04-ex2 (find the entry):**

- *What I proved, and why the statement says what I meant:* "That the log `codes` holds 301 at some position, and a code of at least 500 at some position, and that the first entry of any non-empty log sits at position 0. Each statement is an `∃`, so each proof names its witness: positions 1 and 3, the code 500, and position 0."
- *Which hypothesis or definition, if changed, breaks it:* "Change `codes` so that it has no 301 and `has_redirect` becomes false: no witness works. Change `entryAt` to count from 1 and every witness moves; `head_is_an_entry` would need position 1."
- *What this proof does not establish:* "Anything about a real service's log. The theorems are about the list `codes` and the function `entryAt` defined in the file."

**A good answer, for 06-04-ex2m (divisibility witnesses):**

- *What I proved:* "That `b = a * k` gives `a ∣ b` with witness `k`, and that 4 and 6 have a common multiple between 0 and 24, namely 12."
- *What breaks it:* "Drop `0 < c` and the witness 0 proves the second statement, which then says nothing about common multiples. Drop `c < 24` and 24 works without any thought."
- *What it does not establish:* "That 12 is the least common multiple, or anything about other pairs of numbers: one witness shows that one value works."

**A weak answer:** "I used exists with the right number and it worked."

**Why it is weak:** it does not say what the witness is a witness *for*, which property it had to satisfy, or what the statement leaves out. "It worked" is the build talking, not the statement.

## 06-05 · Order matters

### 06-05-ex1 hint 1
Each statement says: for every number `n`, there is a number `m` (and in `two_steps_above`, also a `k`) with some property. After `intro n`, `n` is fixed but unknown, and you choose the rest. `pinned_between` wants a number that is at least `n` and at most `n`; `two_steps_above` wants a number above `n` and a number above that one.

### 06-05-ex1 hint 2
The goal is an `∃`, so you supply the witness and its proof together, as in 06-04: `exact ⟨w, proof⟩`. When the body is an `∧`, or there are two `∃` in a row, the anonymous constructor takes the parts in order, flattened: `⟨m, k, proof1, proof2⟩`. The witnesses may be written in terms of `n`, because `n` was introduced first (figure I14). The library facts from 06-01 do the rest: `Nat.le_refl a : a ≤ a` and `Nat.lt_add_one a : a < a + 1`.

### 06-05-ex1 hint 3
`pinned_between` starts `exact ⟨n, Nat.le_refl n,`. In `two_steps_above` take `m = n + 1` and `k = n + 1 + 1`; the two proofs are `Nat.lt_add_one` applied at `n` and at `n + 1`.

### 06-05-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/05-ex1-the-witness-follows-n/FollowsN.lean`.

### 06-05-ex2 hint 1
`per_request_budget`: for every request `r`, some timeout `t` is at least `cost r`, and `cost` can be any function at all. `nightly_has_one`: one timeout `t` is at least every cost in the list `nightly`.

### 06-05-ex2 hint 2
In `per_request_budget` the order is `∀ r, ∃ t`: after `intro r`, the timeout may be written in terms of `r`. A fixed number fails, because `cost r` can be larger than any number you name; put the cursor after a wrong `exists 1000` to see the goal it leaves. In `nightly_has_one` the order is `∃ t, ∀ r ∈ nightly`: you choose `t` first, and then the rest is a closed statement about a fixed list, which `decide` checks (01-05).

### 06-05-ex2 hint 3
`per_request_budget`: `exact ⟨cost r, Nat.le_refl (cost r)⟩`. `nightly_has_one`: `exact ⟨t, by decide⟩` with `t` the largest cost in `nightly`.

### 06-05-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/05-ex2-a-timeout-per-request/TimeoutPerRequest.lean`.

### 06-05-ex2m hint 1
`each_has_bigger_member`: in any list, each member `x` has a member `m` of the same list with `x ≤ m`. `has_multiple_at_least`: each number `a` has a multiple `b` that is at least `a`. `eventually_at_least`: for each bound `k`, every number from some point `N` on is at least `k`. `no_threshold_for_every_bound`: no single `N` does that for every bound at once.

### 06-05-ex2m hint 2
Both goals are `∃`, and both witnesses may depend on the names introduced before them. `∃ m ∈ xs, P m` asks for three parts: a number, a proof that it is in `xs`, and a proof of `P` at that number; `⟨m, hm, hp⟩` packs them. Which member of `xs` do you already have a membership proof for? For the multiple: which multiple of `a` is easiest to prove is a multiple? `Nat.dvd_refl a : a ∣ a` (03-04) and `Nat.le_refl a : a ≤ a` (06-01) are the facts you need. For the threshold: which `N` makes `N ≤ n` already say `k ≤ n`? For the swap, after `rintro ⟨N, hN⟩`, `hN` takes a bound, a number and a proof of `N ≤ n`: pick the number `N` itself, and a bound just above it.

### 06-05-ex2m hint 3
`each_has_bigger_member`: `exact ⟨x, hx, Nat.le_refl x⟩`. `has_multiple_at_least`: the witness is `a` itself. `eventually_at_least`: `exact ⟨k, fun n hn => hn⟩`. `no_threshold_for_every_bound`: `hN (N + 1) N (Nat.le_refl N)` is a proof of `N + 1 ≤ N`, which is `N < N` on `Nat`; pass it to `Nat.lt_irrefl N`.

### 06-05-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/05-ex2m-as-big-as-each/AsBigAsEach.lean`.

### 06-05-ex3 hint 1
For every list `xs`: either `xs` is the empty list, or some member `m` of `xs` is at least as big as every member of `xs`. The `∃ m` comes before the `∀ x`, so `m` is one number that must work for every member.

### 06-05-ex3 hint 2
The goal starts with `∀ xs`, so start with `intro xs`. Then ask what `xs.max?` returns: `Option.eq_none_or_eq_some xs.max?` says it is `none` or `some x` for some `x`. That is an "or" with a box on its right, so `rcases` splits it and opens the box in one pattern (05-02, 06-03). In each case, read the equation through one of the two `max?` facts with `.mp`, and choose the side of the `∨` that fact proves (`Or.inl` or `Or.inr`, 05-02).

### 06-05-ex3 hint 3
`rcases Option.eq_none_or_eq_some xs.max? with h | ⟨m, h⟩`. The `none` case is one line: `exact Or.inl (List.max?_eq_none_iff.mp h)`. In the other case: `obtain ⟨hm, hle⟩ := List.max?_eq_some_iff.mp h`, then `exact Or.inr ⟨m, hm, hle⟩`.

### 06-05-ex3 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/05-ex3-a-list-and-its-maximum/ListMaximum.lean`; the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-05-st hint 1
In `demos/ConstantTimeout.lean`, look at the goal after each of the two steps. After `intro r`, the goal is an `∃` about an arbitrary `r`. After `exists 300`, the goal is a statement about that `r` and the number 300. Is that statement true for every `r`?

### 06-05-st hint 2
A goal that is false for some value of an arbitrary variable can never be closed, so the step that produced it is where the proof died. For `NOTES.md`: name that step, one value of `r` that makes the goal false, and which names existed when the witness was chosen (figure I14). For the starter: the statement has the order `∀ r, ∃ t`, so the timeout may be written in terms of `r`; `Nat.le_refl a : a ≤ a` closes a goal `a ≤ a`.

### 06-05-st hint 3
The proof dies at `exists 300` (anchor `s2`); `r = 301` shows it. The starter's proof is `intro r` followed by `exact ⟨r + 50, Nat.le_refl (r + 50)⟩`.

### 06-05-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/05-st-one-timeout-for-all/OneTimeoutForAll.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-05 check your explanation
**A good answer, for 06-05-ex2 (a timeout per request):**

- *What I proved, and why the statement says what I meant:* "For every request there is a timeout at least as large as its cost, whatever the cost function is; the timeout is `cost r`, which depends on `r`. And one timeout, 1200, covers the whole nightly batch. The first statement has the order `∀ r, ∃ t`, a timeout per request, which is what a per-request budget means."
- *Which hypothesis or definition, if changed, breaks it:* "Swapping the order of the first statement to `∃ t, ∀ r, cost r ≤ t` breaks it: for a cost function with no upper bound, such as the identity, no single `t` works. Adding a request of cost 1300 to `nightly` breaks the witness 1200, though not the statement."
- *What this proof does not establish:* "That any real request finishes within its timeout, or that 1200 is a sensible timeout. The theorems are about numbers; `decide` checked four inequalities about one fixed list."

**A good answer, for 06-05-ex2m (as big as each):**

- *What I proved:* "In every list, each member has a member at least as big, namely itself; every number `a` has a multiple at least as large, namely `a`; and for every bound `k`, every number from `k` on is at least `k`. Each witness depends on the names introduced before it. With `∃ N` in front of `∀ k`, the threshold statement is false, and I proved its negation."
- *What breaks it:* "Swapping the quantifiers. `∃ m ∈ xs, ∀ x ∈ xs, x ≤ m` is false for the empty list. `∃ b, ∀ a, a ∣ b ∧ a ≤ b` is false: any `b` fails at `a = b + 1`."
- *What it does not establish:* "That a list has a largest member; that is the swapped order, and the Stretch proves it for non-empty lists."

**A weak answer:** "I proved there is always a bigger number, by `Nat.le_refl`."

**Why it is weak:** it does not say which variables the witness depends on, or what the statement would claim with its quantifiers swapped, so it cannot show that the order was the one meant. It also names the lemma instead of the statement.

## 06-06 · Negating quantified statements

### 06-06-ex1 hint 1
`none_exists`: each number fails `P` (`h`). Show that no number has `P`: assuming a number with `P` must lead to `False`.

### 06-06-ex1 hint 2
The goal `¬ ∃ n, P n` is an arrow into `False` (lesson 05-03) whose input is a box (lesson 06-03). `rintro` assumes the box and opens it in one step, giving a number and a proof that it has `P`. `h` is a `∀`: use it at that number, and the result is a negation that refuses the proof you hold.

### 06-06-ex1 hint 3
GAP g1 starts `rintro ⟨n, hn⟩`, and its last line starts `exact h n`.

### 06-06-ex1 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/06-ex1-none-means-each-fails/NoneMeansEachFails.lean`. Compare `none_exists` with the worked `each_fails` above it: the same two facts, used in the other order.

### 06-06-ex2 hint 1
Claim 1 says every cost is at most its timeout; claim 2 says some cost gets the timeout 1000. Decide each claim before you prove anything: what are `timeoutFor 500`, `timeoutFor 950` and `timeoutFor 2000`?

### 06-06-ex2 hint 2
Move each negation in. Claim 1's negation becomes `∃ r, ¬ r ≤ timeoutFor r`: one cost above its timeout refutes it. To prove the `_neg` slot, `intro h` assumes the claim, then `h` used at a number gives a fact about one fixed cost, which `by decide` can check; `absurd` turns a fact and its refutation into `False`. Claim 2 is an `∃`: give a witness and a proof (lesson 06-04).

### 06-06-ex2 hint 3
Claim 1 is false, because the timeout stops at 1000 while costs do not; prove `always_covered_neg`, starting `intro h`, then `exact absurd (h 2000) (by decide)`. Claim 2 is true; prove `cap_reached` with `exact ⟨900, by decide⟩`, or with any cost of 900 or more. Leave `always_covered` and `cap_reached_neg` as shipped.

### 06-06-ex2 hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/06-ex2-the-spec-that-claimed-too-much/TooStrongSpec.lean`; it keeps the false slot of each pair as `sorry -- GAP`.

### 06-06-ex2m hint 1
`nine_not_prime`: assuming 9 is prime must lead to `False`; the definition says every divisor of 9 is 1 or 9. Then the claim: is every odd number above 1 prime? Try 3, 5, 7 and 9.

### 06-06-ex2m hint 2
`h : IsPrime 9` is a pair (`∧`, lesson 05-01); `obtain` opens it, and its second part is a `∀` over divisors. Use that `∀` at a divisor of 9 that is neither 1 nor 9: you get a claim that `by decide` refutes. For the pair of slots, move the claim's negation in: "some odd number above 1 is not prime". A theorem you proved above is a function: give it what it needs.

### 06-06-ex2m hint 3
GAP g1 is `obtain ⟨_, hdiv⟩ := h`, then a line that starts `exact absurd (hdiv 3`. The claim is false at 9, so prove `odd_prime_neg`: `intro h`, then a line that starts `exact nine_not_prime (h 9`. Leave `odd_prime` as shipped.

### 06-06-ex2m hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/06-ex2m-nine-is-not-prime/NotAllOddPrime.lean`; it keeps `odd_prime` as `sorry -- GAP`.

### 06-06-st hint 1
`h` says that not every number has `P`. The goal asks for one number that lacks `P`. In the demo, after `exfalso`, the goal is `False` instead, and the goal it replaced is gone. Avoid `exfalso`; if you switch to `False`, keep the negated goal as a hypothesis (proof by contradiction, 05-06).

### 06-06-st hint 2
Find a property for which `h` is true, such as "below 5". If `h` can be true, `False` cannot follow from `h` alone, so the goal after `exfalso` was never provable. Getting from `¬ ∀` to `∃ ¬` is the classical direction of a law in lesson 06-06; by hand, it is proof by contradiction (lesson 05-06): assume that no number lacks `P`, and show that every number has `P`, which `h` refuses.

### 06-06-st hint 3
The step that lost the proof is `exfalso`. One line works: `exact Classical.not_forall.mp h`. By hand, start `apply Classical.byContradiction`, `intro hne`, `apply h`, `intro n`; then the goal is `P n`, and a second proof by contradiction finishes it, since a proof of `¬ P n` would put `n` in a box that `hne` refuses.

### 06-06-st hint 4
The full solution is `solutions/chapters/06-quantifiers/exercises/06-st-false-too-soon/SomeLacks.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 06-06 check your explanation
**A good answer, for 06-06-ex2 (the spec that claimed too much):**

- *What I proved, and why the statement says what I meant:* "Claim 1, every request is covered by its timeout, is false; I proved its negation. Moved in, the negation is 'some cost is above its timeout', and 2000 is one: the timeout stops at 1000. Claim 2, some request gets the full 1000 ms, is true, with the witness 900. I tested values first, then proved the side I believed."
- *Which hypothesis or definition, if changed, breaks it:* "The cap in `timeoutFor`. Without it, every cost would be covered, so claim 1 would be true and its negation unprovable."
- *What this proof does not establish:* "Anything about a real gateway: the file models one function on natural numbers. The refutation shows one uncovered cost and says nothing about how many there are."

**A good answer, for 06-06-ex2m (nine is not prime):**

- *What I proved:* "9 is not prime under the course's `IsPrime`, because 3 divides it and is neither 1 nor 9. So the claim 'every odd number above 1 is prime' is false: I proved its negation by using the claim at 9."
- *What breaks it:* "The divisor clause of `IsPrime`. Without it, 9 would count as prime and the refutation would fail. Dropping the condition `1 < n` would not help the claim: 9 still breaks it."
- *What it does not establish:* "How many odd numbers are not prime, or anything about Mathlib's `Nat.Prime`. The axiom list has `propext` and no `Classical.choice`."

**A weak answer:** "The statement was false so I proved the negation with decide."

**Why it is weak:** it does not say what the negation says once moved in, which value refutes the claim, or why that value works. `decide` checked facts about one fixed number only; it could not settle either slot.

## Review, AI item and gate

### 06-review hint 1
The theorem says that `alice`, a member, can view every document in the folder. The teammate's proof does not build: the report quotes one Lean error. Read which argument it names, the type that argument has, and the type Lean expected there, before you change anything.

### 06-review hint 2
A `∀` is a function (lesson 06-01), and `folderRule : ∀ u d, member u → inFolder d → canView u d` takes its four arguments in the order of its binders: a user, a document, a proof about the user, a proof about the document. Write the binders of `folderRule` in a column and the teammate's four arguments next to them. Which pairs do not match?

### 06-review hint 3
The user is `alice` and the document is `d`; `hAlice` is the proof about `alice` and `hd` the proof about `d`. The teammate's first line, `intro d hd`, is right. The second line needs the same four names in the order of the binders. Another route: `apply folderRule` reads the user and the document off the goal, and leaves one goal per proof.

### 06-review hint 4
The fixed proof is `solutions/chapters/06-quantifiers/review/FolderVisible.lean`, and a model review comment is `solutions/chapters/06-quantifiers/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

### 06-ai1 hint 1
The assistant says it proved the contract, and its file builds on its own. Your job is to decide whether the theorem it proved is the contract. Compare the two statements before you look at either proof: same name does not mean same statement.

### 06-ai1 hint 2
Read both statements as games (lesson 06-05). In the contract, `∀ r` comes first: the request is chosen, and then you answer with a timeout. In the assistant's statement, `∃ t` comes first: you must name one timeout before you know which request will arrive. Then list the hypotheses: the contract has only `cost`; what else does the assistant's theorem take?

### 06-ai1 hint 3
Paste the assistant's theorem over the region as step 3 says and run `./prove check 06-ai1`: the statement lock prints the expected statement next to the one it found. The assistant's proof works only because `hcap` hands it a timeout that covers every cost. For the fix, keep the contract's header and let the timeout depend on the request: after `intro r`, which expression in `r` is at least `cost r`? `Nat.le_refl` (lesson 06-01) proves the comparison.

### 06-ai1 hint 4
The solved file is `solutions/chapters/06-quantifiers/ai/1-swapped-quantifiers/TimeoutContract.lean`, and the verdict with its evidence is `solutions/chapters/06-quantifiers/ai/1-swapped-quantifiers/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

### 06-gate hint 1
Each pair is a claim and its negation, so exactly one of the two is true. Do not decide by the order of the quantifiers; decide each claim on its own. Play each claim as a game. In a claim that starts `∀ n`, your opponent picks `n` first and you answer, and your answer may be written in terms of `n`. In a claim that starts `∃ m`, you commit to one `m` first, and your opponent then picks any `n`, having seen your `m`. For each claim, ask what your opponent's best move is, and try small values on paper. Pairs 1 and 4 share a body: compare who picks `m` in each.

### 06-gate hint 2
The moves, whichever side of a pair you choose:

- To prove an `∃`, name a witness and prove the property for it: `exists w`, `refine ⟨w, ?_⟩` or `exact ⟨w, …⟩` (lesson 06-04). A witness may be an expression in a name already in the context, such as `n` itself after `intro n` (06-05). A `∀` goal starts with `intro` (06-01).
- `a ∣ b` is an `∃` on `Nat`: a proof of it is a quotient `c` with a proof of `b = a * c` (06-04). `Nat.dvd_refl a : a ∣ a` and `Nat.dvd_trans` (03-04) chain divisibilities.
- `rfl` closes an equation when both sides compute to the same value. `+` and `*` on `Nat` are defined by recursion on their second argument, so a known second argument computes and an unknown one does not: `n * 0` computes to `0`, while `a * 1` stops at `0 + a` (06-04, `demos/RflStuck.lean`).
- To refute a claim, its negation is a function from the claim to `False` (05-03): `intro h` gives you the claim as a hypothesis, and `rintro ⟨m, hm⟩` opens it at once when it starts with `∃` (06-03). A `∀` hypothesis is a function: apply it to the value that hurts it (06-01), and open what comes back with `obtain` (06-03). You may apply it more than once, at different values.
- When several values break a `∀`, pick one whose contradiction you can reach (06-06): `Nat.not_lt_zero m` refutes `m < 0`, `Nat.lt_irrefl k` refutes `k < k`, `Nat.lt_trans` chains `a < b` and `b < c`, and a closed false fact such as `0 ∣ 1` is refuted by `absurd h (by decide)` (05-03).

### 06-gate hint 3
Claims 1 and 2 are true; claims 3 and 4 are false. So prove `partner_for_each`, `adds_nothing`, `below_and_above_five_neg` and `one_partner_for_all_neg`, and leave the other four as shipped. First lines: `partner_for_each` starts `intro n`, and its witness is `n` itself. `adds_nothing` starts `exists 0` and `intro n`; the goal `n + 0 = n` is closed by `rfl`, because addition computes on its second argument, here the known `0` (`0 + n = n` would not close this way). `below_and_above_five_neg` starts `intro h` and `obtain ⟨m, hm, _⟩ := h 0`. `one_partner_for_all_neg` starts `rintro ⟨m, hm⟩`; `hm m` gives nothing you can use, so apply `hm` at `0` and at `1` and chain the two divisibilities.

### 06-gate hint 4
The reference solution is `solutions/chapters/06-quantifiers/gate/Alternations.lean`. Before you open it, run `./prove check --gate 06` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 06-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Claim 2 is true. The witness is `0`, and `n + 0 = n` because addition on `Nat` is defined by recursion on its second argument: with the second argument `0`, `n + 0` computes to `n`, so `rfl` checks it. The extra sentence says that `m` is chosen first because the `∃ m` stands in front of the `∀ n`: one `m` must work for every `n` that comes after, so it cannot depend on `n`. [06-04, 06-05]
2. Claim 3, the negation: "there is an `n` such that for every `m`, not (`m < n` and `5 < m`)" (`∃ n : Nat, ∀ m : Nat, ¬ (m < n ∧ 5 < m)`), with both quantifiers flipped and the `¬` in front of the whole body. Moving the `¬` through the `∧` as well is optional enrichment, not required: lesson 06-06 does not teach it. [06-06]
3. Claim 3 is false. The refuter picks `n = 0`; the claim then gives an `m` with `m < 0`, which `Nat.not_lt_zero` refutes. Any `n` from 1 to 5 also works: `5 < m` and `m < n` chain by `Nat.lt_trans` into `5 < n`, a closed false fact that `decide` refutes. `n = 6` breaks the claim too (no number lies between 5 and 6), but `5 < m` and `m < 6` do not chain into a contradiction with the lemmas of this chapter, so it is the value to avoid. From 7 up, `m = 6` answers, so those values do not break it. The refutation applies the assumed `∀` to a value you choose and uses no classical step. [06-03, 06-06]
4. Claims 1 and 4: claim 1 is true and claim 4 is false. In claim 1 the opponent picks `n` first and you answer `m = n`, written in terms of `n`; `Nat.dvd_refl n` proves both halves. In claim 4 you must name `m` first. The opponent answers twice: at `n = 0`, `0 ∣ m`; at `n = 1`, `m ∣ 1`; together, by `Nat.dvd_trans`, `0 ∣ 1`, which is false. The value `n = m` alone decides nothing, since `m ∣ m` holds. The order changed the claim, but it did not decide it on its own: claim 2 starts with `∃` and is true, claim 3 starts with `∀` and is false. [06-05]

**A weak answer:** "m = 0 because 0 is small. The negation is ∀ n, ∃ m, ¬ (m < n ∧ 5 < m). Claim 4 starts with ∃, so it is false."

**Why it is weak:** "small" is not a reason (the reason is that `n + 0` computes to `n`); the negation flips only the body, not the quantifiers; and "starts with ∃, so false" is the rule of thumb that claim 2 breaks.

### 06-gate-twin hint 1
Each pair is a claim and its negation, so exactly one of the two is true. Do not decide by the order of the quantifiers. For a claim that starts `∃`, you pick; for a claim that starts `∀`, your opponent picks, and picks the value that hurts you most. Your answer may be written in terms of what was picked before it. Try small values on paper, and do not skip `0`. Pairs 2 and 4 share a body: compare who picks `m` in each.

### 06-gate-twin hint 2
The moves are the primary gate's (its hint 2): name a witness with `exact ⟨w, …⟩` or `exists w` (06-04), and refute with `intro h` or `rintro`, then apply the `∀` to a value you choose, as often as you need, and open what comes back with `obtain` (06-01, 06-03). Subtraction on `Nat` is defined, like addition, by recursion on its second argument, so with a known second argument `rfl` can compute it. `n ∣ 0` holds for every `n`, with the quotient `0`. `Nat.le_trans` chains `a ≤ b` and `b ≤ c`, and a closed false fact such as `1 ≤ 0` is refuted by `absurd h (by decide)` (05-03).

### 06-gate-twin hint 3
Claims 2 and 3 are true; claims 1 and 4 are false. So prove `divides_below_neg`, `level_for_each`, `subtracts_nothing` and `one_level_for_all_neg`, and leave the other four as shipped. First lines: `divides_below_neg` starts `intro h` and `obtain ⟨m, _, hm⟩ := h 0`. `level_for_each` starts `intro n`; its witness is `n` itself. `subtracts_nothing` starts `exists 0` and `intro n`, and `rfl` closes `n - 0 = n`. `one_level_for_all_neg` starts `rintro ⟨m, hm⟩`; apply `hm` at `0` and at `1`, and chain `1 ≤ m` with `m ≤ 0`.

### 06-gate-twin hint 4
The reference solution is `solutions/chapters/06-quantifiers/gate/twin/NatClaims.lean`. Before you open it, run `./prove check --gate 06 --twin` and read which theorem and which check the report names.

### 06-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Claim 3 is true. The witness is `0`, and `n - 0 = n` because subtraction on `Nat` is defined by recursion on its second argument: with the second argument `0`, `n - 0` computes to `n`, so `rfl` checks it. The extra sentence says that `m` is chosen first because the `∃ m` stands in front of the `∀ n`, so one `m` must work for every `n`. [06-04, 06-05]
2. Claim 1, the negation: "there is an `n` such that for every `m`, not (`n ∣ m` and `m < n`)" (`∃ n : Nat, ∀ m : Nat, ¬ (n ∣ m ∧ m < n)`), with both quantifiers flipped and the `¬` in front of the whole body. Moving the `¬` through the `∧` is optional enrichment, not required. [06-06]
3. Claim 1 is false, and `n = 0` is the only value that breaks it. At `0`, the claim gives an `m` with `m < 0`, which `Nat.not_lt_zero` refutes. At `n = 1`, `2`, `3` and every other positive `n`, the witness `m = 0` answers: `n ∣ 0` with the quotient `0`, and `0 < n`. So tests that start at 1 find nothing. The refutation uses no classical step. [06-03, 06-06]
4. Claims 2 and 4: claim 2 is true and claim 4 is false. In claim 2 the opponent picks `n` first and you answer `m = n`; `Nat.le_refl n` proves both halves. In claim 4 you must name `m` first. The opponent answers twice: at `n = 0`, `m ≤ 0`; at `n = 1`, `1 ≤ m`; together, by `Nat.le_trans`, `1 ≤ 0`, which is false. (At `n = m + 1`, the half `m + 1 ≤ m` is `m < m`, which `Nat.lt_irrefl` refutes; that route works too.) The value `n = m` alone decides nothing. The order changed the claim; it did not decide it on its own: claim 3 starts with `∃` and is true, claim 1 starts with `∀` and is false. [06-05]

**A weak answer:** "m = 0 because subtracting nothing changes nothing. The negation is ∀ n, ∃ m, ¬ (n ∣ m ∧ m < n). Claim 4 starts with ∃, so it is false."

**Why it is weak:** the first sentence restates the claim instead of giving the reason Lean accepts (`n - 0` computes to `n`, by the definition of subtraction); the negation flips only the body; and "starts with ∃, so false" is the rule of thumb that claim 3 breaks.

