---
id: 32-02
title: Set algebra by element chasing
minutes: 43
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [aesop, tauto]
constructs: [∩, ∪, \, ᶜ, ∅, Set.univ, Set.mem_inter_iff, Set.mem_union, Set.mem_compl_iff, Set.mem_sdiff, Set.mem_univ, Set.notMem_empty]
requires: []
lens: both
lab: truth-table
lab_model: 32-sets-and-functions/set-laws
figures: [I100]
recall: [32-01-a, 05-02-a, 05-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a set is in Lean ({{lesson 32-01}}), what splitting a proof of an "or" leaves you with ({{lesson 05-02}}), and what `¬p` means ({{lesson 05-03}}). Before you start, look again at the senior accounts in {{lesson 32-01}}: `have h : 65 ≤ a.age := ha` was accepted, and `omega` with nothing restated found nothing to work with.

## COMMIT

This lesson combines sets. Two operations first, so that you can read the prompts. `s ∩ t` is read "s intersection t" and typed `\inter`: the elements in both sets. `s ∪ t` is read "s union t" and typed `\union`: the elements in either set. In {{lesson 32-01}}, {{tactic ext}} turned an equation of sets into a statement about one element `x`.

The new tactic is {{tactic tauto}}. It proves any goal whose written connectives make it a tautology: `p ∧ q → q ∧ p`, `p ∨ ¬p`, and every other formula that the truth tables of {{lesson 05-05}} mark true in every row.

```commit
id: a
kind: choice
prompt: `tauto` proves any goal that follows by propositional logic. On `s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u)` you run `ext x`, then `tauto`. What happens?
choice: y | It succeeds: `tauto` reads `x ∈ s ∩ t` as `x ∈ s ∧ x ∈ t`, as `exact` does. | misc=tauto-sees-through
choice: z | It succeeds: `ext x` turns each `∩` and `∪` into `∧` and `∨` for it. | misc=ext-unfolds-membership
choice: x | It fails: to `tauto`, `x ∈ s ∩ (t ∪ u)` is one statement, not an `∧`. | correct
choice: w | It fails: the law needs a classical step, and `tauto` takes none. | misc=tauto-avoids-classical
feedback: x | Right. `tauto` works on the connectives it can see in the written goal. Membership in `s ∩ (t ∪ u)` is an `∧` and an `∨` only after a lemma rewrites it into one; REASON shows that lemma and the line that applies it.
feedback: y | On paper you read `x ∈ s ∩ t` as "x is in s and x is in t" without noticing, and `exact` does the same when it checks a term. `tauto` does not unfold the definition of `∩`: it sees one statement about `x` with no connective in it, and an "iff" between two such statements is not a tautology it can find.
feedback: z | `ext x` compares the two sets at `x` and leaves memberships, as in {{lesson 32-01}}: the goal is `x ∈ s ∩ (t ∪ u) ↔ x ∈ s ∩ t ∪ s ∩ u`. Turning each membership into connectives takes a step of its own.
feedback: w | `tauto` reasons classically when it needs to: its proofs can rest on `Classical.choice`, as this lesson's axiom lists show. Its failure here has another cause: it never sees a connective to work on.
```

```commit
id: b
kind: number
prompt: Read `∩` on membership as "and", `∪` as "or". One direction of the law has the goal `x ∈ s ∩ t ∪ s ∩ u → x ∈ s ∩ (t ∪ u)` (Lean drops the brackets around each `∩`). You type `rintro (⟨hs, ht⟩ | ⟨hs, hu⟩)`. How many goals are open after that line?
answer: {{fact 32-sets-and-functions/examples/DistribByHand#d6 goals_after}}
band: exact | Right: one goal per side of the "or". The pattern takes each side apart into its two halves as it splits.
band: low | Too few. `rintro` with `|` in its pattern splits the hypothesis; it never closes the goal by itself. | misc=or-holds-both
band: high | Too many. A split makes one goal per way the hypothesis could have been built, not one per name in the pattern. | misc=facts-are-goals
band: other | If you said one, you expected a single goal holding both sides of the "or"; a proof of an "or" holds one side, so the split makes a goal for each. If you said three, you kept the goal you started with beside the new ones; the split replaces it. If you said four, you counted a goal per name: the names inside `⟨hs, ht⟩` are hypotheses of the same goal. | misc=or-holds-both
```

## LAB

:::lab truth-table model=32-sets-and-functions/set-laws caption="What you're looking at: six statements about sets, each read on one point x with columns x ∈ s, x ∈ t and x ∈ u; computed in your browser, each verdict re-checked in Lean by decide on Booleans."
Read each formula as a sentence about one point `x`: `s` stands for "x is in s", `∧` for intersection, `∨` for union and `¬` for complement. Before you open a table, predict whether the formula holds in every row. Exactly one fails somewhere: find its row, and say which point `x` breaks the law it claims. Keep the last formula for REASON.
:::

:::reveal a
It fails. After `ext x` the goal is {{goals 32-sets-and-functions/demos/TautoNeedsUnfolding@t1}}, and `tauto` reports that it failed on that very goal. One more line, `simp only [Set.mem_inter_iff, Set.mem_union]`, rewrites each membership into connectives, and then `tauto` closes the goal. REASON starts from Lean's two messages.
:::

:::reveal b
{{fact 32-sets-and-functions/examples/DistribByHand#d6 goals_after}} goals, one per side of the "or". In the first, `x ∈ s ∩ t` has become the pair `hs : x ∈ s` and `ht : x ∈ t`; in the second, `hs` and `hu : x ∈ u`. REASON shows the states in the distributive law.
:::

## REASON

### Every operation is a connective

Here is `tauto` on the law as stated:

```lean
/--
error: Tactic `tauto` failed

α : Type u_1
s t u : Set α
⊢ s ∩ (t ∪ u) = s ∩ t ∪ s ∩ u
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  tauto
```

:::fold Write something before opening: after ext x, the goal is x ∈ s ∩ (t ∪ u) ↔ x ∈ s ∩ t ∪ s ∩ u. Which connectives does tauto see in it?
One: the "iff" in the middle. Each side is a single membership, with no `∧`, `∨` or `¬` written in it, and `tauto` fails again on that goal:

```lean
/--
error: Tactic `tauto` failed

α : Type u_1
s t u : Set α
x : α
⊢ x ∈ s ∩ (t ∪ u) ↔ x ∈ s ∩ t ∪ s ∩ u
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x
  tauto
```
:::

If you picked "it succeeds: `tauto` reads `x ∈ s ∩ t` as `x ∈ s ∧ x ∈ t`", you read the membership the way a person does. That reading is right. It is also a step: Lean stores `s ∩ t` as a set, and the "and" sits inside its definition:

```lean
/--
info: protected def Set.inter.{u} : {α : Type u} → Set α → Set α → Set α :=
fun {α} s₁ s₂ => {a | a ∈ s₁ ∧ a ∈ s₂}
-/
#guard_msgs in
#print Set.inter
```

Intersection is a set-builder `{a | …}` ({{lesson 32-01}}) whose predicate is a connective applied to memberships, and so is every other operation. The membership lemmas say the same thing as equivalences you can rewrite with, one per operation, and the dictionary collects them. {{name Set.univ}} holds every element of the type, and `∅`, read "the empty set" and typed `\empty`, holds none.

| Lean | Read | Typed | `x ∈ …` is | Lemma |
|---|---|---|---|---|
| `s ∩ t` | s intersection t | `\inter` | `x ∈ s ∧ x ∈ t` | `Set.mem_inter_iff` |
| `s ∪ t` | s union t | `\union` | `x ∈ s ∨ x ∈ t` | `Set.mem_union` |
| `sᶜ` | the complement of s | | `¬x ∈ s` | `Set.mem_compl_iff` |
| `s \ t` | s minus t | | `x ∈ s ∧ ¬x ∈ t` | `Set.mem_sdiff` |
| `Set.univ` | every element of the type | | `True` | `Set.mem_univ` |
| `∅` | the empty set | `\empty` | `False` | `Set.notMem_empty` |
| `s ⊆ t` | s is a subset of t | `\subseteq` | for every `x`, `x ∈ s → x ∈ t` | |
| `s = t` | s equals t | | for every `x`, `x ∈ s ↔ x ∈ t` | `Set.ext` |

Lean prints `¬a ∈ s` where you might write `a ∉ s`: the two are the same statement. So every law of set algebra is a law of logic in disguise, and you take the disguise off one element at a time.

Sources for this section: `demos/TautoNeedsUnfolding.lean`, and the definitions and lemma cards in `demos/SetOperations.lean`, `demos/UnivAndEmpty.lean` and `demos/OldSetNames.lean`.

### What sees through a membership, and what does not

{{lesson 32-01}} gave one rule: checking a term and taking a hypothesis apart see through a membership; tactics that search the written form, such as `tauto`, do not. Here is the rule on one goal (`demos/ExactVersusTauto.lean`). A point of `s ∩ t` is a point of `t ∩ s`; the term `⟨h.2, h.1⟩` is checked against the goal and accepted:

```lean
/-- A term checked against the goal: Lean unfolds both memberships while it checks. -/
theorem swap_by_term (h : x ∈ s ∩ t) : x ∈ t ∩ s := ⟨h.2, h.1⟩
```

`tauto` on the same goal fails:

```lean
/--
error: Tactic `tauto` failed

α : Type u_1
s t : Set α
x : α
h : x ∈ s ∩ t
⊢ x ∈ t ∩ s
-/
#guard_msgs in
example (h : x ∈ s ∩ t) : x ∈ t ∩ s := by
  tauto
```

To `tauto`, `x ∈ s ∩ t` is an **atom**: a statement it treats as one letter, like `p` in a truth table, with nothing inside to take apart. `simp only` with the membership lemmas rewrites each atom into connectives between smaller atoms, `x ∈ s` and `x ∈ t`, and then `tauto` has something to work on. That is the line its failure on the law was missing:

:::state 32-sets-and-functions/demos/TautoNeedsUnfolding@t2 after

### Chasing one element

An **element chase** proves a statement about sets by taking one arbitrary element and following it: which memberships does it have, and what do they give? Patterns and anonymous constructors see through membership, so the chase needs no rewriting. The same moves, once on a law of mathematics and once on the share policy.

:::two-handed math name="the distributive law"
Intersection distributes over union, as multiplication distributes over addition.

```lean
theorem inter_union_by_hand {α : Type*} (s t u : Set α) :
    s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x -- @at d1 -- @safe
  constructor -- @at d2 -- @safe
  · rintro ⟨hs, ht | hu⟩ -- @at d3 -- @safe
    · left -- @at d4 -- @choice
      exact ⟨hs, ht⟩ -- @at d9 -- @safe
    · right -- @at d5 -- @choice
      exact ⟨hs, hu⟩ -- @at d10 -- @safe
  · rintro (⟨hs, ht⟩ | ⟨hs, hu⟩) -- @at d6 -- @safe
    · exact ⟨hs, Or.inl ht⟩ -- @at d7 -- @safe
    · exact ⟨hs, Or.inr hu⟩ -- @at d8 -- @safe
```

`ext x` turns the equation into an "iff" about one `x`, and `constructor` splits the "iff" into its two arrows ({{lesson 05-04}}). Left to right, the pattern `⟨hs, ht | hu⟩` takes `x ∈ s ∩ (t ∪ u)` apart: an "and" whose second half is an "or", so one goal per side of the "or". In each goal, `left` or `right` picks a side of the right-hand union and `⟨_, _⟩` builds it. Right to left, the "or" is on the outside, so the pattern splits first and takes each side apart after; there `exact ⟨hs, Or.inl ht⟩` picks the side and proves it in one term.
:::

:::two-handed code name="the active editor"
In the share policy, `owners`, `editors` and `suspended` are now sets of users. An editor who is not suspended belongs to the owners and editors, minus the suspended users.

```lean
theorem active_editor_can_edit {User : Type*} (owners editors suspended : Set User) :
    editors ∩ suspendedᶜ ⊆ (owners ∪ editors) \ suspended := by
  rintro u ⟨he, hns⟩ -- @at a1 -- @safe
  exact ⟨Or.inr he, hns⟩ -- @at a2
```

`⊆` is a "for every user, if … then …", so `rintro u` takes the user and the pattern takes the hypothesis apart. The goal `u ∈ (owners ∪ editors) \ suspended` is an "and": `Or.inr he` builds its first half, the union, from the editors' side. For the second half, `hns` fits as it is.
:::

As in {{lesson 05-02}}, the badges mark kinds of move. `left` on a union goal is a CHOICE: on a point that is only in the right-hand set it leaves a goal no tactic can finish. In the distributive law the hypothesis in front of you says which side holds, so each `left` and `right` is a CHOICE that is harmless here. `exact Or.inl …` with a complete proof is SAFE: a wrong side fails on that very line. So are `rintro` on a hypothesis and `exact` with a whole term, as in the active editor. Here is the distributive law after the first `rintro`, one goal per side of the "or", each holding two halves of a membership:

:::state 32-sets-and-functions/examples/DistribByHand@d3 after

In the active editor, `hns` says `u ∈ suspendedᶜ`, and the goal's second half needs `¬u ∈ suspended`. By the definition of `ᶜ` they are the same statement, so `hns` fits with no rewriting. The moves, collected:

| To prove | Move |
|---|---|
| `A ⊆ B` | `intro x hx`, or `rintro x <pattern>` to take `hx` apart at once |
| `A = B` | `ext x`, then `constructor`: two chases, one per direction |
| `A = ∅` | `ext x`, `constructor`; one direction ends in `False`, since the goal `x ∈ ∅` is `False` by definition |
| use `x ∈ s ∩ t` or `x ∈ s \ t` | pattern `⟨hs, ht⟩`: the two halves |
| use `x ∈ s ∪ t` | pattern `(hs \| ht)`: one goal per side |
| use `x ∈ sᶜ` | it is a function: apply it to a proof of `x ∈ s` to get `False` |
| use `x ∈ ∅` | it is `False`, which has no cases: `rintro ⟨⟩` while it is the left side of the goal's arrow, `cases h` once it is a hypothesis `h` |
| build `x ∈ s ∩ t` or `x ∈ s \ t` | `⟨_, _⟩` |
| build `x ∈ s ∪ t` | `left` or `right`: a CHOICE; `exact Or.inl h` or `exact Or.inr h` with a complete proof: SAFE |
| build `x ∈ sᶜ` | `fun h => …`, a proof of `False` from `h : x ∈ s` |

:::figure I100 caption="What you're looking at: three sets with the law's region hatched, beside the chase in both directions: assume one side for an arbitrary x, take it apart, and build the other side in each case." misread="Venn diagrams are proofs"

A full Venn diagram of three sets is a truth table drawn in the plane, one region per row: a good way to guess a law, not a Lean proof. Circles cannot draw every region of four or more sets, and images under a map have no region at all. The chase works for any number of sets, because it never says what the sets are: it follows what the hypotheses say about `x`.

### Automation as a first try, and what it did

`tauto` works on the connectives it can see, and on nothing inside them. After `simp only` with the membership lemmas, the goal was a formula like the lab's, and `tauto` closed it. The recipe:

```lean
/-- Intersection distributes over union. -/
theorem inter_union_distrib : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  ext x -- @at t1
  simp only [Set.mem_inter_iff, Set.mem_union] -- @at t2
  tauto -- @at t3
```

`ext x` reaches one element, `simp only […]` takes off the disguise, and `tauto` does the logic. The same mistake on the share policy, as a teammate wrote it:

:::read-the-error 32-sets-and-functions/demos/TautoAfterExt
- Lean underlines `tauto`, on line {{fact 32-sets-and-functions/demos/TautoAfterExt first_error_line}}: `ext u` worked, and the tactic after it failed.
- Under ``Tactic `tauto` failed`` it prints the goal it was given: memberships in `\` and `∪`, and no `∧`, `∨` or `¬` anywhere.
- The real cause is the missing line between the two: nothing turned membership into connectives.
- The fix: `simp only [Set.mem_sdiff, Set.mem_union]` before `tauto`. The read-the-state item of this lesson asks you to make it.
:::

{{tactic aesop}} goes further. It searches: it unfolds, rewrites with the library's simplification lemmas, splits cases and tries again, until the goal closes or the search runs out. On the distributive law it needs one word:

```lean
/-- The distributive law, by `aesop`. -/
theorem inter_union_by_aesop {α : Type*} (s t u : Set α) :
    s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  aesop
```

:::deeper
`aesop?` closes the same goal and prints the script it found (read-only here: the `?` form is not on the course's tactic list):

```lean
/--
info: Try this:

  [apply]     ext x : 1
    simp_all only [Set.mem_inter_iff, Set.mem_union]
    apply Iff.intro
    · intro a
      simp_all only [true_and]
    · intro a
      cases a with
      | inl h => simp_all only [true_or, and_self]
      | inr h_1 => simp_all only [or_true, and_self]
-/
#guard_msgs in
example : s ∩ (t ∪ u) = (s ∩ t) ∪ (s ∩ u) := by
  aesop?
```

Read it as the hand chase, found by search: `ext x`, the same two membership lemmas, the two directions of the "iff", and in the second direction a split on the "or". The search wrote nothing you could not have written; it saved the writing.
:::

Both tactics are good **first tries**: the same goal always gives the same result, so you can try them first and rely on a success. A success shows that the law holds; it does not tell you why, or which case was the hard one. When they fail, you fall back to the chase. They also differ in what they used. The axioms of the hand chase are {{fact 32-sets-and-functions/examples/DistribByHand axioms}}, those of the `aesop` proof are {{fact 32-sets-and-functions/examples/LawByAesop axioms}}, and those of the `tauto` recipe are {{fact 32-sets-and-functions/demos/TautoNeedsUnfolding axioms}}: `tauto` reasons classically ({{lesson 05-06}}) even where it does not have to.

Why do `tauto` and the lab agree? After the rewrite, each law is a formula in the atoms `x ∈ s`, `x ∈ t` and `x ∈ u`, and a law holds for every `x` exactly when that formula is true for every choice of those atoms. A formula that is true in every row of its table is a classical tautology: a proof of it exists that may use excluded middle, and `tauto` finds one. The table cannot tell whether a proof without excluded middle exists ({{lesson 05-06}}). The lab's last formula is the law `s \ (t ∩ u) ⊆ (s \ t) ∪ (s \ u)`, true in every row. Read on one point, it is the de Morgan law `¬(p ∧ q) → ¬p ∨ ¬q`, the classical corner of {{lesson 05-06}}'s square: it has no proof without a classical principle, because the "or" must pick a side and `¬(p ∧ q)` does not say which fails. The proof in `demos/DiffInterSub.lean` splits on `x ∈ t` with `by_cases`, and its axioms are {{fact 32-sets-and-functions/demos/DiffInterSub axioms}}. The lab's one false formula, "take `t` away and add it back", fails for any `x` in `t` but not in `s`.

Sources for this section: `demos/TautoNeedsUnfolding.lean`, `demos/TautoAfterExt.lean`, `examples/LawByAesop.lean`, `demos/AesopScript.lean` and `demos/DiffInterSub.lean`.

:::paper
The distributive law, as you would write it. Let x be any element. Suppose x ∈ s ∩ (t ∪ u). Then x ∈ s, and x ∈ t or x ∈ u. If x ∈ t, then x ∈ s ∩ t; if x ∈ u, then x ∈ s ∩ u; either way x ∈ (s ∩ t) ∪ (s ∩ u). Conversely, suppose x ∈ (s ∩ t) ∪ (s ∩ u). In the first case x ∈ s and x ∈ t, so x ∈ t ∪ u; in the second, x ∈ s and x ∈ u, so again x ∈ t ∪ u; in both, x ∈ s ∩ (t ∪ u). The two sets have the same elements, so they are equal.
:::

:::not-proved
`inter_union_by_hand` holds for sets of any type, from Mathlib's definitions of `∩` and `∪`. It says nothing about `Finset`, the stored finite sets of chapter 34, and nothing about computing membership: no program here decides whether a user is an editor. `active_editor_can_edit` trusts that the three sets describe the real policy. Axioms of the distributive law: {{fact 32-sets-and-functions/examples/DistribByHand axioms}}, from `ext`; the active editor's: {{fact 32-sets-and-functions/examples/ActiveEditor axioms}}.
:::

:::from-code
Permission groups are sets of users, and a set law is a refactoring rule for permission expressions: rewriting `(owners ∪ editors) \ suspended` into `(owners \ suspended) ∪ (editors \ suspended)` keeps the same users for every possible membership, not only for the users your tests created.
:::

:::from-math
Mathlib states many of these laws once, for every Boolean algebra (a lattice with a least and a greatest element, a complement, and the distributive law), and shows that the sets of any type form one (`demos/UnivAndEmpty.lean`):

```lean
/-- info: Set.instBooleanAlgebra -/
#guard_msgs in
#synth BooleanAlgebra (Set ℕ)
```

So `∩` is the meet, `∪` the join, `ᶜ` the complement and `∅` and `Set.univ` the bottom and top elements, and a law proved for Boolean algebras applies to sets with no extra proof.
:::

## IN YOUR EDITOR

Open `math/chapters/32-sets-and-functions/examples/DistribByHand.lean` and put the cursor at the end of the first `rintro` line, line {{fact 32-sets-and-functions/examples/DistribByHand#d3 line}}. The Infoview shows the two cases:

:::state 32-sets-and-functions/examples/DistribByHand@d3 after

Move the cursor to the end of the `constructor` line and compare: one goal per arrow of the "iff", each with its membership still in one piece. Then check this lesson's exercises from the repository root:

```sh
./prove check 32-02
```

To check the worked file on its own, run `./prove check math/chapters/32-sets-and-functions/examples/DistribByHand.lean`. You should see:

:::expected 32-sets-and-functions/examples/DistribByHand

## PRACTICE

**Warm-up** (`32-02-ex1`): a worked inclusion about `∩` is supplied; adapt its pattern to a union and to a difference. Automation is turned off.

**Core** (`32-02-ex2`): two equations of sets with blank proofs, a law (`s` minus a union) and a share-policy fact (nobody is both an active editor and suspended). `tauto` is allowed after the lesson's step; `aesop` is not.

**Read the proof state** (`32-02-st`, off the clock): a teammate's `ext u` followed by `tauto` fails on the share policy. Name the line after which the goal stopped being an equation of sets, name the lemma that was missing, and prove the statement.

:::exercises

## EXPLAIN IT

Open `math/chapters/32-sets-and-functions/NOTES.md` (run `./prove notes 32` first if it does not exist yet) and answer the three prompts under 32-02, about the Core exercise `32-02-ex2`.

Compare your answers with "32-02 check your explanation" in `math/chapters/32-sets-and-functions/HINTS.md`.

## CARDS

```card
id: 32-02-a
q: Which connective does each of `∩`, `∪`, `ᶜ` and `\` become under membership?
a: `∧`, `∨`, `¬`, and `∧ ¬` (in the first set and not in the second); `Set.mem_inter_iff`, `Set.mem_union`, `Set.mem_compl_iff` and `Set.mem_sdiff` name them.
```

```card
id: 32-02-b
q: `tauto` fails right after `ext x` on an equation of sets. Why, and what line goes before it?
a: It works on the connectives it can see and treats `x ∈ s ∩ t` as one atom; `simp only [the membership lemmas]` turns each `∈` into connectives first.
```
