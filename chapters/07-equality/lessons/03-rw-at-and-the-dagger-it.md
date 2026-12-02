---
id: 07-03
title: "rw … at, and the dagger it leaves"
minutes: 41
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [rw (at-location), rwa]
constructs: [▸]
requires: []
lens: both
lab: proof-theater
lab_model: 07-equality/examples/RwAtForward
figures: [I55]
recall: [07-02-a, 04-01-b, 04-04-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson builds on {{lesson 07-02}}, {{lesson 04-01}} and {{lesson 04-04}}: what `rw` does to a goal, what a dagger name such as `x✝` is, and what `have` adds to the context. This lesson rewrites the context instead of the goal, which is forward reasoning, as `have` is, and sometimes it leaves a dagger behind.

## COMMIT

So far {{tactic rw}} has changed the goal. Written `rw [h] at hn`, it rewrites the hypothesis `hn` instead. Read `at hn` as "in the hypothesis `hn`".

Commit a needs one new object. A ring buffer has `size` places, and a `Slot size` is a position in it: an index, together with a proof that the index is below `size`. In Lean it is a `structure` (chapter 02) with two fields:

```lean src=chapters/07-equality/demos/DaggerSlot.lean
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size
```

The type of a slot names the size of its buffer, the way "a list of 8 items" mentions 8. So a slot of a `size`-place buffer is not a slot of an 8-place buffer: handed one where the other is expected, Lean refuses (`demos/DaggerSlot.lean`):

```lean src=chapters/07-equality/demos/DaggerSlot.lean
/--
error: Type mismatch
  s
has type
  Slot size
but is expected to have type
  Slot 8
-/
#guard_msgs in
example (size : Nat) (s : Slot size) : Slot 8 := s
```

```commit
id: a
kind: choice
prompt: The context holds `h : size = 8` and `s : Slot size`, and the goal is `s.index < 8`. You type `rw [h] at s`. Afterwards, which slot does the goal talk about?
choice: x | The new `s : Slot 8`: `rw` edited `s` in place, so there is still one slot. | misc=M29
choice: y | The old slot, now shown as `s✝`: the goal mentions it, so Lean cannot remove it. | correct
choice: z | Neither: `rw … at` rewrites statements only, so it refuses to touch a value such as a slot. | misc=rw-at-only-props
feedback: x | Lean never edits a hypothesis. It adds a new one with the rewritten type and removes the old one only when nothing mentions it. The goal mentions the old slot, so the old slot stays.
feedback: y | Right. The new slot gets the name `s`; the old one keeps its place under a name with a dagger, and the goal still talks about it. REASON shows what that does to the next line.
feedback: z | `rw … at` rewrites the type of any hypothesis. `Slot size` contains `size`, so the rewrite goes ahead and produces `s : Slot 8`. The surprise is what happens to the old slot.
```

```commit
id: b
kind: choice
prompt: The context holds `hk : n = 2 * k` and `hn : n + 1 = 9`, and the goal is `2 * k + 1 = 9`. You type `rw [hk] at hn`. What is in the context afterwards, besides `n` and `k`?
choice: x | `hk`, `hn : n + 1 = 9` as before, and a rewritten copy of `hn` beside it. | misc=rw-at-adds-copy
choice: y | `hk` as before, and `hn : 2 * k + 1 = 9`; the old `hn` is gone. | correct
choice: z | `hn : 2 * k + 1 = 9`, and `hk` rewritten as well, to `2 * k = 2 * k`. | misc=rw-at-everywhere
feedback: x | The rewritten fact takes the old name, `hn`, and the old fact is removed, because nothing else mentions it. You never see two copies here.
feedback: y | Right. One `hn`, rewritten, and `hk` untouched. The lab's `fwd` shows the context before and after the step.
feedback: z | `at hn` names the hypotheses to rewrite, and only those. The equation `hk` and the goal stay as they were.
```

## LAB

:::lab proof-theater model=07-equality/examples/RwAtForward caption="What you're looking at: four short proofs that rewrite hypotheses or the goal, step by step, with Lean's own context at each step and a SAFE badge on every step. Step with Next and Previous (or the arrow keys)."
Step through `fwd` first and watch the context, not the goal. Which line changes after `rw [hk] at hn`, and which lines stay as they were? Then step through `fwd_back`, which proves the same statement by rewriting the goal, and `fwd_two`, where one step rewrites two hypotheses.
:::

The Proof Theater's file has no slot. The slot proof runs here as a tree of goals: the solid branch rewrites the goal, `rw [← h]`, and closes it with the slot's own range proof; the dashed branch is commit a's `rw [h] at s`, from `demos/DaggerSlot.lean`, grafted at the goal it acted on, with Lean's own states.

:::tree 07-equality/demos/DaggerFixes dead=07-equality/demos/DaggerSlot@d1
:::

:::reveal a
The old slot, as `s✝`. After `rw [h] at s`, the goal is {{goals 07-equality/demos/DaggerSlot@d1}}: it still names the old slot, now with a dagger, and the dashed branch of the tree ends there. REASON shows the whole context and what goes wrong one line later.
:::

:::misconception M29 src=chapters/07-equality/demos/DaggerSlot.lean
`rw [h] at s` does not edit `s`. It adds a new `s` whose type is rewritten, and it removes the old one only when nothing mentions it. When the goal mentions it, the old one stays, under a name with a dagger.
:::

:::reveal b
`hk` as before, and one `hn`, rewritten. The old `hn` is gone, because nothing else mentioned it.
:::

The context of `fwd` before and after `rw [hk] at hn`:

:::state 07-equality/examples/RwAtForward@a1 both

## REASON

### Forward, with an equation

If you picked "`rw` edited `s` in place", you read `rw [h] at s` as an assignment, the way `x := x + 1` changes a variable in a program. Lean never changes a hypothesis. This lesson shows what it does instead, and why the difference shows up only when the type of a hypothesis mentions the thing you rewrite.

Recall the two directions of a proof from chapter 04. Working **backward** changes what you owe: `apply` replaces the goal ({{lesson 04-03}}). Working **forward** changes what you have: `have` adds a fact to the context ({{lesson 04-04}}). `rw` fits both. On the goal it is a backward move: `rw [← hk]` turns the goal into one you can close. (`←` is read "from right to left" and typed `\l`: the equation is used to replace its right side by its left side, {{lesson 07-02}}.) With `at hn` it is a forward move: it turns a fact you hold into the fact you need.

The lab's `fwd` and `fwd_back` prove one statement both ways. `fwd` rewrites the fact `hn` until it is the goal; `fwd_back` rewrites the goal until it is `hn`. Both are one rewrite and one `exact`. Which one reads better depends on where the clutter is: rewrite the side that has the name you want to get rid of.

### A new hypothesis, under the old name

Look at the state after `rw [hk] at hn` again. Lean did three things:

1. It built a new hypothesis whose statement is the rewritten one. Its proof comes from the old `hn` and from `hk`: the same find-and-replace argument as on the goal, run on a hypothesis.
2. It gave the new hypothesis the old name, `hn`.
3. It tried to remove the old hypothesis. Removal succeeds when nothing left in the context or the goal mentions it. Nothing mentions the old proof of `n + 1 = 9`, so it went, and you see one `hn`.

That is why commit b has no copy, and why `hk` is unchanged: `at hn` lists the hypotheses to rewrite, and nothing else is touched. You may list several. In `fwd_two`, one step rewrites `h1` and `h2` with the same equation, and leaves `h` and the goal alone:

:::state 07-equality/examples/RwAtForward@a4 both

Every step in the lab carries the SAFE badge. A SAFE step keeps every provable goal provable ({{lesson 04-03}}). Rewriting with an equation you have proved is SAFE, on the goal or on a hypothesis: you can always rewrite back, so nothing is lost. A SAFE step can still be useless, or leave a mess. The next section shows the mess.

### When the old one cannot go: the dagger

Here is the proof of commit a that rewrites the slot (`demos/DaggerSlot.lean`):

```lean src=chapters/07-equality/demos/DaggerSlot.lean
theorem index_lt_eight (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  rw [h] at s -- @at d1 -- @safe
  exact s.inRange -- @at d2 -- @safe
```

`s.index` is the slot's index, and `s.inRange` is its proof that `s.index < size`. The plan looks sound: make `s` a slot of an 8-place buffer, then hand over its range proof. Here is the state after the rewrite:

:::state 07-equality/demos/DaggerSlot@d1 after

Read it line by line. The new `s : Slot 8` is there. The old slot is there too, as `s✝ : Slot size`. Lean tried to remove it, as in the last of the three moves, and could not: the goal mentions it. The goal was `s.index < 8` about the old slot, and rewriting the context does not change the goal. The name `s` now belongs to the new slot, so the display marks the old one with the dagger `✝`, read "inaccessible name" and typed `\dag`, as in {{lesson 04-01}}. You cannot type that name.

:::figure I55 caption="What you're looking at: the context before and after rw [h] at s. The old slot is still there, renamed with a dagger, because the goal uses it; the new slot sits beside it, and the goal ignores it." misread="the old hypothesis was edited"

The step was still SAFE: the old slot and its proof are in the context, and the goal did not change. But the slot you can name is not the slot the goal is about. Lean reports that on the next line:

:::read-the-error 07-equality/demos/DaggerSlot
- Lean underlines the `exact` line, line {{fact 07-equality/demos/DaggerSlot first_error_line}}. The rewrite on the line before raised no error.
- After "has type" comes the statement of the term you handed over: `s.inRange` is a proof about the new slot `s`. After "but is expected to have type" comes the goal, which is about `s✝`. The two statements differ only in which slot they name.
- The cause is one line up: `rw [h] at s` built a second slot, and the goal stayed with the first one.
- The fix deletes the `rw … at s` line: leave the slot alone and change the goal instead, until it matches the range proof the slot already carries. The next section shows two ways to do it.
:::

:::familiar code
A type that mentions a value is common in typed code. `[u8; 8]` in Rust and `std::array<int, 8>` in C++ put a length in the type, and an array of 8 is not an array of 16. `Slot 8` and `Slot size` differ in the same way. The equation `h` is a proof, not a definition, so Lean cannot compute `size` to `8` on its own; it rewrites only where you tell it to.
:::

### Two ways out

The slot's own proof says `s.index < size`. The goal says `s.index < 8`. Change the goal, not the slot. `h` says `size = 8`; used from right to left, it replaces `8` by `size`, and then `s.inRange` fits (`demos/DaggerFixes.lean`):

```lean src=chapters/07-equality/demos/DaggerFixes.lean
example (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  rw [← h]
  exact s.inRange
```

The second way is a term, and it brings this lesson's new notation. `h ▸ e`, where `▸` is read "rewrite with" and typed `\t`, takes a proof `e` and an equation `h`, and rewrites the statement of `e` with `h` until it matches the goal. Here is the goal it must match, from a tactic version in `demos/DaggerFixes.lean`:

:::state 07-equality/demos/DaggerFixes@x1 before

`s.inRange` proves `s.index < size`; `h` says `size = 8`; so `h ▸ s.inRange` proves `s.index < 8`:

```lean src=chapters/07-equality/demos/DaggerFixes.lean
theorem via_subst (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 :=
  h ▸ s.inRange
```

`▸` is notation. Lean elaborates it to `Eq.rec`, the basic rule for using an equation, the same rule that the library's {{name Eq.subst}} ({{lesson 07-02}}) is built on. Printed without notation:

```lean src=chapters/07-equality/demos/DaggerFixes.lean
/--
info: theorem DaggerFixes.via_subst : ∀ (size : Nat), Eq size 8 → ∀ (s : Slot size), LT.lt s.index 8 :=
fun size h s => Eq.rec s.inRange h
-/
#guard_msgs in
set_option pp.notation false in
#print via_subst
```

`▸` also tries the equation in both directions: with `h : 8 = size` instead, `h ▸ s.inRange` proves the same goal (the same file). Neither way out touches `s`, so no second slot appears. The rule to take away: when a hypothesis is a value whose type mentions the number you want to replace (a slot, a residue, an array of length `n`), rewrite the goal or the proof, not the value. ({{lesson 21-02}} adds `subst`, which replaces a variable everywhere at once, values included, when one side of the equation is a variable that does not occur in the other side, as `size` is in `h : size = 8`.)

:::deeper
Why not copy the slot's proof into a plain hypothesis and rewrite that? `have hs := s.inRange` gives `hs : s.index < size`, a statement with no value in front of the colon, and `rw [h] at hs` looks as if it would produce the goal. Lean refuses (`demos/DaggerFixes.lean`, pinned by `#guard_msgs`); the message starts:

```lean src=chapters/07-equality/demos/DaggerFixes.lean
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => s.index < _a
Error: Application type mismatch: The argument
  s
has type
  Slot size
but is expected to have type
  Slot _a
in the application
  s.index
```

The **motive** is the statement with a hole `_a` where each `size` was. `rw` finds every `size`, and one of them is hidden: `s.index` is the field `index` of a `Slot size`, and Lean records that `size` inside the term `s.index`. Put `_a` there too, and the term asks for the index of a `Slot _a` while it holds a `Slot size`. The statement with the hole does not type-check, so `rw` stops.

The hidden `size` is enough on its own, and the goal is no shelter. `demos/HiddenSizeMotive.lean` pins the same refusal for `hs : s.index = 15`, which shows no `size` at all, and again for `rw [h, hs]` on the goal `s.index + 1 = size`: the goal still holds `s.index`, so a rewrite of `size` there trips over the hidden one too. The rule: a rewrite of `size` fails wherever the target still contains `s.index`. In `rw [← h]` above, the goal's `8` is what gets replaced, and nothing hides an `8`.
:::

### rwa: rewrite, then look

`rwa [hk] at hn` rewrites `hn` as `rw [hk] at hn` does, then closes the goal with `hn` itself: the rewritten `hn` must be the goal, compared up to computation, as `exact hn` would compare it. In the lab's `fwd_rwa` one line does the work of two:

```lean src=chapters/07-equality/examples/RwAtForward.lean
theorem fwd_rwa (n k : Nat) (hk : n = 3 * k) (hn : n + 2 = 14) : 3 * k + 2 = 14 := by
  rwa [hk] at hn -- @at a3 -- @safe
```

After it, {{fact 07-equality/examples/RwAtForward#a3 goals_after}} goals are open. `rwa` looks at no other hypothesis, unlike {{tactic assumption}} ({{lesson 04-03}}). Below, `h2` is exactly the goal, but the rewritten `h1` is not, and Lean says so (`demos/RwaUsesItsHypothesis.lean`):

```lean src=chapters/07-equality/demos/RwaUsesItsHypothesis.lean
/--
error: Type mismatch: The rewritten hypothesis
  h1
has type
  b + 1 = 5
but is expected to have type
  b = 7
-/
#guard_msgs in
example (a b : Nat) (h : a = b) (h1 : a + 1 = 5) (h2 : b = 7) : b = 7 := by
  rwa [h] at h1
```

So name the hypothesis that the rewrite turns into the goal.

### The buffer slot and the clock residue

Both examples hold two equations and a value whose type mentions a number. Each first rewrites one equation with the other, forward, with `rw … at`; that is harmless, because nothing mentions the equation it rewrites. Then it rewrites the goal, not the value.

:::familiar math
For `n ≥ 1`, a class in ℤ/nℤ has a least non-negative representative: a number `val` with `val < n`. This course defines a structure `Residue n` with a field `val` and a proof `lt : val < n` (Lean's library has its own version, `Fin n`); `Residue 0` is empty, as no `val` is below 0. Like an element of ℤ/nℤ, a residue carries its modulus in its type: a residue modulo 12 and a residue modulo 24 belong to different types, even when both have the value 5.
:::

:::two-handed code name="the buffer slot"
A ring buffer takes its size from a configuration value `cap`, and the configuration says `cap = 8`. Every slot's index is below 8 (`examples/RingSlot.lean`, with the same `Slot` structure):

```lean src=chapters/07-equality/examples/RingSlot.lean
theorem index_lt_eight (cap size : Nat) (hcap : cap = 8) (h : size = cap) (s : Slot size) :
    s.index < 8 := by
  rw [hcap] at h -- @at b1 -- @safe
  rw [← h] -- @at b2 -- @safe
  exact s.inRange -- @at b3 -- @safe
```

`rw [hcap] at h` turns `h` into `size = 8`. Nothing mentions `h`, so the old one goes, with no dagger. Then `rw [← h]` turns the goal into {{goals 07-equality/examples/RingSlot@b2}}, which is the slot's own range proof.
:::

:::two-handed math name="the clock residue"
A day has `n = 2 * k` hours, and a clock face has `k = 12`. Every residue modulo the day is below `2 * 12` (`examples/ClockDay.lean`):

```lean src=chapters/07-equality/examples/ClockDay.lean
theorem val_lt_day (k n : Nat) (hk : k = 12) (hn : n = 2 * k) (r : Residue n) :
    r.val < 2 * 12 := by
  rw [hk] at hn -- @at m1 -- @safe
  rw [← hn] -- @at m2 -- @safe
  exact r.lt -- @at m3 -- @safe
```

`rw [hk] at hn` turns `hn` into `n = 2 * 12`; it is a plain equation, so no dagger. Then `rw [← hn]` turns the goal into {{goals 07-equality/examples/ClockDay@m2}}, which is the bound `r.lt` that every residue carries.
:::

In the buffer slot, rewriting the slot itself after the first step is exactly `demos/DaggerSlot.lean`, dagger included. The plain equations can be rewritten freely; the values cannot.

:::paper
The buffer slot, as you would write it. The configuration gives cap = 8, and the buffer's size is cap, so size = 8. Hence the claim "the index of s is below 8" is the claim "the index of s is below size". That holds because s is a slot of the buffer: a slot's index is below the buffer's size by definition.
:::

:::not-proved
The buffer slot and the clock residue take their equations as hypotheses. They do not show that the configuration really sets `cap = 8`, or that the buffer code builds its slots correctly: a slot's range proof is checked when the slot is built, and the theorem only reads it. Nothing here is about wrap-round arithmetic or adding residues. Axioms of the buffer slot: {{fact 07-equality/examples/RingSlot axioms}}; of the clock residue: {{fact 07-equality/examples/ClockDay axioms}}.
:::

:::from-code
The dagger is the proof-state version of a refactoring that changes a type-level constant while old values still carry the old type. New code gets the new type; old references keep the old one; the type checker complains where the two meet. The fix is the same in both worlds: change the expectation, here the goal, instead of forging a second value.
:::

:::from-math
On paper, "since n = 12" substitutes everywhere at once, so you never notice that an element of ℤ/nℤ carries its modulus. `rw` substitutes only where you say; `subst` ({{lesson 21-02}}, on the software path) does the paper's global substitution, when one side of the equation is a variable. Rewriting `r` gives an element of a different type, `Residue 12`; the old `r` does not move, and a statement about `r` is still a statement about the old element. Rewriting the goal moves the statement to where `r` already lives.
:::

## IN YOUR EDITOR

Open `chapters/07-equality/examples/RwAtForward.lean` and put the cursor at the end of the `rw [hk] at hn` line of `fwd`. The Infoview shows:

:::state 07-equality/examples/RwAtForward@a1 after

Move the cursor to the line before and compare: only the `hn` line changes. Then open `chapters/07-equality/demos/DaggerSlot.lean`, put the cursor at the end of the `rw [h] at s` line, and find the dagger. Check this lesson's exercises from the repository root:

```sh
./prove check 07-03
```

To check the worked file on its own, run `./prove check chapters/07-equality/examples/RwAtForward.lean`. You should see:

:::expected 07-equality/examples/RwAtForward

## PRACTICE

**Warm-up** (`07-03-ex1`): one worked rewrite of a hypothesis, then three faded ones: the same move, the same in one `rwa` line, and three equations on one hypothesis.

**Core, code** (`07-03-ex2`): two facts about a slot of a ring buffer whose size is given by an equation. Rewrite the goal, not the slot.

**Core, math** (`07-03-ex2m`): two facts about a residue modulo `n`, with `n = 12`. Rewrite the goal, not the residue.

Do either Core variant; both count.

**Read the proof state** (`07-03-st`, off the clock): a teammate rewrote a slot and got a type mismatch. Name the line that left the goal behind, then prove the statement.

:::exercises

## EXPLAIN IT

Open `chapters/07-equality/NOTES.md` (run `./prove notes 07` first if it does not exist yet) and answer the three prompts under 07-03, about the Core exercise you did (`07-03-ex2` or `07-03-ex2m`).

Compare your answers with "07-03 check your explanation" in `chapters/07-equality/HINTS.md`.

## CARDS

```card
id: 07-03-a
q: `rw [h] at s` left `s✝` in the context. What happened, and what do you do?
a: `rw … at` made a new `s` with the rewritten type and could not remove the old one, because the goal (or another hypothesis) mentions it; the old one shows as `s✝`. Rewrite the goal instead (`rw [← h]`), or carry the proof across with `h ▸ …`.
```

```card
id: 07-03-b
q: What does `rwa [h] at hp` do?
a: It rewrites the statement of `hp` with `h`, then closes the goal with `hp` itself, compared up to computation. If the rewritten `hp` is not the goal, it fails with "The rewritten hypothesis …", even when another hypothesis is the goal.
```
