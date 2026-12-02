---
id: 06-02
title: Bound and free names
minutes: 37
track: core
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
lab_model: 06-quantifiers/examples/FreshNames
figures: [I53]
recall: [06-01-a, 04-06-a, 04-03-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 06-01}} on `∀`, one from {{lesson 04-06}} on where Lean's underline points, and one from {{lesson 04-03}} on what `intro` does. The last one matters most today. You know that `intro` puts a new name into the context. This lesson asks what happens when that name is already taken.

## COMMIT

This lesson adds no tactic and no notation. It is about names: which number a name stands for, and what a statement claims once you read its names correctly.

In {{lesson 06-01}}, `intro x` on a goal `∀ x : Nat, …` named an arbitrary number `x`, one you cannot choose. Here a teammate used the name `x` twice: once for a parameter before the colon, and once for the number the `∀` ranges over.

```lean
-- Meant: every number at least `x` is at least 5.
theorem all_above_five (x : Nat) (h : x > 5) : ∀ x : Nat, x > 5 := by
  intro x -- @at s1 -- @safe
  exact h -- @at s2 -- @safe
```

```commit
id: a
kind: choice
prompt: The parameter `x` comes with `h : x > 5`, and the statement after the colon binds a second `x` with `∀`. The proof is `intro x`, then `exact h`. What does Lean do?
choice: x | Accepts it: `h` says `x > 5`, which is the goal. | misc=M19
choice: y | Refuses `exact h`: the `x` in the goal is a new variable, unrelated to the `x` in `h`. | correct
choice: z | Refuses the statement: the name `x` is declared twice. | misc=shadow-is-error
feedback: x | The two `x`s look alike, but they are two variables. `h` came with the parameter. The `∀` brings a new variable, which any number can fill, and `intro x` names that one. A fact about the parameter says nothing about an arbitrary number, even when both are written `x`.
feedback: y | Right. After `intro x`, the goal is about the arbitrary number that `intro` named, and `h` is still about the parameter. The reveal shows how the state tells them apart.
feedback: z | Lean allows a binder to reuse a name that is already in use. Inside the binder, the name means the new variable, and the old one is still there under a label Lean picks. The statement is accepted; the error is on a later line.
```

The second question is about the opposite case: one statement, written with two different names.

```commit
id: b
kind: choice
prompt: Does `theorem same_statement : (∀ x : Nat, x < x + 1) = (∀ y : Nat, y < y + 1) := rfl` compile?
choice: x | No: renaming the variable makes a different statement. | misc=rename-changes-statement
choice: y | Yes: the two sides are one statement spelled two ways; a bound name is a placeholder. | correct
choice: z | Yes, because both sides are true, and `rfl` equates any two true statements. | misc=rfl-compares-truth
feedback: x | Read both sides aloud: "every natural number is less than its successor". The letter is not part of what is claimed. Lean agrees, and the reveal shows its verdict.
feedback: y | Right. `x` and `y` only mark the places that the `∀` fills, so both sides are the same statement, and `rfl` accepts it.
feedback: z | `rfl` does not ask whether the two sides are true. It checks that they are the same after unfolding definitions and computing, which {{lesson 03-01}} called definitionally equal. The reveal shows two true statements that `rfl` refuses to equate.
```

## LAB

:::lab proof-theater model=06-quantifiers/examples/FreshNames caption="What you're looking at: one statement proved twice, with Lean's own goals after each step, then a third proof that still needs the parameter after reusing its name."
Before each step, say which names the state will show, and which number `hn` is about. At the `intro` step of the second proof, predict the label Lean gives the parameter before you look. In the third proof, how does the last line reach the parameter?
:::

:::reveal a
Lean refuses `exact h`. Here is what `./prove check` prints for `demos/ShadowedName.lean`:

{{output 06-quantifiers/demos/ShadowedName}}

The statement is accepted, and so is `intro x`. Right after `intro x`, Lean shows {{goals 06-quantifiers/demos/ShadowedName@s1}}: the parameter is listed as `x✝`, and `h` is about `x✝`. The goal is about the new `x`. They are two variables, and `h` says nothing about the second one.
:::

:::misconception M19 src=chapters/06-quantifiers/demos/ShadowedName.lean
Two variables can share a name. The name is a label for the reader; Lean tracks which binder each variable came from. When two variables in the context carry the same label, the state shows the older one with a dagger, `x✝`, so you can tell them apart.
:::

:::reveal b
It compiles. The two sides are one statement, so `rfl` proves the equation. The theorem is in `demos/NamesInScope.lean`:

```lean
/-- Two spellings of one statement, compared by `rfl`. -/
theorem same_statement : (∀ x : Nat, x < x + 1) = (∀ y : Nat, y < y + 1) := rfl
```

{{output 06-quantifiers/demos/NamesInScope}}

Two different true statements are another matter. `demos/TrueButDifferent.lean` asks `rfl` to equate `∀ x : Nat, x < x + 1` with `∀ x : Nat, 0 ≤ x`, both true, and Lean refuses:

{{output 06-quantifiers/demos/TrueButDifferent}}

The last line names what `rfl` checks: a definitional equality, the same term after unfolding and computing ({{lesson 03-01}}). Truth does not enter into it. The same file's `notation_only` shows the other side: `rfl` does equate `∀ x : Nat, x > 0` with `∀ x : Nat, 0 < x`, because `x > 0` unfolds to `0 < x`. Two true propositions are equal in Lean all the same, by `propext` ({{lesson 05-06}}), which turns "each implies the other" into `=`; but that takes an argument for each direction, not `rfl`.
:::

## REASON

### Bound and free, from first principles

If you picked "accepts it" in commit a, you read the two `x`s as one variable because they have one spelling. To see why they are two, start with what a name in a statement can mean.

A **binder** introduces a name and marks out where it means something. In `∀ x : Nat, x > 5`, the binder is `∀ x : Nat` and its **body** is `x > 5`; the body is the **scope** of `x`. Inside its scope, `x` is **bound**: it stands for whatever value the binder supplies. A name that no binder in the statement supplies is **free**: its meaning must come from outside, from a parameter before the colon or from a definition.

:::familiar math
In the sum ∑ i for i from 1 to n, the index i is bound: the sum supplies its values, 1 to n, and outside the sum it means nothing. The letter n is free: the value of the sum depends on it. Write j for i and nothing changes. The same holds for the x in ∫₀¹ f(x) dx and in "the set of all x with x > 5".
:::

:::familiar code
In `fun x => x + y`, the parameter `x` is bound by `fun` and `y` is free: the function's meaning depends on whatever `y` is where the function is written. Rename `x` to `z` everywhere in the function and it computes the same thing.
:::

Lean has three binders that matter here: `∀ x` ({{lesson 06-01}}), `fun x =>` ({{lesson 01-03}}, or {{lesson 01-00}} on the fast lane), and `∃ x`, which {{lesson 06-03}} opens. The parameters of a theorem are binders too: `(x : Nat)` before the colon binds `x` for the whole statement and the whole proof.

### Every name must be bound somewhere

A free name that nothing binds has no meaning, and Lean refuses it (`demos/NamesInScope.lean`):

```lean
/--
error: Unknown identifier `x`

Note: It is not possible to treat `x` as an implicitly bound variable here because the `autoImplicit` option is set to `false`.
-/
#guard_msgs in
example : x > 0 := by
  sorry
```

The note is about plain Lean, which by default turns an unknown name into an extra argument; the course switches that off, so the slip is an error ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane).

:::lean src=chapters/06-quantifiers/demos/NamesInScope.lean
A free name in a statement must be bound outside it, by a parameter before the colon or by a definition. With `autoImplicit` off, a name that nothing binds is an "Unknown identifier" error.
:::

### Renaming a bound variable changes nothing

Commit b showed `rfl` proving `(∀ x : Nat, x < x + 1) = (∀ y : Nat, y < y + 1)`. A bound name only marks the places its binder fills, so renaming it, consistently, gives the same statement. On paper this is called **alpha-equivalence**. The course's statement lock ({{lesson 00-05}}) works the same way: it compares the terms Lean built, not the text, so bound names do not matter to it. Separately, `./prove check` refuses any edit outside a GAP region, so in an exercise you cannot rename a bound variable in a locked statement at all; `rfl`, as in commit b, is where you can watch a renaming change nothing.

Renaming must be consistent, and it must not grab a name that already means something inside the body. That second rule is where today's trouble starts.

:::deeper
How can `rfl` ignore names? Inside Lean, a term refers to a bound variable by its distance to its binder ("the variable bound one level up"), not by its name; the name is kept beside the binder only for display. This nameless representation goes back to N. G. de Bruijn, "Lambda calculus notation with nameless dummies" (1972). So `∀ x, x < x + 1` and `∀ y, y < y + 1` are stored as the same term, apart from the display name.
:::

### Shadowing and the dagger

A binder may reuse a name that is already in scope. Inside its scope the name means the new variable, and the outer one is **shadowed**: still there, but out of reach by that name. Lean allows this, which is why commit a's statement was accepted.

After `intro x` in `all_above_five`, the context holds two variables written `x`: the parameter and the new arbitrary number. The state shows the older one with a dagger, `x✝`, read "x dagger": {{lesson 04-01}}'s mark for a name no text you write can refer to. It is the same variable, with the same hypothesis `h` about it; only its label changed.

:::figure I53 caption="What you're looking at: the parameter x and the bound x drawn as nested scopes, with h tied to the outer one; after intro x, the card relabels the parameter x✝, and h still points to it." misread="`x✝` is a bug"

`intro` with no name gives a dagger too. In `demos/NamesInScope.lean`, a bare `intro` on `∀ n : Nat, n < n + 1` leaves:

:::state 06-quantifiers/demos/NamesInScope@s1 after

You cannot type `n✝`, and here you do not need to: `exact Nat.lt_add_one _` closes the goal, the `_` filled from the goal ({{lesson 03-03}}). A dagger is not a bug. It says that a variable exists but has no name you can write.

It matters when a proof has to name the hidden variable. `demos/ReusedNameFails.lean` takes the statement of the lab's third proof, `param_needed_same`, reuses the parameter's name with `intro n`, and then types `n` where it means the parameter:

{{output 06-quantifiers/demos/ReusedNameFails}}

After the `intro`, the text `n` reaches only the new number, so `Nat.le_refl n` proves `n ≤ n` where `n✝ ≤ n✝` is wanted. The lab's proof writes `Nat.le_refl _` and lets unification find `n✝`; a fresh name in the `intro`, such as `m`, keeps the parameter typable and is easier to read. Lean keeps the two variables apart whatever their labels; only the text you can type depends on the labels.

### Read the error

Now commit a's error, line by line.

:::read-the-error 06-quantifiers/demos/ShadowedName
- Lean underlines `exact h`, on line {{fact 06-quantifiers/demos/ShadowedName first_error_line}}. The statement and `intro x` were accepted; the types failed to match on this line.
- "`h` has type `x✝ > 5`": `h` is about the parameter. The dagger marks the parameter, relabelled because the bound `x` took its name.
- "but is expected to have type `x > 5`": the goal is about the new `x`, the arbitrary number `intro` named. `h` says nothing about it.
- The real cause is the statement, not the proof. Rename the bound variable to `y`: the statement says `∀ y : Nat, y > 5`, every natural number is greater than 5, which is false at 0. No line after `intro` can prove it. The fix is to state what was meant: drop the inner `∀` and prove `x > 5` (that is `h`), or claim that every number at least `x` is at least 5, `∀ y : Nat, y ≥ x → y ≥ 5` (`≥` is typed `\ge`). Lean checks the proof; you own the statement.
:::

### The same trap, in mathematics and in code

:::two-handed math name="the divisor that hid"
A teammate wants to record: "if `a` is positive, then every divisor of `a` is positive" (`∣` is read "divides", typed `\mid`). They write `demos/DivisorHid.lean`:

```lean
-- Meant: if `a` is positive, then every divisor of `a` is positive.
theorem divisors_of_a (a : Nat) (h : 0 < a) : ∀ a : Nat, a ∣ a → 0 < a := by
  intro a -- @at s1 -- @safe
  sorry
```

The `∀` reuses the name `a`, so it binds a new variable, unrelated to the parameter, and the divisor never meets the number it should divide. Rename the bound `a` to `d`: every `d` that divides itself is positive. Every number divides itself, so that says every natural number is positive. That is false at 0, and no proof can finish it. The statement they meant names the divisor `d` and keeps `a` for the parameter: `∀ d : Nat, d ∣ a → 0 < d`.
:::

:::two-handed code name="the limit that hid"
A request is its cost in milliseconds, a `Nat`. A teammate wants to record: "if the limit is at most 100, every request within the limit is within 100." They write `demos/LimitHid.lean`:

```lean
theorem under_limit (limit : Nat) (h : limit ≤ 100) : ∀ limit : Nat, limit ≤ 100 := by
  intro limit -- @at s1 -- @safe
```

The `∀` reuses the name `limit`, so it binds a new variable, unrelated to the parameter, and the request never appears. Rename the bound `limit` to `r`: every number is at most 100. False, and stuck. The statement they meant names the request `r` and keeps `limit` for the parameter: `∀ r : Nat, r ≤ limit → r ≤ 100`.
:::

In both, the state after the `intro` shows the parameter with a dagger, and the hypothesis is about it. The divisor:

:::state 06-quantifiers/demos/DivisorHid@s1 after

The limit:

:::state 06-quantifiers/demos/LimitHid@s1 after

You prove the intended statement in the Core exercise, in whichever version you choose.

### Whose letters are they?

A library lemma's letters are bound, like the `x` of a `∀`. Transitivity of divisibility says: for all a, b, c, if a divides b and b divides c, then a divides c. The core library calls it {{name Nat.dvd_trans}}, and `#check` shows its letters as parameters; with `@`, the same parameters appear after the colon, as a `∀` (`demos/BoundIndex.lean`):

```lean
/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

/-- info: @Nat.dvd_trans : ∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#check @Nat.dvd_trans
```

Curly braces mark implicit arguments, which Lean fills in ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane). With other letters, the law is the same statement, and `rfl` agrees:

```lean
/-- The same law with other letters, compared by `rfl`. -/
theorem dvd_trans_renamed :
    (∀ a b c : Nat, a ∣ b → b ∣ c → a ∣ c) = (∀ x y z : Nat, x ∣ y → y ∣ z → x ∣ z) := rfl
```

:::fold Write something before opening: in swapped_letters, which of your terms fills each of the lemma's letters?
The same file uses the lemma where your own letters are swapped: `swapped_letters` has `h1 : b ∣ a` and `h2 : a ∣ 12`, and its last line is `exact Nat.dvd_trans h1 h2`. Its state before that line is {{goals 06-quantifiers/demos/BoundIndex@s1}}. Lean matches `h1` against the lemma's `a ∣ b` and `h2` against its `b ∣ c`:

| The lemma's letter | Your term |
|---|---|
| `a` | `b` |
| `b` | `a` |
| `c` | `12` |

The result, the lemma's `a ∣ c`, becomes `b ∣ 12`, which is the goal. Your `a` and the lemma's `a` are different variables that share a letter.
:::

### The proof on paper

:::paper
Fill the blanks before you open the fold. The claim: if x ≥ 5, then every natural number y with y ≥ x satisfies y ≥ 5.

Let x be a natural number with x ≥ 5. Let y be an arbitrary natural number with ___. Since x ≥ 5 and ___, transitivity of ≤ gives y ≥ 5. Since y was ___, every y with y ≥ x satisfies y ≥ 5.
:::

:::fold Write something before opening: what goes in the three blanks?
First blank: y ≥ x, the hypothesis that `intro y hy` names. Second blank: the same fact read as x ≤ y, so the chain is 5 ≤ x ≤ y, which {{name Nat.le_trans}} turns into 5 ≤ y. Third blank: arbitrary, which is what makes the conclusion hold for every y; in Lean, `intro y` is that sentence. Notice the fresh letter: writing "let x be an arbitrary natural number with x ≥ x" would be the slip of commit a, on paper.
:::

:::not-proved
`succ_above_fresh` and `succ_above_same` are about `Nat` only, and they rest on the library lemma {{name Nat.lt_add_one}}, which the kernel checked when the library was built; their axioms: {{fact 06-quantifiers/examples/FreshNames axioms}}. Renaming a bound variable changes nothing the kernel checks, so a fresh name makes a proof easier to read, never more correct. What a check cannot tell you is whether a name means what you intended: `all_above_five` was a well-formed statement that claimed something false.
:::

:::from-code
Most languages allow shadowing: an inner `let x` hides an outer `x` until its block ends. Some style checkers warn about it, because the outer value silently drops out of reach. The same slip happens in property-based tests: the generator's parameter reuses the name of the configured limit, and the test then checks a claim about every generated number instead of the requests under that limit, as `under_limit` did. Lean allows shadowing too, and the proof state keeps the hidden variable visible as `x✝`.
:::

:::from-math
Renaming a bound variable is alpha-conversion, and the danger it guards against is variable capture: substituting y for x in ∀ y, x < y must not produce ∀ y, y < y. Lean's terms refer to bound variables by position, not by name, so substitution cannot capture. Names matter only to the reader, and the proof state marks with a dagger any name you cannot use to reach its variable.
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/demos/ShadowedName.lean` and put the cursor at the end of the `intro x` line. The Infoview shows:

:::state 06-quantifiers/demos/ShadowedName@s1 after

Move the cursor to the end of the line before and compare: there the context holds one `x`, and the goal still starts with `∀`. Then check this lesson's exercises from the repository root:

```sh
./prove check 06-02
```

To check the worked file on its own, run `./prove check chapters/06-quantifiers/examples/FreshNames.lean`. You should see:

:::expected 06-quantifiers/examples/FreshNames

## PRACTICE

**Warm-up** (`06-02-ex1`): three statements with a parameter and a number bound by `∀`. One is worked; in the second, a supplied `intro` reuses the parameter's name and you finish from the state; in the third, you write the `intro` under a fresh name.

**Core, code** (`06-02-ex2`): the limit that hid. Refute what the teammate's inner statement says, then prove what they meant.

**Core, math** (`06-02-ex2m`): the divisor that hid. The same skill with divisibility: a `∀ a` under a parameter `a`.

Do either Core variant; both count.

**Read the proof state** (`06-02-st`, off the clock): read the state of `demos/ShadowedName.lean` after `intro x`, write down which `x` each name means and what the statement claims, then prove the version its author meant.

:::exercises

## EXPLAIN IT

Open `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` first if it does not exist yet) and answer the three prompts under 06-02, about the Core exercise you did (`06-02-ex2` or `06-02-ex2m`).

Compare your answers with "06-02 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## CARDS

```card
id: 06-02-a
q: After `intro x` on a goal `∀ x : Nat, …` when a parameter is already called `x`, what does the proof state show?
a: The parameter as `x✝` and the new arbitrary value as `x`; hypotheses about the parameter now mention `x✝`.
```

```card
id: 06-02-b
q: Are `∀ x : Nat, x < x + 1` and `∀ y : Nat, y < y + 1` different statements?
a: No. Bound names are placeholders, and `rfl` proves the two equal. The statement lock compares the terms Lean built, so bound names do not matter to it.
```
