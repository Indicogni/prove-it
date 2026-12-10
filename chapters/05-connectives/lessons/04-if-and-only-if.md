---
id: 05-04
title: If and only if
minutes: 41
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [case, next, all_goals, <;>]
constructs: [↔, .mp, .mpr, Iff.intro, Nat.dvd_add_right]
requires: []
lens: both
lab: proof-theater
lab_model: 05-connectives/examples/EditPolicy
figures: [I7, I50]
recall: [05-03-a, 04-02-a, 05-01-b]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from earlier lessons come back here: one from {{lesson 05-03}} on negation, one from 04-02 on the goal stack, and one from {{lesson 05-01}} on proving and using a connective. The 04-02 card matters most today. This lesson is about goals that arrive in pairs, and about saying which of them a tactic should act on.

## COMMIT

A share policy often says: "a user can edit **if and only if** they are an owner or an editor". That phrase makes two promises at once. Owners and editors can edit, and nobody else can. In Lean it is written with `↔`, read "if and only if" and typed `\iff`. A statement `p ↔ q` claims `p → q` and `q → p` together.

```commit
id: a
kind: number
prompt: The goal is `p ↔ q`. You type `constructor`. How many goals are open after it?
answer: {{fact 05-connectives/demos/IffGoals#a1 goals_after}}
band: exact | Right: one goal for each direction, and each goal has a name you will use in this lesson.
band: low   | Zero means `constructor` would finish the proof, or turn the iff into something you can apply straight away. Neither direction has been proved yet, and an iff is not a function to apply. | misc=iff-is-function
band: high  | Far too many. `constructor` makes its goals in one step; the tactics you type after it act on those goals one at a time, and do not add a goal each. | misc=M25
band: other | If you said one, you read `p ↔ q` as a single fact, like an equation or a function: it is two promises, one goal each. If you said three or four, you counted more parts than the iff has; `constructor` makes one goal per part, and an iff has one part per direction. | misc=iff-is-function
```

```commit
id: b
kind: choice
prompt: After that `constructor`, you type `intro hp` once. Which goals does it change?
choice: x | Both goals: `intro` runs wherever it fits. | misc=M25
choice: y | Only the first goal, the direction `p → q`. | correct
choice: z | Lean picks whichever goal `intro` fits best. | misc=M25
feedback: x | A tactic acts on the first goal only (04-02). That rule still holds when the goals come in a pair: the second goal waits until you reach it, or until you ask for every goal. This lesson shows how to ask.
feedback: y | Right. The first goal gains `hp : p`; the second waits its turn.
feedback: z | Lean never searches the list for a goal that fits. A tactic acts on the first goal unless you say otherwise, and this lesson shows how to say otherwise.
```

## LAB

:::lab proof-theater model=05-connectives/examples/EditPolicy caption="What you're looking at: building the edit policy as an iff; constructor leaves one goal named mp and one named mpr, and case picks each by name."
Step through `edit_policy` first. Before each step, say how many goals will be open and what each one is called. Then step through `edit_policy'`, which takes the same goals in the other order, and `edit_of_owner`, which uses the finished policy instead of building it.
:::

:::reveal a
After `constructor` on `p ↔ q`, Lean shows {{fact 05-connectives/demos/IffGoals#a1 goals_after}} goals. The first carries the tag `case mp` and asks for the left-to-right direction. The second carries `case mpr` and asks for the right-to-left direction. Here is the state, generated from `demos/IffGoals.lean`:
:::

:::state 05-connectives/demos/IffGoals@a1 after

:::reveal b
`intro hp` changed the first goal only. In `case mp`, `hp : p` is now a hypothesis and the target is `q`. `case mpr` still asks for its whole implication, untouched:
:::

:::state 05-connectives/demos/IffGoals@b2 after

Now the same start with one change: `constructor <;> intro h`. `<;>` is a **combinator**: not a step of its own, but a way to combine two tactics. It runs `intro h` on every goal that `constructor` produced, so both goals gain an `h`, each of its own type:

:::state 05-connectives/demos/IffGoals@c1 after

:::figure I7 caption="What you're looking at: the goal stack; a tactic acts on the first card unless a combinator says otherwise." misread="a tactic acts on every goal"

## REASON

If you answered one goal, you were reading `p ↔ q` as a single object: an equation between `p` and `q`, or one function you can apply to a proof of `p`. It is neither. A proof of `p ↔ q` is a pair of implications kept in one box, so `constructor` opens one goal per implication.

If you expected `intro` to change both goals, you held a different belief, about tactics: that a tactic acts on every open goal it fits (misconception M25, from 04-02). It acts on the first goal only. To reach every goal you must say so, with `<;>` or `all_goals`, which this lesson introduces.

### What `↔` is

You do not have to take that on trust. Lean prints what `Iff` is, and `demos/PrintConnectives.lean` pins the output:

```lean
/--
info: structure Iff (a b : Prop) : Prop
number of parameters: 2
fields:
  Iff.mp : a → b
  Iff.mpr : b → a
constructor:
  Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b
-/
#guard_msgs in
#print Iff

/-- info: Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b -/
#guard_msgs in
#check Iff.intro

/-- info: Iff.mp {a b : Prop} (self : a ↔ b) : a → b -/
#guard_msgs in
#check Iff.mp

/-- info: Iff.mpr {a b : Prop} (self : a ↔ b) : b → a -/
#guard_msgs in
#check Iff.mpr
```

`Iff` is a **structure**, the same kind of type as `And` in {{lesson 05-01}}: a record with named fields and one constructor. Its fields are two implications. `mp` goes left to right, from `a` to `b`. `mpr` goes right to left, from `b` to `a`. The names abbreviate *modus ponens*, the old name for using an implication, and *modus ponens reversed*. Read the three cards in plain words:

- {{name Iff.intro}}: give both directions, get the iff.
- {{name Iff.mp}}: from an iff, its left-to-right direction.
- {{name Iff.mpr}}: from an iff, its right-to-left direction.

Why is it tempting to read `↔` as `=`? Look at truth values. The lab below is a truth table ({{lesson 05-05}} says more). Each row is one way to make `p` and `q` true or false, and the last column is the formula's value there. An iff holds exactly when both arrows hold, and that happens when `p` and `q` are both true or both false.

:::lab truth-table model=05-connectives/iff caption="What you're looking at: the truth tables of p → q, q → p, p ↔ q and the iff as two arrows, computed in your browser; each verdict is re-checked in Lean by decide on Booleans."
:::

"Same truth value" sounds like "equal". But a Lean proof of `p ↔ q` is not a comparison of truth values. It is a record holding two proofs, one per arrow, and figure I50 draws it that way.

:::figure I50 caption="What you're looking at: p ↔ q as two arrows held together, mp from p to q and mpr from q to p; .mp and .mpr take one arrow out." misread="↔ is = on propositions"

:::familiar code
If you program: `Iff` is a record with two function-valued fields, and `h.mp` and `h.mpr` are field accesses. The record is not callable; its fields are.
:::

:::familiar math
If you write proofs: this is the usual way to prove an "iff". You prove (⇒), then you prove (⇐). Lean gives the two halves the names `mp` and `mpr`.
:::

So the two moves of {{lesson 05-01}} apply to `↔` as they did to `∧`. **To prove** an iff, build the record: `constructor`, then one goal per field, or the term `Iff.intro hpq hqp`. **To use** an iff, take one field out: `h.mp` or `h.mpr`. The dot works much as `h.1` did in {{lesson 05-01}}: `h.mpr` is short for `Iff.mpr h`, because `h` has an `Iff` type.

:::lean src=chapters/05-connectives/demos/IffGoals.lean
On a goal `p ↔ q`, `constructor` applies {{name Iff.intro}} and leaves one goal per field, tagged with the field names `mp` and `mpr` (the state after the first `constructor` in the file).
:::

### Using an iff: take one arrow out

Say you hold `hPolicy : canEdit ↔ owner ∨ editor` and want `canEdit` for an owner. The direction that ends in `canEdit` is `hPolicy.mpr`. Its type is `owner ∨ editor → canEdit`, so it is a function, and you can apply it: `hPolicy.mpr (Or.inl hOwner)` proves `canEdit`. That line is the whole of `edit_of_owner` in `examples/EditPolicy.lean`.

What if you hand over the iff itself? `demos/IffNotAnArrow.lean` tries `exact hPolicy` against the goal `owner ∨ editor → canEdit`:

:::read-the-error 05-connectives/demos/IffNotAnArrow
- Lean underlines the whole `exact hPolicy` line, line {{fact 05-connectives/demos/IffNotAnArrow first_error_line}}; the message names `hPolicy`, the term it could not use.
- After "has type" is what you gave: the whole policy, an `↔`. After "is expected to have type" is the goal: one direction, an `→`.
- The real cause: an iff is neither of its directions; it holds both. The fix hands over the one direction the goal asks for: `exact hPolicy.mpr`.
:::

The other way to make the same mistake is to apply the iff to an argument, as if it were a function, in `demos/IffApplied.lean`:

```lean
theorem edit_of_owner (owner editor canEdit : Prop)
    (hPolicy : canEdit ↔ owner ∨ editor) (hOwner : owner) : canEdit := by
  exact hPolicy (Or.inl hOwner)
```

`./prove check` on that file prints Lean's message:

{{output 05-connectives/demos/IffApplied}}

Lean expected a function at `hPolicy`, because you gave it an argument. The fix is the same: take the function out first, `hPolicy.mpr (Or.inl hOwner)`.

:::fold Write something before opening: `hPolicy.mp` is a function too. Why would `exact hPolicy.mp (Or.inl hOwner)` still fail?
It is the wrong function. `hPolicy.mp` goes from `canEdit` to `owner ∨ editor`, so it wants a proof of `canEdit` as its argument, and `Or.inl hOwner` proves `owner ∨ editor`. Read the arrow before you pick the field: the direction you need is the one whose conclusion is your goal. The read-the-state item of this lesson is this mistake, with Lean's error.
:::

### Goals with names

`constructor` on an iff leaves one goal per field, and Lean names each goal after its field: `mp` and `mpr`. You met the `case` line above a goal in {{lesson 04-01}}.

Four tactics use those names, or the order of the goal list. They manage goals, so they work on any goals, not only an iff's. Like `<;>`, they are combinators: tactics that run other tactics.

- `case mp => tac` ({{tactic case}}) finds the goal named `mp`, wherever it sits in the list, and runs `tac` on that goal alone. Write the block so that it closes the goal.
- `next => tac` ({{tactic next}}) takes the first goal, whatever its name, and runs `tac` on it. It does the job of the focus dot `·` from 04-02, typed `\.`; you will meet both in other people's proofs.
- `all_goals tac` ({{tactic all_goals}}) runs `tac` on every open goal, one after another.
- `t1 <;> t2` ({{tactic <;>}}) runs `t1`, then runs `t2` on every goal that `t1` produced. `constructor <;> intro h` splits an iff and introduces a hypothesis in both directions, in one line.

`edit_policy'` in the edit policy file takes `case mpr` first, although `mpr` is second in the list. After that line, only `case mp` is left:

:::state 05-connectives/examples/EditPolicy@u2 after

:::lean src=chapters/05-connectives/examples/EditPolicy.lean
`case mpr =>` acts on the goal tagged `mpr` even when another goal comes first (the line after `constructor` in `edit_policy'`).
:::

Why prefer `case` to a bare focus dot `·`? A dot takes goals by position, `case` takes them by name, so a `case` block still lands on the right goal when a lemma's goals come out in a different order. `CONCEPTS.md` (05-04) gives the longer argument; chapter 42 returns to it.

None of this changes the rule from 04-02: **a tactic on its own line acts on the first goal only.** In the LAB, `intro hp` after `constructor` touched only `case mp`. `<;>` and `all_goals` are the two ways to ask for more.

| You write | It acts on | Use it when |
|---|---|---|
| `tac` | the first goal | almost always |
| `case mp => tac` | the goal named `mp` | the goals have names and you want to say which one |
| `next => tac` | the first goal, as a block | you want a block for the next goal without naming it |
| `all_goals tac` | every open goal | the same step fits every goal |
| `t1 <;> t2` | every goal `t1` produced | the same step fits every goal the first tactic made |

### Two directions, two shapes

When are the combinators worth it? When both directions have the same shape. Compare two examples.

:::two-handed math name="the divisor of a sum"
Read `a ∣ b` as "a divides b" (typed `\mid`; {{lesson 05-01}} shows what it means). Suppose `d ∣ a`. Then `d` divides `b` exactly when it divides `a + b`: `d ∣ b ↔ d ∣ a + b`. That is the step behind Euclid's algorithm, which replaces a pair `a, a + b` by `a, b` without changing its common divisors. Both directions start the same way, "assume one divisibility, combine it with `hda`", so one line sets up both. The forward bullet uses {{name Nat.dvd_add}} ({{lesson 04-03}}). The backward bullet uses {{name Nat.dvd_add_right}}, new in this lesson, a library fact that is itself an iff; `.mp` takes its arrow out:

```lean
theorem dvd_iff_dvd_add (d a b : Nat) (hda : d ∣ a) : d ∣ b ↔ d ∣ a + b := by
  constructor <;> intro h -- @at s1 -- @safe
  · exact Nat.dvd_add hda h -- @at s2 -- @safe
  · exact (Nat.dvd_add_right hda).mp h -- @at s3 -- @safe
```

Its card (`examples/DivisorOfSumIff.lean`):

```lean
/-- info: Nat.dvd_add_right {a b c : Nat} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right
```
:::

:::two-handed code name="the edit policy"
The share policy has two rules about editing. `grantRule : owner ∨ editor → canEdit` lets owners and editors in; `needRule : canEdit → owner ∨ editor` keeps everyone else out. Together they are the policy as an iff. The two directions have different shapes, and each one is a rule already in hand, so each named goal gets its own `case`:

```lean
theorem edit_policy (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor := by
  constructor -- @at s1 -- @safe
  case mp => exact needRule -- @at s2 -- @safe
  case mpr => exact grantRule -- @at s3 -- @safe
```
:::

In the divisor of a sum, after `constructor <;> intro h` each goal has its own `h`, and the two `h` have different types:

:::state 05-connectives/examples/DivisorOfSumIff@s1 after

Every step in both proofs is SAFE: `constructor` on an iff loses nothing in any state, because the iff is exactly its two directions, and `intro` and a closing `exact` are SAFE as in {{lesson 05-02}}. No step here is a CHOICE.

:::fold Write something before opening: would `constructor <;> exact needRule` prove the edit policy?
No. `<;>` runs the same tactic on both goals. `exact needRule` fits `case mp`, whose goal is `canEdit → owner ∨ editor`, but not `case mpr`, whose goal is the other direction, so the combined step fails. `demos/IffGoals.lean` locks in Lean's message: a type mismatch on `needRule`, which has type `canEdit → owner ∨ editor` where the `mpr` goal expects `owner ∨ editor → canEdit`. `<;>` pays off when the directions share a shape, as in the divisor of a sum.
:::

The divisor of a sum also reads well with `all_goals` and `next`, in `examples/DivisorOfSumIff.lean`:

```lean
theorem dvd_iff_dvd_add' (d a b : Nat) (hda : d ∣ a) : d ∣ b ↔ d ∣ a + b := by
  constructor -- @at t1 -- @safe
  all_goals intro h -- @at t2 -- @safe
  next => exact Nat.dvd_add hda h -- @at t3 -- @safe
  next => exact (Nat.dvd_add_right hda).mp h -- @at t4 -- @safe
```

:::lean src=chapters/05-connectives/examples/DivisorOfSumIff.lean
`all_goals intro h` introduces `h` in both goals; each `next` then takes the first open goal.
:::

### An impossible equation, and when Lean can see it

The Core exercise is about code: a function `canEdit` that returns `true` or `false`. Some cases have a hypothesis that can never hold, such as `h : canEdit Role.viewer Status.suspended = true`: the left side computes to `false`, so `h` says `false = true`. Close such a case with `exact nomatch h`, as {{lesson 05-03}} did for `h : False`.

:::fold Write something before opening: why does nomatch close any goal from h : false = true?
A proof of an equation `a = b` has one way to be built, `rfl`, and `rfl` only ever builds `a = a`: the same thing on both sides. To take `h` apart, Lean would need a case in which `false` and `true` are the same thing. They are two different constructors of `Bool`, so there is no such case, and a `match` with no arms covers every case there is, exactly as for `h : False`.
:::

Now leave an argument unknown. In `demos/NomatchUnknownRole.lean`, `canPublish` returns `false` for every role, and the true theorem `nobody_publishes` takes any role `r` with `h : canPublish r = true`. The same line fails there:

:::read-the-error 05-connectives/demos/NomatchUnknownRole
- Lean underlines `nomatch`, line {{fact 05-connectives/demos/NomatchUnknownRole first_error_line}}; the same line on `h : false = true`, earlier in the file, is accepted. The message is "Missing cases" followed by a lone `_`: a value Lean could not rule out, and could not name.
- The real cause: `h` still mentions the unknown `r`. Lean computes `canPublish` by picking the row that matches the role. While `r` is a variable there is no row to pick, so `canPublish r` stays as it is, and Lean cannot see that the two sides differ.
- The fix: split on `r` first. In `cases r <;> exact nomatch h`, each `h` computes to `false = true` after `cases r`, and `<;>` runs `exact nomatch h` on every goal that `cases r` made.
:::

Read "Missing cases" with a lone `_` after `nomatch` as "impossible, but not visible yet": split on the variable that stops `h` from computing.

:::math src=https://doi.org/10.1007/BF01201353
Natural deduction treats `p ↔ q` as `(p → q) ∧ (q → p)`, introduced by giving both implications and eliminated by taking one out. Sources: "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/); Gentzen (1935); and D. van Dalen, *Logic and Structure*, section 2.4.
:::

The block of the grid this lesson fills, with the badges:

| State | Prove (goal) | Use (hypothesis `h`) |
|---|---|---|
| `p ↔ q`, read "p if and only if q", typed `\iff` | `constructor`: goals `mp` and `mpr`, SAFE; or `Iff.intro hpq hqp` | `h.mp` or `h.mpr`: take one arrow out, then use it as an arrow |

:::paper
Suppose d divides a, say a = d · k. If d divides b, say b = d · l, then a + b = d · (k + l), so d divides a + b. Conversely, if d divides a + b, say a + b = d · m, then d · m ≥ d · k, so m ≥ k, and b = d · m − d · k = d · (m − k): d divides b. So d divides b exactly when it divides a + b.
:::

:::not-proved
`dvd_iff_dvd_add` assumes `d ∣ a`; without it the converse fails (2 divides 1 + 1 and not 1). It is about `Nat` only, and its library facts are {{name Nat.dvd_add}} and {{name Nat.dvd_add_right}}, so its axioms, {{fact 05-connectives/examples/DivisorOfSumIff axioms}}, came with those lemmas. `edit_policy` takes both directions of the policy as hypotheses, so it says nothing about whether deployed code grants edit access to exactly these roles; it only shows that the two rules and the iff say the same thing. `edit_of_owner` assumes the policy holds.
:::

:::from-code
An iff is a pair of conversion functions, like an `encode : A → B` and a `decode : B → A` kept together in one value. Neither function is the pair: you call `codec.encode` or `codec.decode`, never `codec` itself. `Iff` is that record for propositions, with the fields `mp` and `mpr`. Unlike a real codec, there is no round trip to test: any proof of each direction will do.
:::

:::from-math
On paper an "iff" proof is two proofs, (⇒) and (⇐), and Lean's `↔` is that pair. It is not equality of propositions: `p ↔ q` and `p = q` are different statements in Lean. An axiom called propositional extensionality says that equivalent propositions are equal; chapter 41 shows where it sits among Lean's axioms. Rewriting with an iff, as in "replace d ∣ a + b by d ∣ b", arrives in 07.
:::

:::deeper
Both `case` and `next` can also name hypotheses that Lean left inaccessible, the ones shown with a dagger (04-01): `case inl hp => …` or `next hp => …`. A name you choose in the pattern of `rcases` or `intro` is usually clearer.
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/EditPolicy.lean` and put the cursor at the end of the `constructor` line of `edit_policy`. The Infoview shows the two named goals:

:::state 05-connectives/examples/EditPolicy@s1 after

Move the cursor down a line at a time and watch `case mp` close, then `case mpr`. Then check this lesson's exercises from the repository root:

```sh
./prove check 05-04
```

The examples themselves pass; for the edit policy file the check prints:

:::expected 05-connectives/examples/EditPolicy

## PRACTICE

**Warm-up** (5 minutes): `05-04-ex1`, build an iff from both directions and use one direction. In the browser: {{live 05-connectives/exercises/04-ex1-two-directions/IffBasics}}

**Core** (8 minutes), in the variant you prefer; both count:

- `05-04-ex2`, code: the edit policy as code, a function `canEdit : Role → Status → Bool`; prove that suspension overrides every role, and an iff that says exactly who can edit. {{live 05-connectives/exercises/04-ex2-the-edit-policy/EditPolicyCore}}
- `05-04-ex2m`, math: the common divisors of `a` and `b` are those of `a` and `a + b`. {{live 05-connectives/exercises/04-ex2m-common-divisors-of-a-sum/CommonDivisorsShiftCore}}

**Off the clock:** `05-04-st` asks which line Lean blames in `demos/WrongDirection.lean`, and why. `05-04-ex3` is the chapter's Stretch: "and" distributes over "or". The two directions and the lines that take each hypothesis apart are supplied; you build each goal from its parts.

:::exercises

## EXPLAIN IT

Open `chapters/05-connectives/NOTES.md` (run `./prove notes 05` first if it does not exist yet) and answer the three prompts under 05-04, about the Core exercise you did (`05-04-ex2` or `05-04-ex2m`).

Compare your answers with "05-04 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-04-a
q: You have `h : p ↔ q` and `hp : p`. What gives `q`?
a: `h.mp hp`. `h` itself is not a function; take out the left-to-right direction first.
```

```card
id: 05-04-b
q: Lean says "Function expected at hPolicy" (`demos/IffApplied.lean`). An assistant summarises: "hPolicy is the wrong hypothesis; use another one." Is the summary accurate?
a: No. `hPolicy` is the right fact, but an iff holds two functions and is not one itself. Take one out: `hPolicy.mpr`.
```
