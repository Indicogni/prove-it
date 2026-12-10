---
id: 40-03
title: Motives
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [generalize, subst, conv]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 40-dependent-types/examples/TwoValues
figures: [I31, I4003]
recall: [07-03-a, 40-02-a, 07-02-b]
skills: [abstraction, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `rw [h] at s` does when the goal still mentions `s` ({{lesson 07-03}}), why `head` needs no case for the empty vector ({{lesson 40-02}}), and how to check an assistant's summary of a rewrite that failed ({{lesson 07-02}}). The first returns in a new form today. The second is the same unification of lengths that `cases` needs, and today you meet a length it cannot unify. The third is the habit this lesson trains: read the message Lean prints, not a story about it.

## COMMIT

`xs : Vec Nat n` is a batch of `n` sensor readings ("a vector of n naturals"), `h : n = 2` says the batch holds two readings, and the goal is `xs.toList.length = 2`: the batch, turned into a list by `toList`, has length two. The chapter's README showed that `rw [h]` on this goal fails. Suppose you rewrite the hypothesis `xs` instead.

```commit
id: a
kind: choice
prompt: In this state you type `rw [h] at xs`, with `h : n = 2`. Afterwards, which vector does the goal `xs.toList.length = 2` talk about?
choice: y | The old one, now printed `xs✝`; a new `xs : Vec Nat 2` sits beside it, and the goal does not use it. | correct
choice: x | The new one: `rw … at xs` changed the type of `xs` to `Vec Nat 2`, and the goal follows it. | misc=M29
choice: z | Neither: Lean refuses `rw [h] at xs` with the same motive error as `rw [h]`, so the state is unchanged. | misc=motive-blocks-any-rewrite
feedback: x | `rw [h] at xs` does not edit `xs` ({{lesson 07-03}}). It builds a new hypothesis with the rewritten type. The goal was written about the old `xs`, and a goal is never rewritten by a step `at` something else.
feedback: z | Rewriting inside the type of `xs` gives `Vec Nat 2`, a fine type, so Lean accepts it. The trouble is elsewhere, and the lab shows it.
```

The second question starts from the original state, where `rw [h]` failed.

```commit
id: b
kind: choice
prompt: After `rw [h]` failed, you try `rw [← h]`, which rewrites the other way: every `2` in the goal becomes `n`. What happens?
choice: x | It fails: `rw [← h]` must also cut out the `n` hidden inside `xs.toList`, so it meets the same error. | misc=rw-direction-irrelevant
choice: z | It succeeds and closes the goal: both sides then end in `n`, and `rw` finishes with `rfl`. | misc=rw-backwards-closes
choice: w | It fails: after that error, Lean refuses every rewrite with `h` on this goal until the goal changes. | misc=M36
choice: y | It succeeds and leaves the goal `xs.toList.length = n`. | correct
feedback: x | The two directions cut out different things. `rw [← h]` looks for `2`; the `n` inside `xs.toList` is not a `2`, so it is left where it is, and nothing whose type mentions the cut-out term is cut.
feedback: z | The rewrite succeeds, but `rw` closes a goal only when `rfl` does, and `xs.toList.length = n` does not hold by computation for an unknown `xs`. A lemma about the length of `toList` closes it.
feedback: w | A failed `rw` changes nothing and leaves no mark on the goal. The error was about the term that one rewrite had to build; `rw [← h]` builds a different term.
```

## LAB

The lab ran six first moves on the original goal, in Lean, and recorded what each one did. Find `rw [h] at xs` first and check commit a, then try the others.

:::lab tactic-predictor model=40-dependent-types/examples/TwoValues caption="What you're looking at: the goal xs.toList.length = 2 with h : n = 2, and six first moves Lean ran on it; each shows the new goal or Lean's message."
Before each move, say whether it fails, makes progress, or leaves a goal that no longer says what you need.
:::

:::reveal a
The old one. `rw [h] at xs` succeeds, and the context now holds two vectors (`demos/RwAtKeepsOld.lean`; REASON shows the state). The new `xs : Vec Nat 2` is a fresh hypothesis. The old one, renamed `xs✝` ("xs dagger"; you cannot type the name), stays, because the goal still talks about it. Nothing connects the two, so the new `xs` cannot help with the goal. The lab marks this move a dead end: Lean accepted it and the state changed, but the goal is no closer.
:::

:::misconception M29 src=chapters/40-dependent-types/demos/RwAtKeepsOld.lean
`rw [h] at xs` does not edit `xs`. It adds a hypothesis with the rewritten type, and when the goal (or another hypothesis) mentions the old `xs`, the old one stays, shown as `xs✝`. With a type that mentions the rewritten term, this happens whenever the goal uses the value: use `cases h` instead, which changes the old `xs` itself.
:::

:::reveal b
It succeeds and leaves a goal. After `rw [← h]` the goal is {{goals 40-dependent-types/demos/RewriteBackwards@b1}}, and the lemma `toList_length` closes it (`demos/RewriteBackwards.lean`). The other direction replaces `2`, and nothing in the goal has a type that mentions `2`. In the lab, `cases h` and `rw [toList_length]` made progress too, and `simp only [h]` failed.
:::

## REASON

### What `rw` builds

Back to the chapter's opening goal: `rw [h]` with `h : n = 2` fails on `xs.toList.length = 2`, a goal that does not show `n`. `rw` works on the term, not the printed text ({{lesson 07-02}}).

:::familiar code
If your path took {{lesson 21-05}}, you have met this recipe; skim to the message. Here it is, for `rw [h]` with `h : a = b` on a goal `e`:

1. Find every `a` in `e`, including those the display hides.
2. Cut each one out, leaving a hole. The goal with holes is a function `m`: give it a value, and it fills every hole with it; `m a` is `e`.
3. {{name congrArg}} turns `a = b` into `m a = m b`. Then `Eq.mpr` turns that equation and a proof of `m b` into a proof of `m a`, which is `e`:

```lean
/-- info: @Eq.mpr : {α β : Sort u_1} → α = β → β → α -/
#guard_msgs in
#check @Eq.mpr
```

Read it as: from `α = β` and a proof of `β`, a proof of `α`.
:::

The function `m` is the **motive** of the rewrite: the goal, seen as a statement about the thing you are changing. The word comes from type theory (C. McBride, ["Elimination with a Motive"](https://doi.org/10.1007/3-540-45842-5_13), TYPES 2000, LNCS 2277, 2002); `cases` and `induction` build motives too. The second step can fail: the function with holes must be a well-typed term. Lean's message prints the motive and says which part does not typecheck:

:::read-the-error 40-dependent-types/demos/HiddenIndex
- Lean underlines `h` inside `rw [h]`, on line {{fact 40-dependent-types/demos/HiddenIndex first_error_line}}: the equation it could not use.
- The line under "motive is not type correct" is the motive. `fun _a =>` is read "the function that takes `_a` to"; `_a` is the hole, and the body shows none because it sits in an argument the display hides.
- "Application type mismatch" says where the motive breaks: `toList` expects a vector of length `_a`, and `xs` has length `n`, so `xs` fits only when the hole is filled with `n`.
- "Explanation" is the recipe above in Lean's words. Of the "Possible solutions", `occs` (which occurrences to replace) cannot help, since the only `n` is the hidden one, and `simp` fails here; the rest of this lesson says which tool fits.
:::

:::misconception M36 src=chapters/40-dependent-types/demos/HiddenIndex.lean
"Motive is not type correct" does not mean Lean is broken or your equation false. Something in the goal has a type that mentions the term you are rewriting, so the goal with that term cut out is not a well-typed statement; the rest of the message names it.
:::

### Where `n` hides

The demo asks Lean to print the goal with every argument shown (`set_option pp.explicit true`; "pp" stands for pretty printer):

```lean
/-- info: fun n xs => @List.length Nat (@Vec.toList Nat n xs) : (n : Nat) → Vec Nat n → Nat -/
#guard_msgs in
set_option pp.explicit true in
#check fun (n : Nat) (xs : Vec Nat n) => xs.toList.length
```

`@Vec.toList Nat n xs` is `xs.toList` with its hidden arguments written out: the type of the values and the length. That `n` is what `rw` cut out. The motive then claims "`xs` is a vector of length `_a`" for every `_a`, which is false: Lean refuses to write a term that does not make sense.

:::figure I31 caption="What you're looking at: the goal and the type of xs, tied by a string through their shared n; rw [h] snaps it, cases h moves n everywhere at once, rw [← h] never touches it." misread="the rewrite equation is wrong"

On every path there is a cure ({{lesson 21-05}} used `subst`, if your path took it): `cases h` on an equation whose one side is a local variable replaces that variable everywhere at once, in the goal and in every type in the context. After `cases h` in `examples/TwoValues.lean`:

:::state 40-dependent-types/examples/TwoValues@t1 after

`n` is gone and `xs : Vec Nat 2`; the file's lemma `toList_length` closes the goal.

### Two kinds of dependency

A motive breaks when something in the goal has a type that mentions the term you cut out. That something is either a proof or a value, and the tools differ.

**A proof mentions the term.** In `demos/ProofMentionsIndex.lean` a position of a vector is a number packed with its proof of being in range, `⟨i, hi⟩` with `hi : i < n`, and `h : i = j`:

{{output 40-dependent-types/demos/ProofMentionsIndex}}

The motive puts `_a` where `i` was, and `hi` still proves `i < n`, not `_a < n`. But any two proofs of `j < n` are equal ({{lesson 21-02}} or {{lesson 40-00}}, whichever your path took). So a tool may swap `hi` for a proof of `j < n` and lose nothing. `simp only [h]` does that, and closes this goal; `cases h` followed by `rfl` closes it too, since `cases` replaces `j` by `i` everywhere and both sides become the same term (`demos/ProofMentionsIndexFixed.lean`).

**A value's type mentions the term.** In the hook, the thing that mentions `n` is `xs`, a vector, and no other vector can stand in for it. `simp` has nothing it may swap:

{{output 40-dependent-types/demos/SimpCannotReachIndex}}

Four routes remain:

- **Replace the variable everywhere at once.** `cases h` needs one side of `h` to be a local variable, here `n`; every type that mentions it changes in the same step.
- **Rewrite the side nothing depends on.** `rw [← h]` cuts out `2`, and nothing in the goal has a type that mentions `2`.
- **Prove a lemma first.** `rw [toList_length]` turns the goal into {{goals 40-dependent-types/examples/TwoValues@l1}}, with no vector left in it; `exact h` finishes.
- **Rewrite only where you point** (read only for now). `conv => …` ("conversion mode") rewrites inside a chosen part of the goal only. The grader does not accept the words inside `conv` yet, so the preview below is for reading.

:::preview
In `demos/ConvOneSide.lean` the goal shows `n` at the end and hides it in `xs`. `rhs` ("right-hand side") selects the visible one:

```lean
theorem length_matches {n : Nat} (xs : Vec Nat n) (h : n = 2) (hlen : xs.toList.length = 2) :
    xs.toList.length = n := by
  conv => rhs; rw [h] -- @at c1
  exact hlen -- @at c2
```

After the `conv` line the goal is {{goals 40-dependent-types/demos/ConvOneSide@c1}}: the hidden `n` was never cut out.
:::

The same choice, once on a buffer and once on polynomial coefficients:

:::two-handed code name="a buffer of known size"
A buffer `buf` holds `cap` readings, and the configuration says `h : cap = 4`. Is its list ever empty? `cap` hides in the type of `buf`, a value, so replace it everywhere at once:

```lean
theorem buffer_nonempty {cap : Nat} (buf : Vec Nat cap) (h : cap = 4) : buf.toList ≠ [] := by
  cases h -- @at k1
  cases buf with -- @at k2
  | cons a rest => simp [Vec.toList]
```

After `cases h` the goal is {{goals 40-dependent-types/examples/BufferOfKnownSize@k1}}; a buffer of length four is built only by `cons`, so `cases buf` lists only that constructor ({{lesson 40-02}}).
:::

:::two-handed math name="equal positions"
`c` holds the coefficients of a polynomial `c₀ + c₁x + c₂x² + …`, and `c.get ⟨i, hi⟩` is the one at position `i`. If `d` divides it and `i = j`, then `d` divides the one at `j`: on paper, one substitution. In Lean, `i` also sits in the type of the proof `hi`, the proof kind, and `simp only` handles it inside the hypothesis:

```lean
theorem dvd_coeff_of_eq {n d : Nat} (c : Vec Nat n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) (hd : d ∣ c.get ⟨i, hi⟩) : d ∣ c.get ⟨j, hj⟩ := by
  simp only [h] at hd -- @at e1
  exact hd -- @at e2
```

`simp only [h] at hd` rewrites `i` to `j` in `hd` and builds a new range proof; the state after it follows the two examples.
:::

In the equal-positions example, after `simp only [h] at hd`:

:::state 40-dependent-types/examples/EqualPositions@e1 after

The `⋯` is the proof of `j < n` that `simp` built in place of `hi`. It is not `hj`, and `exact hd` still fits, because proofs of the same fact are equal.

### `rw … at` and the copy it leaves

:::fold Write something before opening: commit a rewrote `xs` itself. What did the context hold afterwards, and why did that rewrite succeed?
Here is the state after `rw [h] at xs`:

{{goals 40-dependent-types/demos/RwAtKeepsOld@r1}}

Two vectors, and the goal still mentions the old one, `xs✝`. The rewrite succeeds because it rewrites only the type of `xs`, `Vec Nat n`, and `Vec Nat _a` is a type for every `_a`: nothing in that type needs `n` to be `n`.
:::

### The motive of `cases`, and `generalize`

`cases` builds a motive too. To split `xs : Vec α (n + m)`, it must solve `n + m = 0` for `nil` and `n + m = k + 1` for `cons`. It can when one side is a variable, or when both sides compute to constructor forms (`0`, `k + 1`). `n + m` is neither: it is not a variable, and it does not compute, because `m` is unknown.

{{output 40-dependent-types/demos/CasesNeedsVariable}}

(`n.add m` is `n + m` written as a function call.) The fix is the one {{lesson 08-04}} used for induction: make the statement about a variable. {{tactic generalize}} does it. `generalize hk : n + m = k at xs` replaces `n + m` by a new variable `k` in the type of `xs`, and keeps the equation as `hk`:

:::state 40-dependent-types/examples/MergedBatch@g1 after

:::figure I4003 caption="What you're looking at: generalize replaces the index n + m of xs by a new variable k and keeps hk : n + m = k, tying the two, so that cases xs can take the vector apart." misread="`generalize` forgets what the expression was"

Now `cases xs` works. In the `nil` case, `hk` says `n + m = 0`, which contradicts `h : 0 < n + m`, so `omega` closes it:

:::state 40-dependent-types/examples/MergedBatch@g3 before

Leave out the name `hk :` and `generalize` keeps no equation. The `nil` case then has nothing that clashes with `h`, and `omega` fails (`demos/GeneralizeForgets.lean`).

:::fold Write something before opening: in the nil case, the goal says the empty vector's list is not empty. Is that goal true? Why can the case still be closed?
The goal on its own is false: the empty vector's list is `[]`. The case is closed because its hypotheses cannot all hold: `hk` says `n + m = 0` and `h` says `0 < n + m`. A case whose hypotheses contradict each other proves anything ({{lesson 05-03}}). That is why the name `hk` matters: without it the contradiction is gone, and so is the proof.
:::

:::paper
Let the merged batch have length n + m > 0, and let k = n + m, remembering the equation. A vector of length k is empty, and then n + m = k = 0, contradicting n + m > 0; or it is a value in front of a shorter vector, and then its list starts with that value, so it is not empty.
:::

**List every place the expression occurs.** `generalize hk : n + m = k at xs` changes the type of `xs`, and the goal with it, because the goal mentions `xs`. It leaves alone every hypothesis you did not name after `at`. In `merged_nonempty` that is harmless: `h : 0 < n + m` stays as it was, the goal does not use it, and `omega` reads it next to `hk`. It breaks when the goal uses such a hypothesis. In `demos/GeneralizeOnePlace.lean`, `xs.first h` is the first reading of a batch, and it takes the proof `h : 0 < n + m` that the batch is not empty, so the goal `xs.first h ∈ xs.toList` uses both `xs` and `h`:

{{output 40-dependent-types/demos/GeneralizeOnePlace}}

The first line under the error is the goal `generalize` tried to build. In it `xs` has length `k`, but `h` still says `0 < n + m`, and `first` on a batch of length `k` needs a proof of `0 < k`. A proof about one number is handed over where a proof about another is needed, so the result is not type correct, and Lean refuses the step. The fix is to name every hypothesis that mentions the expression, so that all of them change together: `generalize hk : n + m = k at xs h` (`demos/GeneralizeEveryPlace.lean`), after which `cases xs` goes through as before. Before you write a `generalize`, read the context and list after `at` each hypothesis whose type contains the expression.

### Which tool for which dependency

| What mentions the term | Example in `demos/` | Tools that work |
|---|---|---|
| a proof (`hi : i < n`) | `ProofMentionsIndex` | `simp only [h]`, `cases h` |
| a value's type (`xs : Vec Nat n`), `n` a variable | `HiddenIndex` | `cases h` (or `subst h` if you met it in 21-05), `rw [← h]`, a lemma first; `conv` on the safe part (read only for now) |
| a value's type, the index an expression (`Vec α (n + m)`) | `CasesNeedsVariable` | `generalize hk : n + m = k at xs`, then `cases`; add after `at` every other hypothesis that mentions `n + m` (`at xs h`) |
| nothing | any goal of chapter 07 | `rw [h]` |

:::not-proved
`merged_nonempty` assumes `h : 0 < n + m`; without it the statement is false, since two empty batches merge into an empty one. It says nothing about which reading comes first. `two_values` and `buffer_nonempty` hold under their equations only and say nothing about a batch of another size. Axioms of `MergedBatch`: {{fact 40-dependent-types/examples/MergedBatch axioms}}; of `TwoValues`: {{fact 40-dependent-types/examples/TwoValues axioms}}.
:::

:::from-code
A rename refactoring in an editor refuses to rename a variable when some declared type elsewhere depends on it and would stop matching. `rw` is that refactoring with the same check: it renames every occurrence it can find, and refuses when a typed value would be left with a type that no longer matches. `cases h` changes the declaration itself, so every use moves with it.
:::

:::from-math
On paper, substituting equals for equals is done everywhere at once: in the statement and in every object it mentions, so that "let n = 2" changes the batch of n readings into a batch of 2 at the same time, and the reader checks that the result still makes sense. `rw` substitutes in the goal only, and first abstracts the goal into a function of the term it replaces; that function must make sense on its own. `cases h` on `h : n = 2` is the paper move: "let n be 2 throughout".
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/MergedBatch.lean` and put the cursor at the end of line {{fact 40-dependent-types/examples/MergedBatch#g1 line}}, the `generalize` line. The Infoview shows:

:::state 40-dependent-types/examples/MergedBatch@g1 after

Move the cursor to the line before and compare: `xs` had length `n + m`; now it has length `k`, and `hk` remembers what `k` was. Then check this lesson's exercises from the repository root:

```sh
./prove check 40-03
```

To check the worked file on its own, run `./prove check chapters/40-dependent-types/examples/MergedBatch.lean`. You should see:

:::expected 40-dependent-types/examples/MergedBatch

## PRACTICE

**Warm-up** (`40-03-ex1`): three blank proofs, one for each kind of dependency: two slots of a batch with equal numbers (a proof mentions the term), a batch of 3 listed twice (a type mentions it), and a batch of two readings per sensor (an index that is an expression). `simp_all` and `grind` are turned off, and the third proof must use `generalize`.

**Core, code** (`40-03-ex2`): write `Vec.last`, the newest reading of a buffer, from its description, write the statement "it returns the reading pushed last" yourself, and prove what `last` does, including on a buffer whose size comes from the configuration.

**Core, math** (`40-03-ex2m`): write `Vec.coeff`, the coefficient of a polynomial at a position that carries its own range proof, write the statement "a new constant term in front moves every coefficient up one position" yourself, and prove that equal positions give equal coefficients and that the constant term is at most the sum of the coefficients.

Do either Core variant; both count.

**Read the proof state** (`40-03-st`, off the clock): a teammate started a proof with `generalize` and `cases`. Read what each state holds, then finish both cases.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-03, about the Core exercise you did (`40-03-ex2` or `40-03-ex2m`).

Compare your answers with "40-03 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-03-a
q: What is the motive of a rewrite, and when is it not type correct?
a: The goal with every occurrence of the rewritten term cut out, as a function of a new value (`fun _a => …`). It is not type correct when something in the goal has a type that mentions the term, such as `xs : Vec Nat n` used inside the goal or a proof `hi : i < n`: filled with an arbitrary `_a`, that something no longer fits.
```

```card
id: 40-03-b
q: `rw [h]` with `h : n = 2` fails on `xs.toList.length = 2`, and Lean prints "motive is not type correct … Application type mismatch: The argument xs has type Vec Nat n but is expected to have type Vec Nat _a" (`demos/HiddenIndex.lean`). An assistant summarises: "The rewrite failed because `h` is false; check your hypothesis." Is the summary accurate?
a: No. The message never judges `h`. It says the goal with `n` cut out would use `xs`, a vector of length `n`, as a vector of length `_a`. The dependency is in the type of `xs`; `cases h`, `rw [← h]` or a lemma such as `toList_length` gets past it.
```
