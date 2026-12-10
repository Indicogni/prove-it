---
id: 07-05
title: Proofs by calculation, and a first arithmetic closer
minutes: 45
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [calc, omega]
constructs: [Nat.add_mul, List.length, List.append_nil, List.append_assoc, List.length_append]
requires: []
lens: both
lab: proof-theater
lab_model: 07-equality/examples/SquareOfSum
figures: [I46, I47]
recall: [07-02-a, 07-01-b, 03-04-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson builds on {{lesson 07-02}}, {{lesson 07-01}} and {{lesson 03-04}}: rewriting with a proven equation, what Lean computes by itself, and a direct proof, where every step follows from a hypothesis or a named fact. This lesson strings rewrites into chains, so all three matter.

## COMMIT

This lesson brings two new tools. The first is `calc`, a way to write a chain of equations, one link after another, the way you would on paper. The second is `omega`, a tactic that settles some arithmetic facts about natural numbers and integers without your help. Before you meet either, predict how they behave.

```commit
id: a
kind: choice
prompt: The tactic `omega` proves `3 * (a + b) = 3 * a + 3 * b`. Does it also prove `x * y = y * x` for natural numbers `x` and `y`?
choice: x | Yes: it knows the rules of arithmetic, and multiplication commutes. | misc=M46
choice: z | No: it works on integers only, and `x` and `y` are natural numbers. | misc=omega-ints-only
choice: y | No: it treats `x * y` and `y * x` as two unrelated unknowns (it knows only that each is at least 0). | correct
feedback: x | `omega` knows a fixed set of facts: adding, subtracting, comparing, and multiplying or dividing by a number written in the goal. A product of two unknowns is outside that set, so it cannot use the rule that multiplication commutes.
feedback: y | Right. Each product of two unknowns is, to `omega`, one more unknown number, about which it knows only that it is at least 0. `x * y` and `y * x` become two unrelated unknowns, so it cannot show they are equal.
feedback: z | `omega` works on `Nat` as well as `Int`: it turns natural numbers into integers itself, which is the arrow `↑` in its messages. What stops it is the product of two unknowns.
```

```commit
id: b
kind: choice
prompt: A `calc` chain for the goal `a + b + c = c + b + a` has two links, each with a correct reason. They lead from `a + b + c` to `c + (a + b)`, then to `c + (b + a)`, and the chain stops there. What does Lean do?
choice: y | Reports an error: the step from `c + (b + a)` to `c + b + a` is left as a goal nobody proved. | correct
choice: x | Accepts the proof: `c + (b + a)` and `c + b + a` are equal, so the chain has reached the goal. | misc=M32
choice: z | Accepts the proof with a warning that the last step is missing. | misc=failed-link-is-warning
feedback: x | They are equal, but only by a law of addition, which is a claim that needs a proof. Lean compares the chain's last term with the goal's right side up to computation, as `change` does, and computing does not move brackets between variables.
feedback: y | Right. What is left between the chain's end and the goal becomes a goal of its own, and an open goal is an error.
feedback: z | A proof with a gap is not a proof, and Lean does not downgrade the gap to a warning: the theorem is not proved.
```

## LAB

:::lab proof-theater model=07-equality/examples/SquareOfSum caption="What you're looking at: square_of_sum as a calc chain, step by step. At each reason Lean shows that link alone as the goal. The calc line and each rule of a rewrite list are steps too."
Before each reason, read the goal Lean shows. Is it the whole theorem, or only one link of the chain? At the last link, which tactic finishes the job, and what is left for it to do?
:::

The predictor below settles commit a: four moves on the goal `x * y = y * x`, each run by Lean at build time.

:::lab tactic-predictor model=07-equality/demos/SwapPredict caption="What you're looking at: the goal x * y = y * x and four moves, omega, rfl and two rewrites, each run on this goal at build time; pick one, predict, compare."
Before you reveal `omega`, write what you expect it to report.
:::

:::reveal a
No. The predictor's `omega` fails, and here is what `./prove check` prints for the demo file `demos/OmegaProducts.lean`, generated in the Lean version this course uses:

{{output 07-equality/demos/OmegaProducts}}

Under `where`, `omega` lists the two products it could not look into, each with a letter of its own (its names for atoms, not your variables). To `omega` they are two unrelated unknowns, so it cannot prove them equal. REASON reads this message phrase by phrase.
:::

:::misconception M46 src=chapters/07-equality/demos/OmegaProducts.lean
This is a preview: {{lesson 08-02}} meets the same wall inside an induction step, and 10-02 opens the black box. For now, remember the shape of the fix: rewrite until every product is written the same way, then let `omega` finish.
:::

:::reveal b
Lean reports an error, and the error is the missing step, left as a goal of its own. `demos/CalcEveryLink.lean` pins it:

```lean
/--
error: unsolved goals
case calc.step
a b c : Nat
⊢ c + (b + a) = c + b + a
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm] -- @at k1 -- @choice
    _ = c + (b + a) := by rw [Nat.add_comm a b]
```

`case calc.step` is the tag Lean gives the gap. One more link, `_ = c + b + a := by rw [Nat.add_assoc]`, closes it; the same file has the finished chain.
:::

## REASON

If you picked "the chain has reached the goal", you read `calc` as a claim about where the chain ends up. Every link is a claim of its own, checked with its own reason, like a line of a paper calculation with its justification in the margin, and a gap before the goal is a missing line. If you picked "it knows the rules of arithmetic" for `omega`, you gave it more than it has: it knows a fixed, linear part of arithmetic, and this lesson draws the border.

### A calculation on paper, and in Lean

On paper the square of a sum is one line, (a + b)² = a² + 2ab + b²; with Mathlib, the tactic `ring` ({{lesson 31-03}}) proves it in one step. Core Lean needs each law cited, one per step:

| Term | Reason |
|---|---|
| (a + b)(a + b) | |
| = a(a + b) + b(a + b) | expand the left sum (distributivity, {{name Nat.add_mul}}) |
| = (aa + ab) + (ba + bb) | expand each right sum (distributivity, {{name Nat.mul_add}}, twice) |
| = (aa + ab) + (ab + bb) | ba = ab (commutativity, {{name Nat.mul_comm}}) |
| = aa + 2ab + bb | collect the two copies of ab |

The steps chain together because equality is **transitive**: from `x = y` and `y = z` you may conclude `x = z`. A `calc` block joins as many such equations as you like. Here is the same calculation in Lean, from the example file `examples/SquareOfSum.lean`:

```lean
theorem square_of_sum (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  calc (a + b) * (a + b) -- @at q0 -- @choice
      = a * (a + b) + b * (a + b) := by
        rw [Nat.add_mul] -- @at q1 -- @safe
    _ = (a * a + a * b) + (b * a + b * b) := by
        rw [Nat.mul_add, Nat.mul_add] -- @at q2 -- @safe
    _ = (a * a + a * b) + (a * b + b * b) := by
        rw [Nat.mul_comm b a] -- @at q3 -- @safe
    _ = a * a + 2 * (a * b) + b * b := by
        omega -- @at q4 -- @safe
```

**How to lay out a `calc`.**

- {{tactic calc}} is followed by the chain's first term, here `(a + b) * (a + b)`.
- Each **link** is a relation, a new term, `:=`, and a reason; it may run over several lines.
- Every link after the first starts with `_`, "the right side of the previous link", so you never write a term twice; the `_`s line up under each other.
- A reason is a proof of that link alone. Written `by`, it is a tactic block, here on its own line and indented further than the `_`.

`calc` also works as a whole proof term, with no `by` in front, and a reason can be a term (`demos/CalcLayout.lean`):

```lean
theorem term_chain (a b c : Nat) (h : b + a = c) : a + b + 0 = c :=
  calc a + b + 0 = a + b := Nat.add_zero (a + b)
    _ = b + a := Nat.add_comm a b
    _ = c := h
```

The reasons in `square_of_sum` are library equations, read by name as in {{lesson 07-02}}. {{name Nat.mul_comm}} swaps the two factors of a product, and {{name Nat.mul_add}} spreads a product over the sum on its right. Its partner, new here, spreads a product over the sum on its left (`demos/PrintEquality.lean`):

```lean
/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul
```

The name follows the left side: `mul_add` is "times a sum", `add_mul` is "a sum, times". The second link cites {{name Nat.mul_add}} twice because one rewrite fills its pattern once. The first use matches `a * (a + b)` and spreads it; the second finds the next match, `b * (a + b)`. Between the two, the link's goal is (`demos/CalcLayout.lean` splits the list in two):

:::state 07-equality/demos/CalcLayout@s1 after

:::figure I46 caption="What you're looking at: a paper calculation and a calc chain line by line; each _ is the previous right side, each link alone is a goal with its own reason, and a chain one link short fails." misread="`calc` checks only the first and last line"

:::familiar math
This is the calculational style you already use: a chain of equalities, each with its justification, whose ends are the statement you want. The only change is that Lean reads the justifications.
:::

### Every link is checked

Each link is a separate goal. Step through the lab to the second reason: the goal is that link alone.

:::state 07-equality/examples/SquareOfSum@q2 before

Lean prints `(a * a + a * b)` without its brackets, because `+` groups to the left anyway. The reason must prove exactly this equation. A wrong reason in the middle is an error at that link, however well the ends match. In `demos/CalcEveryLink.lean` the middle link cites {{name Nat.add_assoc}}, whose pattern does not occur in that link:

```lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?n + ?m + ?k
in the target expression
  c + (a + b) = c + (b + a)

a b c : Nat
⊢ c + (a + b) = c + (b + a)
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm]
    _ = c + (b + a) := by rw [Nat.add_assoc]
    _ = c + b + a := by rw [Nat.add_assoc]
```

The target in the message is the middle link, `c + (a + b) = c + (b + a)`, not the theorem. When every link is proved, Lean joins them and compares the result with the goal: the first term must be the goal's left side and the last term its right side, up to computation, as with `change`. A chain that stops one link short leaves the rest as a goal tagged `calc.step`, as reveal b showed. The tree shows both chains on one goal: the solid one, with every link (`demos/CalcChainTree.lean`), closes it; the dashed one, a link short, leaves `c + (b + a) = c + b + a` open.

:::tree 07-equality/demos/CalcChainTree dead=07-equality/demos/CalcEveryLink@k1
:::

**SAFE or CHOICE.** Look at the badges in the lab. Each reason is SAFE ({{lesson 04-03}}): rewriting with a true equation replaces the goal by one that is provable exactly when the old one was, and `omega` either closes its goal or fails on the spot. The `calc` line is a CHOICE, because its middle terms are yours to choose. A false middle term, say `_ = a * a + b * b`, is a link that no reason can ever prove: a dead end you wrote yourself.

### Lists in a chain

The same style works for lists. The cards of the list equations (`demos/PrintEquality.lean`):

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: List.length.{u_1} {α : Type u_1} : List α → Nat -/
#guard_msgs in
#check List.length

/-- info: List.append_nil.{u} {α : Type u} (as : List α) : as ++ [] = as -/
#guard_msgs in
#check List.append_nil

/-- info: List.append_assoc.{u} {α : Type u} (as bs cs : List α) : as ++ bs ++ cs = as ++ (bs ++ cs) -/
#guard_msgs in
#check List.append_assoc

/-- info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length -/
#guard_msgs in
#check List.length_append
```

`xs.length` counts the elements of `xs`; the three equations drop an empty list, move the brackets of a join, and spread a length over `++`. One chain uses two of them (`demos/JoinLengths.lean`):

```lean
theorem three_lengths (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).length = xs.length + (ys.length + zs.length) := by
  calc (xs ++ ys ++ zs).length -- @at j0 -- @choice
      = (xs ++ (ys ++ zs)).length := by
        rw [List.append_assoc] -- @at j1 -- @safe
    _ = xs.length + (ys ++ zs).length := by
        rw [List.length_append] -- @at j2 -- @safe
    _ = xs.length + (ys.length + zs.length) := by
        rw [List.length_append] -- @at j3 -- @safe
```

At the second link, the pattern `(?as ++ ?bs).length` first matches the length of the whole join, so the inner `(ys ++ zs).length` waits for the third link.

:::deeper
In the card of {{name List.length_append}} the lists sit in braces, `{as bs : List α}`: Lean fills them itself, from the match. To choose them, name them: `List.length_append (as := ys)`. Handed over in order, the way {{lesson 07-02}} gave `Nat.add_comm a b` its numbers, braced arguments are refused (`demos/JoinLengths.lean`):

```lean src=chapters/07-equality/demos/JoinLengths.lean
/--
error: Function expected at
  List.length_append
but this term has type
  (?m.15 ++ ?m.16).length = List.length ?m.15 + List.length ?m.16

Note: Expected a function because this term is being applied to the argument
  xs
---
error: unsolved goals
xs ys : List Nat
⊢ (xs ++ ys).length = xs.length + ys.length
-/
#guard_msgs in
example (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  rw [List.length_append xs ys]
```

"Function expected" says that {{name List.length_append}}, with its braced lists filled in, is already a finished equation, not a function waiting for lists, so there is nothing to apply to `xs`.
:::

### `omega`: a closer for linear arithmetic

The last link of `square_of_sum` has no product left to multiply out: it only regroups and counts the two copies of `a * b`. A tactic that does such bookkeeping is {{tactic omega}}. For now it is a **declared black box**: you learn what it proves and refuses; {{lesson 10-02}} opens it.

`omega` proves goals in **linear arithmetic** over `Nat` and `Int`: unknowns are only added, subtracted (with `Nat`'s truncated subtraction of {{lesson 01-02}} or {{lesson 01-00}}, where `2 - 5` is `0`), compared, and multiplied, divided (`/`, flooring) or taken modulo (`%`, read "mod") by fixed numbers, never multiplied by each other. Facts of that kind may be joined by "and", "or", "not" and "implies", and `omega` uses every such hypothesis in the context. All of these close, in `demos/OmegaTerritory.lean`:

```lean
example (a b : Nat) : 3 * (a + b) = 3 * a + 3 * b := by omega

example (n : Nat) : n / 2 + n / 2 ≤ n := by omega

example (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by omega

example (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by omega
```

Remove the hypothesis `h` from the last one and `omega` refuses: the claim is false at `x = 0`, where `0 - 1` is `0`. The same file pins it.

What about a product of two unknowns? `omega` treats it as an **atom**: a single unknown number about which it knows nothing, not even that it is a product. An atom that is only added and compared is fine:

```lean
/-- A product of variables is fine as long as it is only added and compared: it becomes one atom. -/
example (x y : Nat) (h : x * y > 5) : x * y + 1 > 6 := by omega
```

Both copies of `x * y` are the same atom, so this is "an unknown above 5, plus one, is above 6". But `x * y` and `y * x` are two different atoms, and that is the whole story of commit a.

:::figure I47 caption="What you're looking at: omega treats each product of unknowns as one atom, an unknown it never looks inside. It adds and compares atoms, so x * y and y * x are two atoms with nothing linking them." misread="`omega` knows multiplication"

:::read-the-error 07-equality/demos/OmegaProducts
- Lean underlines `omega` itself, line {{fact 07-equality/demos/OmegaProducts first_error_line}}: the tactic failed, not the statement above it.
- "omega could not prove the goal" says that `omega` failed, not that the goal is false. "A possible counterexample may satisfy the constraints": it could not rule out numbers that make the goal false. The indented lines are what such numbers would satisfy.
- The lines under "where" say what each of `omega`'s letters stands for: here, one product each. The letters name atoms, not your variables. `↑` is read "cast": `omega` works in `Int`, and `↑x` is the natural number `x` seen as an integer. Nothing links the two atoms.
- The real cause: the goal is true, but not linear; the same product is written in two orders. The fix is to write both in one order first. `demos/OmegaProductsFixed.lean` does it with `rw [Nat.mul_comm]`, which closes this goal outright, and inside a longer linear goal leaves one atom for `omega` to finish with.
:::

### Rewrite first, then `omega`

Now the two tools meet. Given the whole square of a sum, `omega` refuses (`demos/OmegaTerritory.lean` pins the message): to it, the square `(a + b) * (a + b)` is one more atom. The `calc` chain of `square_of_sum` does the part `omega` cannot: its first three links multiply out the products with `rw`, and put `b * a` into the same order as `a * b`. What reaches the last link mentions three atoms, `a * a`, `a * b` and `b * b`, and is linear in them, so `omega` closes it. That is the working pattern of this lesson: **rewrite until the products are spread out and written the same way, then let `omega` finish the linear part.**

### Chains of inequalities

A link may use `≤` ("at most") or `<` ("less than") as well as `=`. Lean joins the links two at a time: an `=` link keeps the other link's relation, two `≤` links give `≤`, and one `<` link makes the whole chain `<`, since a strict gap survives the other steps. In `demos/CalcMixedRelations.lean` each hypothesis is exactly its link:

```lean
example (a b c d : Nat) (h1 : a = b) (h2 : b < c) (h3 : c ≤ d) : a < d := by
  calc a = b := h1
    _ < c := h2
    _ ≤ d := h3
```

A link is rarely a hypothesis as it stands. Below, the `≤` link is `2 * x ≤ 2 * y` and `h` is `x ≤ y`, so `exact h` does not fit: a reason proves its own link. The link is linear, and `omega` uses the hypotheses in the context:

```lean
example (x y : Nat) (h : x ≤ y) : x + x ≤ 2 * y := by
  calc x + x
      = 2 * x := by omega
    _ ≤ 2 * y := by omega
```

:::two-handed math name="the square of a sum"
For natural numbers `a` and `b`, `(a + b)² = a² + 2ab + b²`. `examples/SquareOfSum.lean` proves it with the four-link chain of the lab: three links of rewrites, then `omega` for the regrouping. Remove the {{name Nat.mul_comm}} link and `omega` sees `a * b` and `b * a` as two atoms, and refuses: `demos/SquareWithoutSwap.lean` pins its message.
:::

:::two-handed code name="the record address"
A table stores records of `size` bytes one after another, starting at address `base`, so record `i` starts at `base + i * size`. Record `i + 1` starts one `size` further on:

```lean
theorem next_record (base i size : Nat) :
    base + (i + 1) * size = base + i * size + size := by
  calc base + (i + 1) * size -- @at r0 -- @choice
      = base + (i * size + 1 * size) := by
        rw [Nat.add_mul] -- @at r1 -- @safe
    _ = base + (i * size + size) := by
        rw [Nat.one_mul] -- @at r2 -- @safe
    _ = base + i * size + size := by
        rw [Nat.add_assoc] -- @at r3 -- @safe
```

`omega` alone refuses this statement: `(i + 1) * size` is one atom to it, and `i * size` another (`demos/OmegaTerritory.lean` pins the refusal). After the first link expands the left sum, the rest is linear in the atom `i * size`, and `next_record_omega` in the same file closes it with `omega`.
:::

:::paper
For natural numbers a and b:

(a + b)(a + b)
= a(a + b) + b(a + b), expanding the left sum;
= (aa + ab) + (ba + bb), expanding each right sum;
= (aa + ab) + (ab + bb), since ba = ab;
= aa + 2ab + bb, collecting the two copies of ab.
:::

:::not-proved
`square_of_sum` is about `Nat`, the natural numbers with no upper limit. It says nothing about the fixed-width integers of a real machine, where a square can overflow; chapter 23, on the software path, treats bit-vectors. `omega` implements most of the Omega test, a decision procedure for linear integer arithmetic; Lean's version leaves out the "dark and grey shadows" (its documentation says it is "not yet a full decision procedure"), so it may fail on a true linear goal. A failure means "not found", never "false". You need not trust it blindly: it builds an ordinary proof term, and the kernel checks that term like any other. Its axiom list is {{fact 07-equality/examples/SquareOfSum axioms}}.
:::

:::from-math
`omega` stops at products for a reason. Over the integers and the natural numbers, an equation that multiplies unknowns can escape every algorithm: Matiyasevich's 1970 answer to Hilbert's tenth problem shows that no algorithm decides whether a polynomial equation has a solution in whole numbers, and Gödel, Church and Turing had shown before that full arithmetic is undecidable. Linear arithmetic over the integers, Presburger arithmetic, is decidable: Mojżesz Presburger showed it in 1929. That is not a ban on multiplication everywhere: deciding whether two polynomials are identical is a matter of normalising them, which Mathlib's `ring` does ({{lesson 31-03}}), and Tarski (1948) gave a decision procedure for the real numbers with multiplication. `omega` itself proves no "there exists" goal at all (name a witness with `exists` first; `demos/OmegaTerritory.lean` pins the refusal); it works on linear facts whose variables stand for arbitrary numbers, possibly under leading "for all"s and implications. Mathlib, the community mathematics library used in the course's math track, adds `linarith` for linear inequalities over ordered fields such as the reals, and the course's math package uses both in `live/RingCalculations.lean`, optional and ungraded: `ring` closes the square of a sum over the reals and the next square over the natural numbers in one move each, and `linarith` shows that the mean of two reals is at least the smaller one ({{live 07-equality/live/RingCalculations#square_of_sum}}).
:::

:::from-code
`omega` is named after the Omega test, William Pugh's algorithm (1991) for deciding linear integer constraints, built for compilers that check whether two array accesses can touch the same element. A bounds checker asks the same kind of question: given `0 ≤ i` and `i < n`, is `i + 1 ≤ n`? Atoms are the expressions such a solver cannot see into, such as `i * stride` or a function call, and it treats each one as an unknown with no properties.
:::

## IN YOUR EDITOR

Open `chapters/07-equality/examples/SquareOfSum.lean` and put the cursor at the end of line {{fact 07-equality/examples/SquareOfSum#q2 line}}, the reason of the second link. The Infoview shows that link alone as the goal, and nothing after the rewrite:

:::state 07-equality/examples/SquareOfSum@q2 both

Now break the chain on purpose: in the second link, change `Nat.mul_add, Nat.mul_add` to {{name Nat.add_mul}}, and read the error Lean puts on that link alone. Then change it back. Try `omega` as the reason of the first link too, and read which atoms it lists.

Run this lesson's checks from the repository root:

```sh
./prove check 07-05
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 07-equality/examples/SquareOfSum

## PRACTICE

In the Lean files the terms of each link are supplied, and you write the reasons. You choose link terms yourself in the planning questions of `07-05-ex3`.

**Warm-up** (`07-05-ex1`): join three hypotheses with a term-mode `calc`, then tidy a sum with one library equation per link; `omega` is switched off here. In the browser: {{live 07-equality/exercises/05-ex1-one-reason-per-link/OneReasonPerLink}}

**Core, code** (`07-05-ex2`): the address of the record two places on: one rewrite that spreads a product and one `omega` that finishes, then an `omega` with truncated subtraction. In the browser: {{live 07-equality/exercises/05-ex2-the-record-address/RecordAddressCore}}

**Core, math** (`07-05-ex2m`): the square of `n + 1`, as a four-link chain: three links of rewrites that spread the products and drop the `* 1`s, then `omega`; then a chain of two `≤` links over `Int`, the way two inequalities add. In the browser: {{live 07-equality/exercises/05-ex2m-the-next-square/NextSquare}}

Do either Core variant; both count.

**Read the proof state** (`07-05-st`, off the clock): a teammate's chain that Lean refuses. Name the failing link and the pattern its rule would have searched for in `ANSWERS.toml`, then repair the chain.

**Stretch** (`07-05-ex3`): choose a middle line for a chain and predict a rewrite, in `ANSWERS.toml`; then write two whole `calc` chains yourself: one that multiplies out a product of two sums, and one that uses that theorem as the reason of a link.

Also off the clock: the AI item `07-ai2`, an assistant's `calc` repair that cites three library equations. Check each card and the axiom list before you accept it.

:::exercises

## EXPLAIN IT

Open `chapters/07-equality/NOTES.md` (run `./prove notes 07` first if it does not exist yet) and answer the three prompts under 07-05, about the Core exercise you did (`07-05-ex2` or `07-05-ex2m`).

Compare your answers with "07-05 check your explanation" in `chapters/07-equality/HINTS.md`.

## CARDS

```card
id: 07-05-a
q: What does `omega` do with `x * y`, where `x` and `y` are unknowns?
a: It treats `x * y` as one unknown number, an atom, with no known properties. `y * x` is a different atom, so `omega` cannot prove `x * y = y * x`; rewrite the products into one order first.
```

```card
id: 07-05-b
q: In a `calc` chain, which lines does Lean check?
a: Every link, each against its own reason, as a goal of its own; then it checks that the chain's first and last terms are the goal's two sides.
```
