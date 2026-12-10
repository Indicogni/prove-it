<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints for the reps

Four levels per rep: open them in order, and only when you are stuck (`./prove hint rep-NN`). Opening level 3 or 4 marks the rep "passed with help" on your progress page.

### rep-01 hint 1

Each theorem says: if these rules hold, then this follows. `lab_access` ends in an implication, so its proof starts by assuming the badge.

### rep-01 hint 2

The goal's main connective is `→` for `lab_access` (use `intro`), then an atom such as `lab` that a hypothesis concludes (use `apply` with that hypothesis). `every_floor`'s rule starts with `∀ f`: `apply` fills `f` in for you.

### rep-01 hint 3

`lab_access` starts with `intro hb`, then `apply h2`.

### rep-01 hint 4

The protected solution is `solutions/drills/reps/01-intro-exact-apply/BadgeDoors.lean`.

### rep-02 hint 1

Each hypothesis packs several facts; take them all out in one step and keep the ones the goal needs.

### rep-02 hint 2

`∧` and `∃` unpack with `⟨a, b⟩`, `∨` with `a | b`; nest them as the hypothesis nests (lessons 05-02 and 06-03).

### rep-02 hint 3

`split_service` starts with `rcases h with ⟨ht, ha | hr⟩`.

### rep-02 hint 4

The protected solution is `solutions/drills/reps/02-rcases-patterns/ShippingLabels.lean`.

### rep-03 hint 1

Each theorem uses an `∃` and proves an `∃`. Find the witness in the hypothesis, then decide which value the goal's `∃` needs.

### rep-03 hint 2

`obtain ⟨x, hx⟩ := h` opens an `∃` in a hypothesis; `exists t` or `refine ⟨t, ?_⟩` gives one for the goal (lesson 06-04).

### rep-03 hint 3

`two_hops` starts with `obtain ⟨a, ha, b, hb⟩ := h`, then `refine ⟨a, b, ?_, ?_⟩`.

### rep-03 hint 4

The protected solution is `solutions/drills/reps/03-obtain-exists-refine/DeskBookings.lean`.

### rep-04 hint 1

Write each chain as you would on paper, one line per step, and give each step its reason.

### rep-04 hint 2

`calc a = b := reason` then `_ = c := reason` (lesson 07-05). A link `≤` after a link `<` gives `<`. With `omega` switched off, a reason is a hypothesis, `by rw [h]`, or `by rfl` for arithmetic on numerals.

### rep-04 hint 3

`cm_of_km` starts with `calc m * 100 = km * 1000 * 100 := by rw [hm]`.

### rep-04 hint 4

The protected solution is `solutions/drills/reps/04-calc-chains/UnitChains.lean`.

### rep-05 hint 1

In each theorem, a hypothesis matches the goal after one substitution. Find what to replace, and on which side of which equation it sits.

### rep-05 hint 2

`rw [← h]` rewrites right to left; `rw [h] at h'` rewrites a hypothesis (lessons 07-02 and 07-03).

### rep-05 hint 3

`tag_from_cost` is `rw [← hp]` then `exact ht`.

### rep-05 hint 4

The protected solution is `solutions/drills/reps/05-rw-backward-and-at/PriceTags.lean`.

### rep-06 hint 1

`tally_eq` must hold for every starting amount, because the recursive call starts from a different one.

### rep-06 hint 2

The goal is an equation about a recursive function on lists: `induction ts generalizing acc` (lesson 08-04). In the `cons` case the hypothesis is about every `acc`, so it can be used at `acc + t`.

### rep-06 hint 3

The `cons` case: `show tally (acc + t) rest = acc + (t + total rest)`, then `rw [ih]`.

### rep-06 hint 4

The protected solution is `solutions/drills/reps/06-induction-generalizing/TipJar.lean`.

### rep-07 hint 1

Both goals are true after removing an empty list and the list operations that do not change a length or a sum.

### rep-07 hint 2

`simp?` prints the `simp only [...]` call it used (lesson 10-01); paste it and delete `simp?`.

### rep-07 hint 3

`lines_after_discount`'s list names a lemma about appending `[]` and one about the length of `List.map`.

### rep-07 hint 4

The protected solution is `solutions/drills/reps/07-simp-only-from-simp/CartLines.lean`.

### rep-08 hint 1

For each goal ask: does it still have variables after the hypotheses? Does it multiply two unknowns?

### rep-08 hint 2

`omega`: linear arithmetic with variables. `decide`: a claim with no free variables that Lean can compute, including a bounded `∀ n < 12` (lesson 10-02).

### rep-08 hint 3

`no_square_two` multiplies `n` by itself: that rules out `omega`.

### rep-08 hint 4

The protected solution is `solutions/drills/reps/08-omega-or-decide/ClockTriage.lean`.

### rep-09 hint 1

The height goes down at every cut: the next board is `h` by `w % h`, and a remainder is smaller than the divisor. Lean needs to be told what goes down, and shown that it does.

### rep-09 hint 2

`termination_by h` names the measure. `decreasing_by` then shows the goal `w % h < h`, with `¬h = 0` in context under no name you can type. `Nat.mod_lt` proves `x % y < y` from `0 < y` (lesson 09-03).

### rep-09 hint 3

`decreasing_by exact Nat.mod_lt _ (by omega)`: `omega` turns the unnamed `¬h = 0` into `0 < h`.

### rep-09 hint 4

The protected solution is `solutions/drills/reps/09-termination-by/SquareCuts.lean`.

### rep-10 hint 1

`Paired n` was built by one of two rules. Ask which rule could have built `Paired 1`, and which built `Paired (n + 2)`.

### rep-10 hint 2

`cases h` gives one goal per rule that fits; `induction h` adds a hypothesis for the rule's premise (lesson 08-06).

### rep-10 hint 3

`not_paired_one` is `intro h` then `cases h`.

### rep-10 hint 4

The protected solution is `solutions/drills/reps/10-cases-on-a-predicate/PairedTickets.lean`.

### rep-11 hint 1

Each statement is a fact about one library operation: `List.replicate`, `List.reverse`, `min`.

### rep-11 hint 2

Names follow the operation and what is said about it: `List.length_replicate` is about the length of `List.replicate`. Check a guess with `#check` (lesson 11-03).

### rep-11 hint 3

`replay_twice` is `List.reverse_reverse log`.

### rep-11 hint 4

The protected solution is `solutions/drills/reps/11-find-the-library-lemma/BufferFacts.lean`.

### rep-12 hint 1

Your file must fail the way the teammate's does, and hold nothing that failure does not need.

### rep-12 hint 2

Read the goal just before `omega` in `enter_fits`: its hypotheses mention `free g`, and `omega` treats `free g` as an unknown it knows nothing about.

### rep-12 hint 3

`free` is `g.spaces - g.taken`; the example's hypothesis is `h : n ≤ free g`.

### rep-12 hint 4

The protected solution is `solutions/drills/reps/12-make-it-minimal/GarageMwe.lean`.

### rep-16 hint 1

The claim is false; you want two readings that show it, and Lean to check the arithmetic.

### rep-16 hint 2

`bv_decide` reports a counterexample to a false claim about fixed-width numbers (lesson 23-02); `decide` then checks the pinned claim with the standard axioms.

### rep-16 hint 3

The proof has the shape `exact ⟨a-value, b-value, by decide⟩`.

### rep-16 hint 4

The protected solution is `solutions/drills/reps/16-bv-decide-finds-the-bug/SensorPercent.lean`.

### rep-17 hint 1

Both proofs need a row in front of `r`, a `Fin (n + 1)` whose number is one less. Building it needs a proof that the number is below `n + 1`, and that proof comes from `r` itself.

### rep-17 hint 2

`cases hr : r.val with | zero => … | succ k => …` keeps `hr : r.val = k + 1` (lesson 40-02); `have hb := r.isLt` puts the bound in context, and `omega` combines the two.

### rep-17 hint 3

In the `succ k` case, `exact ⟨⟨k, by omega⟩, rfl⟩`. In `behind_has_ahead`'s `zero` case, `unfold rowName at h`, `rw [hr] at h`, and `h` is `"front" = "behind"`, which `decide` refutes.

### rep-17 hint 4

The protected solution is `solutions/drills/reps/17-cases-with-an-equation/SeatRows.lean`.

### rep-18 hint 1

Both proofs do the same two things: split the `∧`, then solve each half with arithmetic.

### rep-18 hint 2

`macro "name" : tactic => `(tactic| …)` names a tactic (lesson 43-03); inside, `t1 <;> t2` runs `t2` on every goal `t1` leaves.

### rep-18 hint 3

The macro's body is `(constructor <;> omega)`.

### rep-18 hint 4

The protected solution is `solutions/drills/reps/18-write-a-macro/RangeChecks.lean`.
