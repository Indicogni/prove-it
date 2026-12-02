---
id: 07-04
title: The binder fence
minutes: 39
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [funext]
constructs: [List.map]
requires: []
lens: both
lab: proof-theater
lab_model: 07-equality/examples/FunctionsEqual
figures: [I17]
recall: [07-02-a, 04-03-a, 06-02-b]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson builds on {{lesson 07-02}}, {{lesson 04-03}} and {{lesson 06-02}}: what `rw` does with an equation, what `intro` does to a goal, and why a bound name is a placeholder. It puts the three together: an equation hidden inside a function, a rewrite that cannot reach it, and the move that opens the way.

## COMMIT

In {{lesson 01-03}} (or {{lesson 01-00}} on the fast lane) you wrote functions as values: `fun x => 0 + x` is the function that takes a number, calls it `x`, and returns `0 + x`. Two functions can be the two sides of an equation, like any other values. The library fact {{name Nat.zero_add}} says `0 + n = n` for every number `n`.

```commit
id: a
kind: choice
prompt: The goal is `(fun x : Nat => 0 + x) = (fun x => x)`. What does `rw [Nat.zero_add]` do?
choice: x | It finds `0 + x` in the body of the function, rewrites it to `x`, and the goal closes. | misc=M35
choice: y | Lean refuses: `x` names an input only inside the function, so `0 + ?n` finds no match. | correct
choice: z | Lean refuses: `Nat.zero_add` is about numbers, and the two sides of this goal are functions. | misc=rw-checks-types
feedback: x | The text `0 + x` is there; Lean even prints it in its answer. But `rw` must fill the hole `?n` with a term that makes sense in the goal's context, outside the function, and the name `x` has no meaning there. The reveal shows the refusal.
feedback: y | Right. The `x` exists only inside the function, so there is no term in the context to put in the hole `?n`, and `rw` reports no occurrence.
feedback: z | The type of the whole goal does not matter to `rw`: it rewrites any part of the goal that matches its pattern. Later in this lesson it rewrites a whole function inside a list operation. What stops it here is the name `x`, not the type.
```

The tactic {{tactic funext}} has one job: to prove two functions equal, it asks you to prove that they give the same output at one input, which it names. You write the name: `funext x`.

```commit
id: b
kind: choice
prompt: On the same goal, `(fun x : Nat => 0 + x) = (fun x => x)`, you type `funext x`. What is the goal after it?
choice: x | `(fun x => 0 + x) = fun x => x` again, now with `x : Nat` in the context. | misc=fence-name-in-scope
choice: y | `0 + x = x`, with `x : Nat` in the context. | correct
choice: z | `∀ x, 0 + x = x`, which still needs `intro x`. | misc=funext-is-forall
feedback: y | Right. `funext x` applies both functions to a new `x` and computes the applications, so no `fun` is left in the goal.
feedback: x | A new name in the context changes nothing in the goal unless the goal mentions it. The `x` inside `fun x =>` is the function's own name for its input; it is not the context's `x`. `funext x` does more than add a name: it applies both functions to the new `x`.
feedback: z | `funext x` does the introduction itself: the name you give it is the new variable. The goal is the two outputs at that input, with nothing left to introduce.
```

## LAB

:::lab proof-theater model=07-equality/examples/FunctionsEqual caption="What you're looking at: four proofs that each name a variable before they rewrite, with Lean's goals before and after every step and a SAFE or CHOICE badge on each."
Step through `zero_add_fun` first: it is the goal of both commits. Before each step, say what the goal will be. Then step through the other three; the lesson uses all of them.
:::

:::reveal a
Lean refuses. Here is the attempt and Lean's answer, from `demos/BinderFence.lean`. The comment above the `example` is Lean's output, locked in by `#guard_msgs` as in earlier chapters:

```lean src=chapters/07-equality/demos/BinderFence.lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  (fun x => 0 + x) = fun x => x

⊢ (fun x => 0 + x) = fun x => x
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  rw [Nat.zero_add]
```

"Did not find an occurrence of the pattern `0 + ?n`", although `0 + x` is printed two lines lower. The text is visible; the name inside it is not available.
:::

:::misconception M35 src=chapters/07-equality/demos/BinderFence.lean
`rw` cannot rewrite a part of the goal that mentions a name bound inside it: the `x` of `fun x =>`, of `∀ x,`, or of a function handed to {{name List.map}}. Name the variable first (`funext x`, `intro x`), then rewrite.
:::

:::reveal b
`0 + x = x`, with `x : Nat` in the context: the two functions, each applied to the new `x`. Lean also computes the application `(fun x => 0 + x) x` to its result `0 + x`, so the goal shows no `fun` at all. Now `rw [Nat.zero_add]` finds `0 + x`, with `?n` filled by `x`, and the goal becomes `x = x`, which `rw` closes with `rfl`.
:::

The state after `funext x`, as the Infoview shows it:

:::state 07-equality/examples/FunctionsEqual@b1 after

## REASON

### A bound name is a placeholder

If you picked "it finds `0 + x` and rewrites it", you read the goal as text, and the text does contain `0 + x`. The rewrite fails for a reason the text hides.

In `fun x => 0 + x`, the `x` is a **bound** name: the function introduces it, and it means "whatever input arrives". It exists only inside the function's body. Outside, there is no `x`. Rename it and nothing changes: `fun y => 0 + y` is the same function, the way f(x) = x² and f(t) = t² define the same f. Such names are called bound, and the others **free** ({{lesson 06-02}} treats both); a free name, like a variable or hypothesis in your context, refers to one fixed thing. Inside Lean, a bound name is stored as a position, "the input of this `fun`"; the letter is kept only for printing.

:::familiar math
On paper you meet bound names in ∫ f(t) dt, in Σ over k, and in "for all n". The integral does not depend on t, and you may rename t to s. The same holds here.
:::

:::familiar code
In code it is a parameter. `x => 0 + x` in a callback has an `x` that the code outside the callback cannot refer to.
:::

Now recall {{lesson 07-02}}. A rewrite rule such as {{name Nat.zero_add}} has a **pattern**, its left side `0 + ?n`, where `?n` is a hole. `rw` searches the goal for an **occurrence** of the pattern, fills the hole from the first one it finds, and replaces it. The filled rule must be an equation that makes sense where the goal lives, in its context. To rewrite `0 + x`, the hole would have to be `x`, and the rule would read `0 + x = x` with an `x` that, outside the function, refers to nothing. So `rw` passes over every candidate that mentions a bound name. The function's body is behind a fence.

:::figure I17 caption="What you're looking at: inside fun x =>, rw reaches 0 + n, which mentions only n from the context, and is refused at x * 1, which mentions the bound x; after funext x it reaches x * 1 too." misread="`rw` cannot reach inside `fun` at all"

:::lean src=chapters/07-equality/demos/BinderFence.lean
`rw` matches only parts of the goal that mention no variable bound inside the goal. On `(fun x => 0 + x) = fun x => x` it finds no occurrence of `0 + ?n`; after `funext x` the same rewrite succeeds.
:::

### Three fences

A binder is any piece of syntax that introduces a bound name. `fun x =>` is one; `∀ x,` is another, and so is a function handed to a list operation. `demos/BinderFence.lean` tries the same rewrite behind each:

```lean src=chapters/07-equality/demos/BinderFence.lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  ∀ (x : Nat), 0 + x = x

⊢ ∀ (x : Nat), 0 + x = x
-/
#guard_msgs in
example : ∀ x : Nat, 0 + x = x := by
  rw [Nat.zero_add]
```

`List.map f xs` applies the function `f` to every element of the list `xs`; `xs.map f` is the same call. Its card, from `demos/PrintEquality.lean`:

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: List.map.{u_1, u_2} {α : Type u_1} {β : Type u_2} (f : α → β) (l : List α) : List β -/
#guard_msgs in
#check List.map
```

Read past the universe levels `.{u_1, u_2}`: given a function from `α` to `β` and a list of `α`s, it returns a list of `β`s. The fence is the `fun x =>` handed to it, not {{name List.map}} itself:

```lean src=chapters/07-equality/demos/BinderFence.lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  List.map (fun x => 0 + x) xs = List.map (fun x => x) xs

xs : List Nat
⊢ List.map (fun x => 0 + x) xs = List.map (fun x => x) xs
-/
#guard_msgs in
example (xs : List Nat) : xs.map (fun x => 0 + x) = xs.map (fun x => x) := by
  rw [Nat.zero_add]
```

### The fence keeps out a name, not a region

The fence keeps out every term that mentions the bound name, and only those, as figure I17 shows. In `demos/FenceIsTheName.lean`, the function body holds two candidates: `0 + n`, where `n` is a variable of the context, and `x * 1`, which mentions the bound `x`. The first rewrite reaches into the function:

```lean src=chapters/07-equality/demos/FenceIsTheName.lean
/--
error: unsolved goals
n : Nat
⊢ (fun x => x * 1 + n) = fun x => x + n
-/
#guard_msgs in
example (n : Nat) : (fun x : Nat => x * 1 + (0 + n)) = (fun x => x + n) := by
  rw [Nat.zero_add]
  done
```

`0 + n` became `n`, inside the `fun`. (`done` fails when a goal is left, so the comment shows the goal after the rewrite.) The same file shows that `rw [Nat.mul_one]` on that goal finds no occurrence of `?n * 1`, and that after `funext x` it does. So read a refusal as a question about names: does the part you want to rewrite mention a variable that the goal itself introduces?

### Naming x yourself does not help

If `rw` cannot pick `x` for the hole, why not hand it `x` yourself, as `Nat.zero_add x`?

:::read-the-error 07-equality/demos/FenceNameOutOfScope
- Lean underlines the `x` inside `Nat.zero_add x`, on line {{fact 07-equality/demos/FenceNameOutOfScope first_error_line}}: the rewrite never starts, because its argument does not make sense.
- "Unknown identifier `x`" means that no name `x` exists where you typed it. You typed it in the tactic, which lives in the goal's context, and the context is empty.
- The real cause is the one from commit a: the `x` printed in the goal is bound by `fun x =>`. Seeing a name in the goal does not put it in the context.
- The second error, at `by`, follows from the first: the failed line changed nothing, so the goal is still open, as Lean prints it. The fix is to bring a variable into the context first: `funext x`, then `rw [Nat.zero_add]`.
:::

### funext: equal outputs everywhere, equal functions

When are two functions equal? A mathematician answers: when they give the same output at every input. That is **function extensionality**: f = g exactly when f(x) = g(x) for all x. A programmer knows two functions with different code can behave the same, and here only behaviour counts.

In Lean this principle is a theorem in the library, named `funext`, and the tactic {{tactic funext}} applies it. It turns the goal `f = g` into the goal `f x = g x` for a new variable `x`, the name you give, about which nothing is assumed. Lean then computes each application of a `fun` to `x`, which is why the goal after `funext x` reads `0 + x = x`. Because `f = g` and "f x = g x for every x" are equivalent, `funext x` never turns a provable goal into an unprovable one: it is SAFE.

:::fold Write something before opening: a goal `f = g` between functions means "for every input, the same output". So why does `intro x` not work on it?
Because the goal is an equation, not a `∀`. Its meaning involves every input, but its form is `_ = _`, and `intro` works on the form. `demos/FunextTheorem.lean` pins Lean's refusal:

```lean src=chapters/07-equality/demos/FunextTheorem.lean
/--
error: Tactic `introN` failed: There are no additional binders or `let` bindings in the goal to introduce

⊢ (fun x => 0 + x) = fun x => x
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  intro x
```

`funext` is the bridge from the `=` form to the "for every input" meaning.
:::

:::fold Write something before opening: what if you write `funext` with no name?
Lean then reuses the function's own name and marks it with a dagger, as an inaccessible name ({{lesson 04-01}}). From `demos/FunextTheorem.lean`:

```lean src=chapters/07-equality/demos/FunextTheorem.lean
/--
error: unsolved goals
x✝ : Nat
⊢ 0 + x✝ = x✝
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext
  done
```

`x✝` is a name of the context now, not a bound name: `rw [Nat.zero_add]` can fill its hole with it, and the same file's next example does exactly that. What you cannot do is type `x✝` yourself, say in `Nat.zero_add x✝`. Give `funext` a name and the question never comes up.
:::

Lean's kernel does not take this principle for granted. `funext` is proved from one of the axioms Lean adds to its logic, and `#print axioms` names it:

```lean src=chapters/07-equality/demos/FunextTheorem.lean
/-- info: 'funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms funext
```

`Quot.sound` is one of the three standard axioms that {{lesson 03-03}} lists. A **quotient** is a type built by declaring some values equal, the way the fractions 1/2 and 2/4 are one number; `Quot.sound` says that values declared equal are equal. It does not make a proof classical. (Another of the three standard axioms, `propext`, says that two statements that imply each other are equal.) Expect it in the axiom list of any proof that uses `funext`. The proof behind `∀` that names its variable with `intro` uses none:

```lean src=chapters/07-equality/demos/FunextTheorem.lean
/-- info: 'FunextTheorem.zero_add_all' does not depend on any axioms -/
#guard_msgs in
#print axioms zero_add_all
```

:::deeper
The library's statement, with `#check`:

```lean src=chapters/07-equality/demos/FunextTheorem.lean
/--
info: funext.{u, v} {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x} (h : ∀ (x : α), f x = g x) : f = g
-/
#guard_msgs in
#check funext
```

Read past the universe levels: give `funext` a proof `h` that `f x = g x` for every `x`, and it returns `f = g`. The type `β x` may depend on the input, which this lesson never needs. Exercise `07-04-ex1` asks you to prove the same statement for functions on `Nat` with the tactic.
:::

### Behind ∀: intro

The second fence has a move you already know. `∀ x : Nat, 0 + x = x` is a function type ({{lesson 06-01}}), and `intro x` ({{lesson 04-03}}) names its variable. After it, `0 + x` mentions a name of the context, and the rewrite goes through:

:::state 07-equality/examples/FunctionsEqual@b3 after

### Through a map: rewrite the whole function

The third fence needs one more idea. Inside `List.map (fun p => p * 1) prices`, the body `p * 1` mentions the bound `p`, so `rw [Nat.mul_one]` cannot reach it. But the whole function `fun p => p * 1` carries its own binder inside it: as a whole, it mentions no name bound elsewhere in the goal, so `rw` can match it. So prove an equation between the two functions first, with `have` and `funext`, then rewrite with that equation. The `have` line carries a CHOICE badge because its statement is yours to choose: a false `have` statement would be a goal you cannot prove. This one is true, so it is a CHOICE that is harmless here.

Both two-handed examples run in the lab.

:::two-handed math name="the doubling sequence"
A sequence of natural numbers is a function from `Nat` to `Nat`, and two sequences are equal when they agree term by term. The sequence `2 * n` is the sequence `n + n`, by {{name Nat.two_mul}}:

```lean src=chapters/07-equality/examples/FunctionsEqual.lean
theorem double_seq : (fun n : Nat => 2 * n) = (fun n => n + n) := by
  funext n -- @at d1 -- @safe
  rw [Nat.two_mul] -- @at d2 -- @safe
```

`funext n` says "take the n-th term of each".
:::

:::two-handed code name="the price map"
A pricing step multiplies every price by one. The list comes out unchanged:

```lean src=chapters/07-equality/examples/FunctionsEqual.lean
theorem price_map (prices : List Nat) :
    prices.map (fun p => p * 1) = prices.map (fun p => p) := by
  have hf : (fun p : Nat => p * 1) = (fun p => p) := by -- @at p1 -- @choice
    funext p -- @at p2 -- @safe
    rw [Nat.mul_one] -- @at p3 -- @safe
  rw [hf] -- @at p4 -- @safe
```

`hf` is an equation between two functions, so its left side, the whole `fun p => p * 1`, is the pattern. The rewrite replaces it inside the {{name List.map}}, and both sides become the same.
:::

In the price map, after `rw [hf]` the two sides are identical, and `rw`'s closing `rfl` ends the proof. Before that rewrite, the context holds `hf`:

:::state 07-equality/examples/FunctionsEqual@p1 after

Where the fence is, and what opens it:

| The part to rewrite sits in | The fence | Open it with |
|---|---|---|
| `(fun x => …) = (fun x => …)` | `fun x =>` | `funext x` |
| `∀ x, …` | `∀ x,` | `intro x` ({{lesson 04-03}}) |
| `xs.map (fun x => …)` | the `fun x =>` handed to {{name List.map}} | a `have` that proves the function equation by `funext x`, then `rw` with it |
| any goal, a part that mentions no bound name | none | `rw` directly |

:::preview
Chapter 10 teaches `simp`, a tactic that rewrites with a list of equations and can rewrite behind binders. Here, from `demos/SimpOnlyPreview.lean`, it proves the map goal in one line:

```lean src=chapters/07-equality/demos/SimpOnlyPreview.lean
example (xs : List Nat) : xs.map (fun x => 0 + x) = xs.map (fun x => x) := by
  simp only [Nat.zero_add]
```

Until then, name the variable with `funext` or `intro`, or pack the function into a `have`.
:::

:::paper
Two functions are equal when they agree at every input. Let x be an arbitrary natural number. The function on the left sends x to 0 + x, and 0 + x = x for every natural number. The function on the right sends x to x. So both send x to x. Since x was arbitrary, they agree at every input, and so they are equal.
:::

:::not-proved
These theorems are about `Nat` and `List Nat`, with the library's `+` and `*`. They say nothing about machine integers that wrap around, or about a price list in a real system. Equality of functions here is equality of their outputs, from function extensionality, which rests on an axiom. The axioms of the worked file: {{fact 07-equality/examples/FunctionsEqual axioms}}.
:::

:::from-code
Two request handlers are equal as functions when they return the same response for every request, whatever their code looks like. When `rfl` cannot compute two functions to the same term, as in this lesson, `funext` lets you argue about behaviour instead. A test checks some inputs; `funext` makes you argue for an arbitrary one.
:::

:::from-math
This is function extensionality. In set theory it follows from the axiom of extensionality: a function is its graph, a set of pairs, and sets with the same elements are equal. A sequence in ℕ is a function ℕ → ℕ, so equality of sequences term by term is a special case. In Lean's type theory a function is not a set of pairs, and the principle does not follow from the base rules; the library derives it from `Quot.sound`, the axiom that `#print axioms funext` names.
:::

## IN YOUR EDITOR

Open `chapters/07-equality/examples/FunctionsEqual.lean` and put the cursor at the end of line {{fact 07-equality/examples/FunctionsEqual#b1 line}}, the `funext x` line of `zero_add_fun`. The Infoview shows:

:::state 07-equality/examples/FunctionsEqual@b1 after

Move the cursor to the line above and compare: the equation between two functions becomes an equation between two numbers, and `x` appears in the context. Then check this lesson's exercises from the repository root:

```sh
./prove check 07-04
```

To check the worked file on its own, run `./prove check chapters/07-equality/examples/FunctionsEqual.lean`. You should see:

:::expected 07-equality/examples/FunctionsEqual

## PRACTICE

**Warm-up** (`07-04-ex1`): three equations behind binders, two between functions and one behind `∀`; name the variable, then finish.

**Core, code** (`07-04-ex2`): a price map with `0 + 1 * p`, which needs two rewrites behind the fence; prove the function equation, then rewrite with it.

**Core, math** (`07-04-ex2m`): two sequence identities, the doubled numbers and the products of consecutive numbers.

Do either Core variant; both count.

**Read the proof state** (`07-04-st`, off the clock): a teammate named one input of a two-input function and then rewrote, and Lean refused. Say why, then prove the statement.

:::exercises

## EXPLAIN IT

Open `chapters/07-equality/NOTES.md` (run `./prove notes 07` first if it does not exist yet) and answer the three prompts under 07-04, about the Core exercise you did (`07-04-ex2` or `07-04-ex2m`).

Compare your answers with "07-04 check your explanation" in `chapters/07-equality/HINTS.md`.

## CARDS

```card
id: 07-04-a
q: Why can `rw [Nat.zero_add]` not rewrite `0 + x` inside `fun x => 0 + x`?
a: The `x` is bound by the `fun`: it exists only inside the function, so `rw` cannot fill its hole `?n` with it. Name a variable first with `funext x` (or `intro x` behind `∀ x,`).
```

```card
id: 07-04-b
q: What goal does `funext x` leave for a goal `f = g` between two functions?
a: `f x = g x` for a new variable `x` in the context, with each `fun` applied to `x` computed, so `(fun x => 0 + x) = fun x => x` becomes `0 + x = x`.
```
