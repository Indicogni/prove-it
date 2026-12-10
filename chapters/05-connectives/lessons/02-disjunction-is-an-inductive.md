---
id: 05-02
title: Disjunction is an inductive with two constructors
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [cases (data-and-non-indexed-hypothesis), rcases, left, right]
constructs: [∨, Or.inl, Or.inr]
requires: []
lens: both
lab: proof-theater
lab_model: 05-connectives/examples/OrSwap
figures: [I12, I21, I165]
recall: [05-01-a, 04-02-b, 03-04-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 05-01}} on what a proof of an implication gives you, one from 04-02 on goals and the focus dot, and one from 03-04 on proof patterns. Rate each one honestly. This lesson leans on all three.

## COMMIT

The chapter opened with two theorems of the same shape. In {{lesson 05-01}} you proved the first one, `and_swap`: take the pair apart, then build a new pair with the halves swapped. Written as a term, the whole proof was `fun h => ⟨h.2, h.1⟩`. The second theorem swaps the sides of an "or" instead of an "and". The symbol `∨` is read "or", and you type it as `\or`.

```commit
id: a
kind: choice
prompt: Someone proves the or-swap, `p ∨ q → q ∨ p`, by reusing the idea of `and_swap`: `intro h`, then `exact ⟨h.2, h.1⟩`. What does Lean do?
choice: y | Refuses it: an "or" is not a pair, so `⟨…⟩` cannot build one. | correct
choice: x | Accepts it: an "or" also holds two parts, one per side. | misc=or-holds-both
choice: z | Accepts it with a warning, since the idea is half right. | misc=lean-warns-half-right
feedback: x | An "and" holds two proofs, one per side. An "or" promises less: it holds one proof, of one side, built in one of two ways. There is nothing for `h.2` to take out, and nothing for a pair to fill.
feedback: y | Right. `⟨…⟩` builds a value with the only way there is to build it. `q ∨ p` can be built in two ways, so Lean asks you to say which.
feedback: z | Lean gives no partial credit for a proof. A file either checks or it does not, and the reveal shows an error. Even a file Lean accepts proves only the statement written; it does not make a half-right idea right.
```

```commit
id: b
kind: choice
prompt: The proof of `or_swap` in the lab has six steps: `intro h`, `rcases h with hp | hq`, then `right` and `exact hp` in one case, `left` and `exact hq` in the other. Which of them are CHOICE moves, able to lose a provable goal in some state?
choice: x | All six: any tactic can send a proof the wrong way. | misc=M22
choice: z | `rcases` too: splitting `h` forgets which side was true. | misc=split-loses-info
choice: y | Only `right` and `left`: they pick a side of the goal. | correct
feedback: x | Most moves cannot go wrong in any state. `intro` moves a premise into the context and `exact` either closes the goal or fails on the spot. Only a few moves commit you to something.
feedback: y | Right. The lab marks them with diamonds. The other four are SAFE, circles.
feedback: z | The split forgets nothing you could have used. You cannot look inside `h` to see which side built it, so a proof that uses `h` has to handle both sides anyway; `rcases` hands you exactly those two cases.
```

## LAB

:::lab proof-theater model=05-connectives/examples/OrSwap caption="What you're looking at: or_swap step by step, with SAFE and CHOICE badges and Lean's goals at each step. Step with Next and Previous (or the arrow keys)."
Before each step, say how many goals you expect after it, or turn on predict mode to commit first. Watch the badges as you go: which steps are marked SAFE, and which CHOICE?
:::

:::reveal a
Lean refuses. Here is what `./prove check` prints for the demo file `demos/OrLikeAnd.lean`, generated in the Lean version this course uses:

{{output 05-connectives/demos/OrLikeAnd}}

A *constructor* is one way to build a value of a type. The angle brackets `⟨ ⟩` (typed `\<` and `\>`) mean "build this with the type's only constructor, and here are its fields". In {{lesson 05-01}} that worked, because a conjunction has exactly one constructor. A disjunction has two, so "the only constructor" names nothing, and Lean stops at the brackets. REASON shows the two constructors.
:::

:::reveal b
Only `right` and `left` carry the diamond. `intro h`, `rcases h with hp | hq` and both `exact` lines are SAFE. Here is the state before and after the `rcases` line, generated from the file: {{fact 05-connectives/examples/OrSwap#s2 goals_after}} goals, tagged `inl` and `inr`, one for each way a proof of `p ∨ q` can be built, and both still ask for `q ∨ p`.
:::

:::state 05-connectives/examples/OrSwap@s2 both

:::misconception M22 src=chapters/05-connectives/demos/DeadEnd.lean
Count the badges in the lab: four circles and two diamonds. Most of a proof is moves that cannot go wrong in any state; the thinking goes into a few choices, and REASON shows what a wrong choice costs.
:::

## REASON

If you picked "an or also holds two parts", you read `p ∨ q` as `p ∧ q`. An "or" promises less: a proof of `p ∨ q` is built from one proof, of one side. Splitting it therefore gives you one goal per side, never one goal with both.

### What Lean says an "or" is

Ask Lean. The demo file `demos/PrintConnectives.lean` locks in what `#print Or` shows:

```lean
/--
info: inductive Or : Prop → Prop → Prop
number of parameters: 2
constructors:
Or.inl : ∀ {a b : Prop}, a → a ∨ b
Or.inr : ∀ {a b : Prop}, b → a ∨ b
-/
#guard_msgs in
#print Or
```

:::figure I21 caption="What you're looking at: Or and False drawn as trees of constructors, next to List and Nat." misread="only data types are inductive"

`inductive` means that the values of this type are exactly the ones its constructors build, and nothing else; a type defined that way is called an **inductive type**. `Or` takes two propositions and gives a proposition, and it has two constructors. The prefix `∀ {a b : Prop},` is read "for any propositions `a` and `b`"; chapter 06 teaches `∀` properly, and the braces mean that you never write `a` and `b` yourself, because Lean works them out from the goal. The `#check` cards say the same thing more briefly:

```lean
/-- info: Or.inl {a b : Prop} (h : a) : a ∨ b -/
#guard_msgs in
#check Or.inl

/-- info: Or.inr {a b : Prop} (h : b) : a ∨ b -/
#guard_msgs in
#check Or.inr
```

{{name Or.inl}} is read "or, in left": give it a proof of `a` and it gives back a proof of `a ∨ b`, built on the left. {{name Or.inr}} takes a proof of `b` and gives a proof of `a ∨ b`, built on the right.

:::familiar math
An inductive type is the type-theory form of an inductively defined set: the smallest collection closed under its constructors. Here the "collection" is the proofs of `a ∨ b`, and the two closure rules are the two ways to build one.
:::

:::figure I165 caption="What you're looking at: a proof of p ∧ q fills two slots; a proof of p ∨ q fills one slot, built by Or.inl or by Or.inr." misread="a proof of p ∨ q holds proofs of both sides"

| Connective | Constructors | A proof of it is built from |
|---|---|---|
| `p ∧ q` | one: {{name And.intro}} | a proof of `p` and a proof of `q` |
| `p ∨ q` | two: {{name Or.inl}} and {{name Or.inr}} | a proof of `p` by {{name Or.inl}}, or a proof of `q` by {{name Or.inr}} |

That table answers the chapter's opening question. The swap for "and" takes a pair apart and builds a pair. The swap for "or" cannot know which constructor built `h`, so it must be ready for both. (Why you cannot read that constructor out as data: `CONCEPTS.md`, 05-02.)

### Using an or: one goal per constructor

Somebody handed you `h : p ∨ q`. It was built by {{name Or.inl}} or by {{name Or.inr}}, and you cannot look inside to see which. So a proof that uses `h` must work in both situations: once assuming `h` came from a proof `hp : p`, once assuming it came from a proof `hq : q`. That is all a proof by cases is.

:::fold Write something before opening: the proof that uses h covers a case that may not have happened. Why is that not wasted work?
Because you do not know which case happened, and the theorem must hold whichever it was. A proof is a recipe that has to work for every possible `h`. If it skipped the `inr` case, it would fail on the proofs of `p ∨ q` that were built from a proof of `q`.
:::

The tactic {{tactic rcases}} does the split. In `rcases h with hp | hq`, the bar `|` separates the alternatives, one per constructor, in the order `#print Or` lists them: `hp` names the proof inside an {{name Or.inl}}, and `hq` the proof inside an {{name Or.inr}}. Each case becomes its own goal, tagged with the constructor's short name, and you work on each under its own focus dot `·` (typed `\.`), as in 04-02.

The tactic {{tactic cases}} does the same split and names each constructor: `|`, the constructor's short name, the name for its proof, and `=>`:

```lean
theorem or_swap_cases (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at c1 -- @safe
  cases h with -- @at c2 -- @safe
  | inl hp => exact Or.inr hp -- @at c3 -- @safe
  | inr hq => exact Or.inl hq -- @at c4 -- @safe
```

This course uses `rcases` for an "or" and `obtain` for a pair; `CONCEPTS.md` (05-02) says how the three tactics relate.

:::familiar code
If you program, `p ∨ q` behaves like a tagged union with two variants, a sum type, and `cases` is a `match` that must cover both tags. A match with a missing arm does not compile, and a case you skip stays an open goal, so the proof does not check.
:::

:::familiar math
If you write proofs, this is proof by cases, the rule logicians call ∨-elimination: to get `r` from `p ∨ q`, derive `r` assuming `p`, then derive `r` assuming `q`. The two cases are the two constructors.
:::

:::math src=https://doi.org/10.1007/BF01201353
Disjunction elimination: from `p ∨ q`, a proof of `r` from `p`, and one from `q`, conclude `r`. Disjunction introduction: from `p`, or from `q`, conclude `p ∨ q`. Sources: G. Gentzen (1935); D. Prawitz, *Natural Deduction* (1965), chapter I.
:::

The pattern must match the connective. `⟨hp, hq⟩` is the pattern for a pair, and on an or it fails.

:::lean src=chapters/05-connectives/demos/AndPatternOnOr.lean
`obtain ⟨hp, hq⟩ := h` with `h : p ∨ q` is an error: an and-pattern does not split an or. Write `hp | hq`, with the bar, for an or.
:::

### Proving an or: you choose

When the goal is `p ∨ q`, you build it with one of the two constructors, and you must pick which. The tactic {{tactic left}} picks {{name Or.inl}} and leaves the goal `p`; {{tactic right}} picks {{name Or.inr}} and leaves the goal `q`. You can also make the choice and supply the proof in one term: `exact Or.inr hp` proves `q ∨ p` from `hp : p`.

Using an or involves no choice: you get every case. Proving an or is a choice, and Lean accepts a wrong one; nothing at that line tells you.

### Safe moves and choices

{{lesson 04-03}} defined the badges on kinds of move: a move is SAFE if, in every state where it applies, it never turns a provable goal into an unprovable one; otherwise it is a CHOICE. There the choice was `apply` with a rule. Disjunction gives the plainest choices, and a dead end you can draw.

:::math src=https://doi.org/10.4230/LIPIcs.ITP.2024.27
The labels follow Patrick Massot (ITP 2024, §2, cited in {{lesson 05-01}}), for whom an irreversible step "means it can lead to a goal that is not provable". In proof theory the safe ones are the invertible rules.
:::

Check the moves of `or_swap`. `intro h` only moves the assumption into the context: in every state, the new goal is provable exactly when the old one was. `rcases h with hp | hq` is safe too. Take the `inl` case: you hold `hp : p`, and `Or.inl hp` rebuilds a proof of `p ∨ q`. So whatever you could have done with `h`, you can still do; nothing is lost. The `inr` case is the same with `Or.inr hq`. No goal here has a `?` hole, so `exact` either closes its goal or fails on the spot; it never leaves you somewhere worse.

`left` and `right` are different. In the `inl` case the goal `q ∨ p` is provable (pick the right side). After `left`, the goal is `q`, and the only thing you know is `hp : p`.

:::figure I12 caption="What you're looking at: SAFE moves (circles) keep a provable goal provable; a CHOICE (diamond) forks, and the dashed card is the wrong branch, a dead end." misread="every step can go wrong"

Here is that dashed branch as Lean prints it. The demo file chooses `left` in the `inl` case and stops with `sorry`:

:::state 05-connectives/demos/DeadEnd@s3 both

:::fold Write something before opening: after the wrong left, could any later tactic recover?
No. The theorem is about every pair of propositions, so take `p` to be `True` and `q` to be `False`. Then `hp : p` holds, and a proof of `q` would be a proof of `False`, which does not exist. No tactic can produce what does not exist. The only way out is back: undo the choice and pick `right`.
:::

`left` itself succeeds, so where does Lean complain? `demos/WrongSide.lean` chooses `left` in both cases:

```lean src=chapters/05-connectives/demos/WrongSide.lean
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  rcases h with hp | hq
  · left
    exact hp
  · left
    exact hq
```

:::read-the-error 05-connectives/demos/WrongSide
- Lean underlines the whole `exact hp` line, line {{fact 05-connectives/demos/WrongSide first_error_line}} of the file. It does not mark the `left` line at all. The message then names the term it could not use, `hp`.
- "has type `p`" is what you gave: the proof `hp`. "is expected to have type `q`" is what the goal asked for after `left`.
- The real cause is one line up. `left` chose the side `q`, and nothing in this case proves `q`. The error appears where Lean noticed the problem, which is often later than where it began (04-06).
- The fix is in the line Lean did not mark: replace `left` with `right`, or write `exact Or.inr hp`, which makes the same choice and checks it on the spot.
:::

That is why `exact Or.inr hp` is labelled SAFE while `right` is a CHOICE. Both pick the right side, but `exact` also supplies the proof, so a wrong pick fails on that very line.

`constructor` makes the same kind of choice. A badge belongs to a move on a class of goals: on a conjunction `constructor` is SAFE, because {{name And.intro}} is the only way to build one and nothing is picked. On a disjunction there are two constructors, and `constructor` takes the first that fits, {{name Or.inl}}, so on `p ∨ q` it is a CHOICE, the same one as `left`. Lean warns that {{name Or.inr}} would have fitted too. `demos/ConstructorOnOr.lean` pins the warning and the error that follows:

```lean src=chapters/05-connectives/demos/ConstructorOnOr.lean
/--
warning: Tactic `constructor` applied constructor `Or.inl`, but `Or.inr` also matches the goal.

Hint: Use `constructor!` to apply the first matching constructor without this warning:
  [apply] constructor!
---
error: Type mismatch
  hq
has type
  q
but is expected to have type
  p
-/
#guard_msgs in
example (p q : Prop) (hq : q) : p ∨ q := by
  constructor
  exact hq
```

The warning is on the `constructor` line, where the choice was made; the error is one line later, where `hq` meets the goal `p`. The hint's `constructor!` only hides the warning and makes the same choice. On an "or" goal, write `left` or `right`, so the side you pick is in the file for a reader to see.

### Same shape, two worlds

The divisor fork and the edit rule have the shape of `or_swap` without its choices: a hypothesis with two routes, and one conclusion that both routes reach. The symbol `∣` is read "divides" and typed `\mid`.

:::two-handed math name="the divisor fork"
Suppose `a` divides `b` or `a` divides `c`, and both `b` and `c` are positive. Whichever of the two holds, `a` divides a positive number, so `a` is positive:

```lean
theorem pos_of_dvd_or (a b c : Nat) (h : a ∣ b ∨ a ∣ c) (hb : 0 < b) (hc : 0 < c) :
    0 < a := by
  rcases h with hab | hac -- @at f1 -- @safe
  · exact Nat.pos_of_dvd_of_pos hab hb -- @at f2 -- @safe
  · exact Nat.pos_of_dvd_of_pos hac hc -- @at f3 -- @safe
```

`rcases` splits `h`, and in each case one use of {{name Nat.pos_of_dvd_of_pos}} ({{lesson 04-02}}: a divisor of a positive number is positive) closes the goal, each time with its own positivity fact. No step is a choice: the goal `0 < a` has no "or" in it.
:::

:::two-handed code name="the edit rule"
The share policy has two rules: `ownerRule` says owners can edit, and `editorRule` says editors can edit. A user who is an owner or an editor can edit:

```lean
theorem edit_of_role (owner editor canEdit : Prop) (ownerRule : owner → canEdit)
    (editorRule : editor → canEdit) (h : owner ∨ editor) : canEdit := by
  rcases h with hOwner | hEditor -- @at e1 -- @safe
  · exact ownerRule hOwner -- @at e2 -- @safe
  · exact editorRule hEditor -- @at e3 -- @safe
```

Each case is closed by the rule for its role. Every step is SAFE: the goal `canEdit` has no "or" in it, so nothing needs choosing.
:::

The whole of `or_swap` as Lean steps through it, and the same proof as a tree of goals. The small line under each goal lists the hypotheses its step added (+) and removed (−), so the fork at `rcases` shows `hp` arriving in one branch and `hq` in the other. The dashed branch is the wrong `left` of `demos/DeadEnd.lean`, grafted at the goal where it was made: it ends in `sorry`, a dead end drawn from Lean's own states.

:::steps 05-connectives/examples/OrSwap
:::

:::tree 05-connectives/examples/OrSwap dead=05-connectives/demos/DeadEnd@s3
:::

The row of the grid this lesson fills, with the badges:

| State | Prove (goal) | Use (hypothesis `h`) |
|---|---|---|
| `p ∨ q`, read "p or q", typed `\or` | `left` or `right`: CHOICE; `constructor`: CHOICE, the same as `left` (Lean warns); `exact Or.inl hp`, `exact Or.inr hq`: SAFE (a wrong side fails on that line) | `rcases h with hp \| hq` or `cases h`: SAFE, one goal per constructor |

:::paper
Suppose `a` divides `b` or `a` divides `c`, where `b` and `c` are positive. If `a` divides `b`, write `b = a · k`; were `a` 0, `b` would be 0, so `a` is positive. If `a` divides `c`, the same argument with `c` gives it. In both cases `a` is positive.
:::

:::not-proved
`edit_of_role` shows that the two rules and the role fact together give `canEdit`, and nothing else. It assumes both rules: it does not say whether either rule is wise, or whether the deployed service enforces them. The names are only names, so the theorem holds for any three propositions called `owner`, `editor` and `canEdit`, with no link to a real user or request. Its axiom list is {{fact 05-connectives/examples/EditRule axioms}}. The kernel is the trusted base.
:::

:::from-code
`p ∨ q` is a sum type, and `rcases` is an exhaustive match on it. One difference matters: you cannot read which variant built a proof of `p ∨ q` at run time, the way you read an enum value; you can only match on it inside a proof. In a real system `canEdit` would be computed from a user's role: the code Core of {{lesson 05-04}} proves theorems about such a function, `canEdit : Role → Status → Bool`, and `06-01-ex2` extends one to every user in a list.
:::

:::from-math
This is ∨-elimination from natural deduction, and the two cases are the two constructors of `Or`. Proving a disjunction is ∨-introduction, which commits to one disjunct; that is why `left` and `right` can lose provability while the case split cannot. `CONCEPTS.md` (05-02) adds the disjunction property.
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/OrSwap.lean` and put the cursor at the end of the `rcases` line of `or_swap`. The Infoview shows the two cases:

:::state 05-connectives/examples/OrSwap@s2 after

Try the wrong side yourself: change the `right` in the first case to `left`, and read where Lean puts the error. Then change it back.

Run this lesson's checks from the repository root:

```sh
./prove check 05-02
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 05-connectives/examples/OrSwap

## PRACTICE

The Warm-up has you choose a side and split an or whose sides are equal. The Core gives you the case split and asks you to finish each case: in the code variant, who can view a shared document; in the math variant, two positive numbers one of which divides the other, where each case also needs a choice. The read-the-state item uses a three-way split, where reaching the last side takes two choices.

- Warm-up `05-02-ex1` in the browser: {{live 05-connectives/exercises/02-ex1-pick-a-side/OrBasics}}
- Core `05-02-ex2` in the browser: {{live 05-connectives/exercises/02-ex2-who-can-view/ViewRule}}
- Core `05-02-ex2m` in the browser: {{live 05-connectives/exercises/02-ex2m-which-way-it-divides/DivisorOrderCore}}

:::exercises

## EXPLAIN IT

Open `chapters/05-connectives/NOTES.md` (run `./prove notes 05` first if it does not exist yet) and answer the three prompts under 05-02, about the Core exercise you did (`05-02-ex2` or `05-02-ex2m`).

Compare your answers with "05-02 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-02-a
q: How many goals does `rcases h with hp | hq` leave when `h : p ∨ q`, and why?
a: Two, one per constructor of `Or` (`inl` and `inr`); each case has its own hypothesis, `hp : p` or `hq : q`.
```

```card
id: 05-02-b
q: `rcases` on `h : p ∨ q` is SAFE, but `left` on a goal `p ∨ q` is a CHOICE. Why?
a: In the `inl` case `Or.inl hp` rebuilds `h`, so nothing is lost in any state. `left` commits to proving `p`, and in some states `p` is false while `p ∨ q` is true.
```
