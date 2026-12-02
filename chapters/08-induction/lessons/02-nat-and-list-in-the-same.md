---
id: 08-02
title: Nat and List in the same lesson
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 08-induction/examples/LengthAppend
figures: [I801]
recall: [08-01-a, 02-02-a|02-00-a, 07-02-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 08-01}} on what the induction hypothesis is, one from {{lesson 02-02}} (or {{lesson 02-00}} on the fast lane) on how a list is built from constructors, and one from {{lesson 07-02}} on what `rw` does to a goal. Rate each one honestly. This lesson uses all three at once.

## COMMIT

In {{lesson 08-01}} you proved `double n = 2 * n` for every number `n`, by induction on `n`. This lesson asks the same question of lists. Two functions from {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane) come back: `append xs ys` joins two lists (the elements of `xs`, then those of `ys`), and `length` counts the elements of a list.

```commit
id: a
kind: choice
prompt: Induction proved `double n = 2 * n` for every number `n`. Can it prove `length (append xs ys) = length xs + length ys` for every list `xs`?
choice: x | No: induction is about natural numbers, so for a list you would induct on its length. | misc=M39
choice: y | Yes: lists are built by [] or ::, one case each, with a hypothesis about the shorter list. | correct
choice: z | Yes: the proof has one case for each element of xs, from the first element to the last. | misc=induction-case-per-element
feedback: x | Inducting on the length is possible, but it is a detour. Induction works on any type built by constructors, and a list is one: the proof takes the list apart the way `length` does.
feedback: y | Right. The proof has one case for `[]` and one for `x :: rest`, and in the second case it may assume the claim for `rest`. The lab steps through it.
feedback: z | A proof cannot have one case per element: `xs` is any list, so nobody knows how many elements it has. The proof has a fixed number of cases, one for each way to build a list, and that covers lists of every length.
```

Back to the chapter's opening claim, `2 * sumTo n = n * (n + 1)`, by induction on `n`. Its step case starts by opening `sumTo` once.

```commit
id: b
kind: choice
prompt: In that step, the goal multiplies `k + 1` by `k + 2`, and the hypothesis in the context says `2 * sumTo k = k * (k + 1)`. Does `omega` close the goal?
choice: x | No: a product of two expressions that contain k is, to omega, one unknown number. | correct
choice: y | Yes: the goal is arithmetic on natural numbers, and omega decides arithmetic on Nat. | misc=M46
choice: z | Yes: once the hypothesis about sumTo k is in the context, omega can finish the step. | misc=ih-fixes-omega
feedback: x | Right. To `omega`, the product is one more unknown number, an atom, and nothing tells it how that atom relates to `k`.
feedback: y | `omega` does linear arithmetic on `Nat`: adding, comparing, and multiplying by a fixed number. A product of two expressions that both contain `k` is outside that part, as {{lesson 07-05}} showed for `x * y`.
feedback: z | `omega` does use the hypothesis: it solves the equation in it for its product, an atom, and substitutes. But the goal's product is a different atom, `(k + 1)` times `(k + 2)`, and no fact `omega` holds mentions it.
```

## LAB

:::lab proof-theater model=08-induction/examples/LengthAppend caption="What you're looking at: length_append, proved by induction on the list xs, step by step, with SAFE and CHOICE badges and the goals Lean prints at each step."
Step to the line `| cons x rest ih =>` and read the context. Which names does this case have, and which of them does the hypothesis `ih` talk about? Then step through the four `rw` lines of that case one at a time, and watch which term each one changes.
:::

:::reveal a
Yes. The lab's proof is `induction xs with`, followed by one case named `nil`, for `[]`, and one named `cons`, for `x :: rest`. In the `cons` case the context holds `x`, `rest` and `ih`, and `ih` is the claim for `rest`: the length of `append rest ys` is the length of `rest` plus the length of `ys`. There is no hypothesis about `x`. REASON says why.
:::

:::misconception M39 src=chapters/08-induction/examples/LengthAppend.lean
Induction is not about numbers. It is about types built from constructors, and its cases are those constructors. A number is built by `zero` and `succ`, so induction on a number has the two cases you met in {{lesson 08-01}}. A list is built by `[]` and `::`, so induction on a list has two cases too, and they are different ones.
:::

:::reveal b
No. Here is what `./prove check` prints for the demo `demos/SumToOmega.lean`, which tries it, generated in the Lean version this course uses:

{{output 08-induction/demos/SumToOmega}}

Read the list at the end. `omega` names each unknown with a letter. The letter `b` stands for `↑(k + 1) * ↑(k + 1 + 1)`, the whole product: one atom, a number it knows nothing about (`↑` is read "cast", as in {{lesson 07-05}}). The claim is true, and this is not a counterexample to it. It is a counterexample to what `omega` can see.

Where did `ih` go? Its product, `k * (k + 1)`, is not in the list. `omega` solves equations first: it solved `ih` for that atom and put `2 * sumTo k` in its place everywhere, so the atom disappeared. `demos/SumToOmegaNoIh.lean` runs the same step after `clear ih`, which removes the hypothesis:

{{output 08-induction/demos/SumToOmegaNoIh}}

The letters are assigned in another order, so line them up by what they stand for. With `ih`, `a` is `sumTo k`, `b` the product and `c` is `k`; without it, `a` is the product, `b` is `k` and `c` is `sumTo k`. Rename them and every constraint is the same, except that the run with `ih` lists `a ≥ 0` twice: `sumTo k ≥ 0`, which `omega` knew already. That copy is the only trace of `ih`. It gave `omega` nothing it could use, because the goal's product is a different atom.
:::

:::misconception M46 src=chapters/08-induction/demos/SumToOmega.lean
`omega` is a closer for linear arithmetic, not for all arithmetic. Inside an induction step it meets the same wall as in {{lesson 07-05}}: a product of two expressions that contain variables. REASON names the way past it: rewriting with named facts.
:::

## REASON

If you picked "induction is about natural numbers", you took the numbers you met first for the rule. If you picked "one case for each element", you counted the elements of one list instead of the ways to build any list. The rule is about how a type is built.

### The shape of the type is the shape of the proof

Recall {{lesson 02-02}} (or {{lesson 02-00}} on the fast lane). A **constructor** is one way to build a value of a type, and the values it holds are its **fields**. `Nat` has two constructors: `zero`, with no fields, and `succ`, whose one field is the number before. `List α` also has two: `[]`, the empty list, with no fields, and `x :: rest` (`::` is read "cons"), whose fields are the first element `x` and the rest of the list `rest`. Here `α` is read "alpha" and typed `\a`; it stands for the type of the elements, any type at all.

Induction on a value of such a type follows one rule:

- one case for each constructor;
- in each case, one **induction hypothesis** for each field whose type is the type itself.

For `Nat`, the case `zero` has no hypothesis: it is the **base case**. The case `succ k` has one field of type `Nat`, so one hypothesis, about `k`: it is the **step case**. For lists, the case `nil` has nothing to assume. The case `cons x rest` has two fields. `rest` is a list, so it brings a hypothesis about `rest`. `x` is an element, not a list, so it brings none. A binary tree whose node holds a value and two subtrees gets two hypotheses in its node case, one per subtree; the section "A tree: two hypotheses in one case" works one out.

:::figure I801 caption="What you're looking at: each constructor of a type gives one case of the induction, and each field whose type is the type itself (dashed box) gives one hypothesis in that case." misread="induction is about natural numbers"

Why does a proof with two cases cover lists of every length? Because it is used the way `length` runs. Take the list `[7, 8, 9]`, which is `7 :: (8 :: (9 :: []))`. The claim for it comes from the `cons` case, which assumes the claim for `[8, 9]`; that comes from the `cons` case again, and so on down to `[]`, where the base case assumes nothing:

| The claim for | comes from the case | which assumes the claim for |
|---|---|---|
| `[7, 8, 9]` | `cons`, with `x` the element `7` | `[8, 9]` |
| `[8, 9]` | `cons`, with `x` the element `8` | `[9]` |
| `[9]` | `cons`, with `x` the element `9` | `[]` |
| `[]` | `nil` | nothing |

Lean never builds this table. It checks each case once, for any `x` and any `rest`, and that settles every row of every such table. Each row assumes the claim for a shorter list, never for the same list, so the chain always ends.

:::familiar code
If you program, this is the shape of every recursive function on the type: one match arm per constructor, and a recursive call on each field of the same type. `length` calls itself on `rest` and never on `x`. A function on a binary tree calls itself twice, once per subtree. The proof has the same arms and makes the same calls; the hypothesis `ih` is the recursive call.
:::

:::familiar math
If you write proofs, this is structural induction. An inductive type is the smallest collection closed under its constructors, so a property that holds for each constructor, assuming it for the fields of the same type, holds for every value. For `Nat` it is ordinary induction on the natural numbers. (ℕ is Mathlib's notation for `Nat`, met in 30-01; the course files write `Nat`.)
:::

### A tree: two hypotheses in one case

The rule is the same for a type with two fields of its own type. `examples/TreeLinks.lean` defines a binary tree whose node holds a number `v` and two subtrees, and counts nodes and child links, two per node:

```lean src=chapters/08-induction/examples/TreeLinks.lean
inductive Tree where
  | leaf
  | node (v : Nat) (l r : Tree)

/-- The number of nodes. -/
def size : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => size l + size r + 1

/-- The number of child links: two per node, one to each subtree, which may be a leaf. -/
def links : Tree → Nat
  | Tree.leaf => 0
  | Tree.node _ l r => links l + links r + 2
```

```lean
theorem links_eq (t : Tree) : links t = 2 * size t := by
  induction t with -- @at k1 -- @safe
  | leaf => rfl -- @at k2 -- @safe
  | node v l r ihl ihr =>
    rw [links, size, ihl, ihr] -- @at k3 -- @safe
    omega -- @at k4 -- @safe
```

The node case when it starts:

:::state 08-induction/examples/TreeLinks@k3 before

`v` is a number and brings nothing. `l` and `r` are trees, and each brings its own hypothesis: `ihl` is the claim for `l`, `ihr` the claim for `r`. The `rw` line opens `links` and `size` on the node, by their `Tree.node` lines, and then replaces `links l` and `links r` by what `ihl` and `ihr` say they equal:

:::state 08-induction/examples/TreeLinks@k3 after

Every term left is `size l` or `size r`, added or multiplied by a fixed number, so `omega` closes it.

The names after `| node` are matched by position, not by meaning: first one name per field, in the order of the constructor (`v`, `l`, `r`), then one name per hypothesis, in the order of the fields they belong to (`ihl`, `ihr`).

:::deeper
`_` in a position skips that name, as in `| node _ l r ihl ihr` (`links_eq'` in `examples/TreeLinks.lean`). Names you leave out at the end get dagger names that you cannot type, as plain `induction` gives ({{lesson 08-01}}). Shift the names by one and their meaning shifts too. `demos/ShiftedNames.lean` leaves out the name for the value in a proof about a tree, so `l` names the value, `r` the left subtree, and `ihl` the right subtree, which is a tree, not an equation:

```lean
/--
error: Invalid rewrite argument: Expected an equality or iff proof or definition name, but `ihl` is a value of type
  Tree
-/
#guard_msgs in
theorem size_mirror (t : Tree) : size (mirror t) = size t := by
  induction t with
  | leaf => rfl
  | node l r ihl ihr =>
    rw [mirror, size, size, ihl, ihr]
    omega
```
:::

### Same shape, two worlds

Each example below is proved by induction, and the step of each looks different because the type is different. The symbol `∃` is read "there exists" and typed `\exists` (`\ex` also works); a **witness** is the value you name to prove an `∃`, as in chapter 06.

:::two-handed math name="even or odd"
Every natural number is even or odd: it is `2 * k` or `2 * k + 1` for some `k`.

```lean
theorem even_or_odd (n : Nat) : ∃ k, n = 2 * k ∨ n = 2 * k + 1 := by
  induction n with -- @at e1 -- @safe
  | zero =>
    exists 0 -- @at e2 -- @choice
  | succ m ih =>
    obtain ⟨k, hk | hk⟩ := ih -- @at e3 -- @safe
    · exists k -- @at e4 -- @choice
      right -- @at e5 -- @choice
      omega -- @at e6 -- @safe
    · exists k + 1 -- @at e7 -- @choice
      left -- @at e8 -- @choice
      omega -- @at e9 -- @safe
```

The base case is one line because `exists 0` places the witness and then tries `trivial` on what is left ({{lesson 06-04}}), and `0 = 2 * 0 ∨ 0 = 2 * 0 + 1` is a closed fact it settles: {{fact 08-induction/examples/EvenOrOdd#e2 goals_after}} goals remain. The step takes the witness `k` out of `ih` with `obtain`, which splits into two cases: `m` was even, or `m` was odd. Then it picks the witness for `m + 1`. If `m = 2 * k`, then `m + 1 = 2 * k + 1`, with the same `k`. If `m = 2 * k + 1`, then `m + 1 = 2 * (k + 1)`, with the next one. Picking the witness, and the side of the "or", are the CHOICE moves ({{lesson 05-01}} defined the labels: a CHOICE can lose a provable goal in some state, a SAFE move never can). `omega` checks each one.
:::

:::two-handed code name="the length of a join"
Joining two lists adds their lengths. The proof takes apart `xs`, the list that `append` takes apart.

```lean
theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with -- @at s1 -- @safe
  | nil =>
    rw [append, length] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  | cons x rest ih =>
    rw [append] -- @at s4 -- @safe
    rw [length] -- @at s5 -- @safe
    rw [length] -- @at s6 -- @safe
    rw [ih] -- @at s7 -- @safe
    omega -- @at s8 -- @safe
```

Each case opens the definitions with `rw`, and the `cons` case then uses `ih`. Every step is SAFE: rewriting with a true equation never loses a provable goal, and nothing here asks for a witness or a side.
:::

Here are the two step cases as Lean prints them. In the even-or-odd example the step has a number `m` and a hypothesis about `m`:

:::state 08-induction/examples/EvenOrOdd@e3 before

After `obtain`, there are two goals, one per side of the "or". Both name the new fact `hk`: in the first it says `m = 2 * k`, in the second `m = 2 * k + 1`.

:::state 08-induction/examples/EvenOrOdd@e3 after

In the length-of-a-join example the step has an element `x`, a list `rest`, and a hypothesis about `rest` only:

:::state 08-induction/examples/LengthAppend@s4 before

The `case` line names the constructor, and the hypotheses follow the fields.

:::fold Write something before opening: length_append has two lists, xs and ys. Why does the proof take apart xs and not ys?
Because `append` takes apart `xs`. Its two equations say what `append [] ys` and `append (x :: rest) ys` are. They say nothing about `append xs (y :: rest)` while `xs` is unknown, so after taking `ys` apart no equation would fit, and the goal would never come to mention what the hypothesis mentions. Induct on the argument the function takes apart.
:::

### The recipe: open the definition, then use the hypothesis

Compare the goal of the `cons` case with `ih`. The goal talks about `length (append (x :: rest) ys)`; `ih` about `length (append rest ys)`. They differ, so the definitions have to be opened first, one equation at a time.

`rw [append]` opens `append`: as in {{lesson 07-02}}, `rw` with a definition rewrites by the equation that fits, here `append (x :: rest) ys = x :: append rest ys`. Now `append rest ys` appears in the goal:

:::state 08-induction/examples/LengthAppend@s4 after

The goal now holds two terms that the `x :: rest` line of `length` fits: `length (x :: append rest ys)` on the left and `length (x :: rest)` on the right. One `rw [length]` rewrites only one of them. Lean takes the first term the equation fits, fixes the equation's variables there, and rewrites that term and any exact copies of it, nothing else. Here the first fit is the left one:

:::state 08-induction/examples/LengthAppend@s5 after

The second `rw [length]` finds the only remaining fit, `length (x :: rest)`:

:::state 08-induction/examples/LengthAppend@s6 after

Now the goal mentions exactly what `ih` mentions, and `rw [ih]` replaces it:

:::state 08-induction/examples/LengthAppend@s7 after

What is left is linear, and `omega` closes it. That is the recipe for most step cases: **open the definitions until the goal mentions what the hypothesis mentions, then use the hypothesis.**

:::fold Write something before opening: what does omega see if you call it at the start of the cons case, before any rw?
A goal full of terms it does not understand. To `omega`, `length (append (x :: rest) ys)` is a number it knows nothing about, and `length (append rest ys)`, the term in `ih`, is another. Nothing links the two, so the hypothesis is no help.
:::

The demo `demos/OmegaBeforeUnfold.lean` does exactly that:

```lean src=chapters/08-induction/demos/OmegaBeforeUnfold.lean
  | cons x rest ih =>
    omega
```

:::read-the-error 08-induction/demos/OmegaBeforeUnfold
- Lean underlines `omega` in the `cons` case, line {{fact 08-induction/demos/OmegaBeforeUnfold first_error_line}} of the file. The statement and the `nil` case are fine.
- "omega could not prove the goal" says that `omega` failed, not that the claim is false. "a possible counterexample may satisfy the constraints" lists what numbers would have to satisfy to break the goal, and the `where` part names those numbers. Each is an **atom**: a term `omega` treats as an unknown number. `d` is the goal's left side, `length (append (x :: rest) ys)`, and `c` is `length (x :: rest)`.
- The real cause: the definitions are closed. `d` is not linked to anything `ih` says, because `ih` is about `append rest ys`, and `c` is not linked to `a`, the length of `rest`. So `d` smaller than `b + c` looks possible.
- The fix: open the definitions before `omega`, with `rw [append]`, `rw [length]` twice and `rw [ih]`, as in the length-of-a-join example.
:::

### Where omega stops

Opening definitions is not always enough. Recall {{lesson 07-05}}: `omega` handles unknowns that are added, subtracted, compared, and multiplied by fixed numbers; a product of two unknowns is an atom to it. The step of the chapter's opening claim, `2 * sumTo n = n * (n + 1)`, opens `sumTo` once, and the goal mentions `sumTo k` as `ih` does. But commit b showed the rest: the goal multiplies two expressions that contain `k`, and to `omega` the whole product is one atom.

The way past is the one {{lesson 07-05}} used: rewrite with named facts, one `calc` link at a time, until both sides are the same. Four library facts are enough, and `examples/SumToFormula.lean` arranges them into the proof the thousand tests of the chapter's opening could not give. The fold below walks through it; the Core does not need it, and the Stretch arranges the same facts for the sum of the odd numbers.

:::deeper
**The opening claim, closed.** The four facts, from `demos/ChapterCards.lean`:

```lean
/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

/-- info: Nat.mul_comm (n m : Nat) : n * m = m * n -/
#guard_msgs in
#check Nat.mul_comm

/-- info: Nat.add_comm (n m : Nat) : n + m = m + n -/
#guard_msgs in
#check Nat.add_comm
```

{{name Nat.mul_add}} multiplies into a sum from the left, {{name Nat.add_mul}} from the right; {{name Nat.mul_comm}} and {{name Nat.add_comm}} swap the two sides of a product or a sum. The proof:

```lean
theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with -- @at g1 -- @safe
  | zero => rfl -- @at g2 -- @safe
  | succ k ih =>
    calc 2 * sumTo (k + 1) -- @at g3 -- @choice
        = 2 * ((k + 1) + sumTo k) := by
          rw [sumTo] -- @at g4 -- @safe
      _ = 2 * (k + 1) + 2 * sumTo k := by
          rw [Nat.mul_add] -- @at g5 -- @safe
      _ = 2 * (k + 1) + k * (k + 1) := by
          rw [ih] -- @at g6 -- @safe
      _ = (2 + k) * (k + 1) := by
          rw [Nat.add_mul] -- @at g7 -- @safe
      _ = (k + 2) * (k + 1) := by
          rw [Nat.add_comm 2 k] -- @at g8 -- @safe
      _ = (k + 1) * (k + 2) := by
          rw [Nat.mul_comm] -- @at g9 -- @safe
```

Each link is its own goal: the line above it on the left, its own line on the right, proved by its `by` block. {{name Nat.mul_add}} splits off `2 * sumTo k`, the left side of `ih`, so the next link can use `ih`. `demos/SumToFormulaLinks.lean` adds `trace_state`, which prints the current goal, at the start of the step and in the `Nat.add_mul` link:

```lean src=chapters/08-induction/demos/SumToFormulaLinks.lean
/--
trace: case succ
k : Nat
ih : 2 * sumTo k = k * (k + 1)
⊢ 2 * sumTo (k + 1) = (k + 1) * (k + 1 + 1)
---
trace: k : Nat
ih : 2 * sumTo k = k * (k + 1)
⊢ 2 * (k + 1) + k * (k + 1) = (2 + k) * (k + 1)
-/
```

In the second goal, `rw [Nat.add_mul]` collects nothing: it expands the right side, `(2 + k) * (k + 1)`, and then both sides are the same, so `rw` closes the link. The two swaps after it put the factors in the order of the claim. The first goal ends in `(k + 1) * (k + 1 + 1)`, the chain in `(k + 1) * (k + 2)`; `calc` accepts that, because `k + 2` and `k + 1 + 1` compute to the same number. The `calc` line is a CHOICE: a badly chosen middle term can make a link false.
:::

### What the proof says, and what it does not

:::paper
Claim: every natural number `n` is even or odd, that is, `n = 2k` or `n = 2k + 1` for some `k`. Proof by induction on `n`. Base case: `0 = 2 · 0`. Step: assume the claim for `m`, so `m = 2k` or `m = 2k + 1` for some `k`. If `m = 2k`, then `m + 1 = 2k + 1`. If `m = 2k + 1`, then `m + 1 = 2(k + 1)`. In both cases the claim holds for `m + 1`.
:::

:::not-proved
`length_append` is about this file's own `length` and `append`, on lists of any element type. It says nothing about Lean's `++` or `List.length` until someone proves that they agree with these definitions; Lean's are defined the same way, but that is a reading of the source, not a theorem here. It says nothing about running time or memory. Its axiom list is {{fact 08-induction/examples/LengthAppend axioms}}; the kernel is the trusted base.
:::

:::from-code
`length` and `append` are the functions of {{lesson 02-03}} or {{lesson 02-00}}, now for lists of any element type. Lean's own `++` is defined by the same two equations, and its library already proves facts like this one; chapter 10's `simp` uses them. The course writes its own versions here so that every goal shows the recursion plainly.
:::

:::from-math
This is structural induction on lists: induction on how the list is built, not on its length. Inducting on the length also works, but it adds a number to keep in step with the list.

Mathlib has a tactic, `ring`, that multiplies out and rearranges sums and products in one move; you meet it in 31-03 and 34-02. The math package's `live/SumFormulasRing.lean` states the chapter's opening claim with Mathlib's sum notation, `2 * (∑ i ∈ Finset.range (n + 1), i) = n * (n + 1)`, and proves it by induction on `n`. In the step, one `rw` splits off the last term of the sum with a library lemma, multiplies the `2` into the sum and puts in the hypothesis; then `ring` closes what is left, the part `sumTo_formula` does with a `calc` chain of named facts. Optional and ungraded: {{live 08-induction/live/SumFormulasRing#gauss}}
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/LengthAppend.lean` and put the cursor at the end of the `rw [ih]` line in the `cons` case, line {{fact 08-induction/examples/LengthAppend#s7 line}}. The Infoview shows the goal after the four rewrites:

:::state 08-induction/examples/LengthAppend@s7 after

Now delete the four `rw` lines of that case, leaving `omega` alone, and read what `omega` prints. Then put the lines back.

Run this lesson's checks from the repository root:

```sh
./prove check 08-02
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 08-induction/examples/LengthAppend

## PRACTICE

The Warm-up is a tree: the case split of "mirroring a tree keeps the sum of its values" is supplied, and you write the node case with its two hypotheses. The Core has a worked proof in the file as a model, and asks you to prove a new statement by the same recipe: in the code variant, that `map` keeps the length of a list; in the math variant, that every number leaves remainder 0, 1 or 2 on division by 3. The read-the-state item hands you a teammate's `omega` failure on a new list function and asks you to read its letters. The Stretch proves that the odd numbers add up to a square.

- Warm-up `08-02-ex1` in the browser: {{live 08-induction/exercises/02-ex1-mirror-keeps-the-sum/MirrorSum}}
- Core `08-02-ex2` in the browser: {{live 08-induction/exercises/02-ex2-length-of-map/LengthMap}}
- Core `08-02-ex2m` in the browser: {{live 08-induction/exercises/02-ex2m-remainders-mod-three/ModThree}}

For the Stretch, keep {{lesson 07-05}}'s picture of what `omega` sees in mind: each product of unknowns is one atom, an unknown `omega` never looks inside.

:::figure I47 caption="What you're looking at: omega treats each product of unknowns as one atom. It adds and compares atoms but never looks inside one; a rewrite can turn one atom into another, so that both sides hold the same atom." misread="`omega` knows multiplication"

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-02, about the Core exercise you did (`08-02-ex2` or `08-02-ex2m`).

Compare your answers with "08-02 check your explanation" in `chapters/08-induction/HINTS.md`.

## CARDS

```card
id: 08-02-a
q: How many cases does induction on `xs : List α` give, and which one has a hypothesis?
a: Two, one per constructor: `nil` and `cons x rest`. Only `cons` has one, `ih`, about `rest`; there is none about `x`, which is an element, not a list.
```

```card
id: 08-02-b
q: `omega` fails on the step of `length_append` when it is called right after `induction`. What do you do first?
a: Open the definitions with `rw [append, length, length]`, so the goal mentions `append rest ys`, which `ih` is about; then `rw [ih]` and `omega`.
```
