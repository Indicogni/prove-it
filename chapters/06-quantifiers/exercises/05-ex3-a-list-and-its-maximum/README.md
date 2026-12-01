---
id: 06-05-ex3
tier: stretch
minutes: 20
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A list and its maximum

This is the chapter's Stretch, off the clock. The claim: **every list of natural numbers is empty or has a maximum.** Before you open the Lean file, state it yourself.

**Step 1, state it.** In `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` if it is missing), under 06-05, write the claim twice: once as a sentence of your own, and once in logic with every `∀`, `∃`, `∨` and `→` written out. Decide what "has a maximum" means: a member of the list that is at least as big as every member. Mark where the order of your quantifiers matters.

**Step 2, compare.** The locked statement in the file is:

```lean
theorem empty_or_max : ∀ xs : List Nat, xs = [] ∨ ∃ m ∈ xs, ∀ x ∈ xs, x ≤ m := by
```

Read `∃ m ∈ xs, …` as "some `m` in `xs` with …" and `∀ x ∈ xs, …` as "every `x` in `xs` has …". If your version swapped `∃ m` and `∀ x`, or left out `m ∈ xs`, write down what your version says instead. (Without `m ∈ xs`, could a number outside the list count as the maximum?)

**Step 3, the toolkit.** The library already computes a largest member: `List.max?` returns `some m` for a non-empty list and `none` for the empty one (lesson 06-05). Three facts connect its answer to the statement. Each card below is Lean's own output, locked in by `#guard_msgs` in `demos/PrintQuantifiers.lean`. Two things to know before you read them. First, the arguments in square brackets, such as `[Max α]`, are facts about the order on the element type; Lean finds them for `Nat` without your help, so read past them. Second, `.{u_1}` and `Type u_1` say only that the element type may be any type.

The first fact, in plain words: every `Option` value is `none`, or it is `some x` for some `x`.

```lean
/-- info: Option.eq_none_or_eq_some.{u_1} {α : Type u_1} (a : Option α) : a = none ∨ ∃ x, a = some x -/
#guard_msgs in
#check Option.eq_none_or_eq_some
```

The second, in plain words: `max?` returns `none` exactly when the list is empty.

```lean
/-- info: List.max?_eq_none_iff.{u_1} {α : Type u_1} {xs : List α} [Max α] : xs.max? = none ↔ xs = [] -/
#guard_msgs in
#check List.max?_eq_none_iff
```

The third, in plain words: `max?` returns `some a` exactly when `a` is a member and every member `b` is at most `a`.

```lean
/--
info: List.max?_eq_some_iff.{u_1} {α : Type u_1} {a : α} [Max α] [LE α] {xs : List α} [Std.IsLinearOrder α]
  [Std.LawfulOrderMax α] : xs.max? = some a ↔ a ∈ xs ∧ ∀ (b : α), b ∈ xs → b ≤ a
-/
#guard_msgs in
#check List.max?_eq_some_iff
```

**Step 4, prove it.** After `intro xs`, the first fact applied to `xs.max?` is an "or" whose right side is a box. Split it and open the box in one pattern, as in lessons 05-02 and 06-03: `rcases … with h | ⟨m, h⟩`. In each case `h` says what `xs.max?` equals. Read `h` through one of the other two facts with `.mp` (lesson 05-04), and choose the side of the goal's `∨` that the fact proves.

**Step 5, check the cost.** When it passes, run `./prove axioms chapters/06-quantifiers/exercises/05-ex3-a-list-and-its-maximum/ListMaximum.lean` and compare the list with the axioms of your other proofs in this chapter. Which step brought them in?

File: `chapters/06-quantifiers/exercises/05-ex3-a-list-and-its-maximum/ListMaximum.lean`. Edit only the GAP region.

Done when: `./prove check 06-05-ex3` prints "goal met: pass".
