---
id: 07-02
title: "rw is find-and-replace with a proven equation"
minutes: 43
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [rw, symm]
constructs: [congrArg, Eq.symm, Eq.trans, Eq.subst, Nat.add_zero, Nat.zero_add, Nat.add_comm, "#check", _comm, _assoc, Nat.add_assoc, Nat.mul_comm, Nat.mul_assoc, Nat.mul_one, Nat.one_mul, Nat.mul_zero, Nat.zero_mul, Nat.mul_add, Nat.two_mul]
requires: []
lens: both
lab: tactic-predictor
lab_model: 07-equality/demos/RewriteTargets
figures: [I15]
recall: [07-01-a, 04-04-a, 03-04-b]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson builds on {{lesson 07-01}}, {{lesson 04-04}} and {{lesson 03-04}}: why `rfl` proves `n + 0 = n` and refuses `0 + n = n`, what `have` adds to a proof state, and how to read `Nat.dvd_trans hab hbc` aloud. In 03-04 you handed proofs to a library fact as arguments. Here you hand a proof of an equation to a tactic, and the tactic uses it to edit the goal.

## COMMIT

In {{lesson 07-01}}, `rfl` refused `0 + n = n` because computing cannot get past the variable `n`. The equation is still true, and the library has a proof of it, {{name Nat.zero_add}}. This lesson is about the tactic that puts such a proof to work: {{tactic rw}}, short for "rewrite". `rw [h]` finds the left side of the equation `h` in the goal and replaces it with the right side.

```commit
id: a
kind: choice
prompt: "`Nat.add_comm` says `n + m = m + n` for all numbers `n` and `m`. The goal is `a + b + c = c + (b + a)`. What is the goal after `rw [Nat.add_comm]`?"
choice: x | `b + a + c = c + (b + a)`: the innermost sum, `a + b`, is swapped. | misc=rw-innermost-first
choice: z | `c + (b + a) = a + b + c`: every sum in the goal is swapped. | misc=rw-rewrites-every-match
choice: y | `c + (a + b) = c + (b + a)`: the whole left side, `(a + b) + c`, is swapped. | correct
choice: w | Nothing: `rw` picks the swap that makes the two sides equal, and the goal closes. | misc=M34
feedback: x | Evaluation starts inside; the search of `rw` takes each piece before the pieces inside it. It tries the whole left side, `(a + b) + c`, before the sum `a + b` inside it, and that whole side already fits `?n + ?m`.
feedback: y | Right. `rw` fills the pattern `?n + ?m` at the first piece that fits, and it meets the whole left side, `(a + b) + c`, before the sums inside it. The lab runs every candidate.
feedback: z | `rw` fills its pattern once, at the first match, and then replaces copies of that one piece only. `c + (b + a)` on the right is a different piece, so it stays.
feedback: w | `rw` does not look for the swap that helps. It takes the first match, whatever that does to the goal; here the goal stays open.
```

The second prediction uses `≤`, read "is at most" and typed `\le`.

```commit
id: b
kind: choice
prompt: "You have `h : a ≤ b` and the goal `a + 0 ≤ b`. What does `rw [h]` do?"
choice: y | Lean refuses: `rw` needs an equation or an "if and only if", and `h` is neither. | correct
choice: x | It replaces `a` by `b` and leaves the goal `b + 0 ≤ b`. | misc=M87
choice: z | It closes the goal: `a + 0` computes to `a`, so the goal is `h` itself, and `rw` uses `h` for it. | misc=rw-uses-hypotheses
feedback: x | Replacing one thing by another is safe only when the two are equal. `a ≤ b` does not say that `a` and `b` are equal, so `rw` cannot use it to swap one for the other, and Lean says so before it tries.
feedback: y | Right. `rw` checks what kind of fact `h` is before it searches the goal, and an inequality is not a rule it can rewrite with.
feedback: z | That is what `exact h` would do: `exact` checks types up to computation, and `a + 0` computes to `a`. `rw` does not look for a hypothesis that fits the goal; it rewrites with the one you name, and it refuses `h` because `h` is not an equation.
```

## LAB

:::lab tactic-predictor model=07-equality/demos/RewriteTargets caption="What you're looking at: the goal a + b + c = c + (b + a) and seven rewrites, each with a true equation. Lean ran every one on this goal at build time; pick one, predict, compare."
The goal has four `+` signs. On the left, `a + b + c` is `(a + b) + c`: `+` groups to the left, so the brackets are there even when Lean does not print them. That is an outer sum with the inner sum `a + b` inside it. On the right, `c + (b + a)` has an outer sum and the inner sum `b + a`. {{name Nat.add_comm}} says `n + m = m + n`, {{name Nat.zero_add}} says `0 + n = n`, and {{name Nat.add_assoc}} says `n + m + k = n + (m + k)`, which moves the brackets. Before you reveal a candidate, point at the `+` you expect it to change, and write the goal you expect after it. The candidate written `rw [← Nat.add_assoc]` uses the equation from right to left; the arrow `←` is read "from right to left" and typed `\l`.
:::

:::reveal a
`c + (a + b) = c + (b + a)`. The Predictor's first candidate shows it, and so does {{goals 07-equality/examples/ZeroAddRewrite@f1}} in the worked file. The candidate `rw [Nat.add_comm b c]` shows why the search meets `(a + b) + c` first: the left side holds no `b + c` at all. `demos/RewriteTargets.lean` pins Lean's answer:

```lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  b + c
in the target expression
  a + b + c = c + (b + a)

a b c : Nat
⊢ a + b + c = c + (b + a)
-/
#guard_msgs in
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm b c]
```
:::

:::misconception M34 src=chapters/07-equality/demos/RwSeesSyntax.lean
`rw` does not understand what the goal means. It looks for the rule's left side in the goal's text, written out as Lean stores it, replaces what it finds, then tries `rfl`. It does not choose the match that helps, and a sum hidden inside a definition is not in the text.
:::

:::reveal b
Lean refuses before it changes anything:

```lean
/--
error: Invalid rewrite argument: Expected an equality or iff proof or definition name, but `h` is a proof of
  a ≤ b
-/
#guard_msgs in
example (a b : Nat) (h : a ≤ b) : a + 0 ≤ b := by
  rw [h]
```

"Equality or iff proof" means a proof of `x = y` or of `p ↔ q`, read "p if and only if q" ({{lesson 05-04}}). The message also allows a definition's name; this chapter does not rewrite with names of definitions.
:::

:::misconception M87 src=chapters/07-equality/demos/RwInvalidArgument.lean
`rw` takes only equations and "if and only if" statements. Any other hypothesis, such as `h : a ≤ b`, gives "Invalid rewrite argument", even when the goal follows from it.
:::

## REASON

### Equal by proof, put to work

If you picked "`rw` picks the swap that makes the two sides equal", you read `rw` as a tactic that knows what the goal means. It does not. It is find-and-replace on the goal's text, made safe by a proved equation. By **the goal's text** this course means the term Lean stores for the goal, with every bracket written out, even the ones Lean does not print.

A word on words. {{lesson 07-01}} said that Lean **reduces** an expression when it computes. From here on, **rewrite** means what `rw` does: replace one side of a proven equation by the other.

{{lesson 07-01}} showed that `0 + n = n` is equal by proof, not by computation. The library proves it once, by induction, as {{name Nat.zero_add}}, and `rw` uses that proof:

```lean
theorem zero_add_rw (n : Nat) : 0 + n = n := by
  rw [Nat.zero_add] -- @at z1 -- @safe
```

:::state 07-equality/examples/ZeroAddRewrite@z1 both

The goal closed in one step. Here is what `rw [h]` does, for `h : lhs = rhs`, the way Lean runs it:

1. **Make a pattern.** The left side `lhs` becomes a pattern. Each argument of the rule you did not give becomes a **hole**, written `?n`: a blank that `rw` fills by matching. (It is not the `sorry` hole of {{lesson 03-03}}; it is the `?` hole of {{lesson 04-03}}.) `Nat.zero_add` takes one argument, so its pattern is `0 + ?n`.
2. **Find the first match.** Lean searches the goal's text for a piece with that shape, in a fixed order: each piece before the pieces inside it, and the whole left side, with everything inside it, before the right side. It fills the holes from the first piece that fits. Lean calls such a piece an **occurrence**. Here it is `0 + n`, with `?n := n`.
3. **Replace every copy.** Every copy of that filled-in piece becomes the right side, here `n`. Lean builds a proof that the old goal follows from the new one: equals substituted for equals.
4. **Try `rfl`.** If the goal is now `x = x`, `rw` closes it. This `rfl` is a cheap one, explained below.

:::figure I15 caption="What you're looking at: rw [Nat.add_comm] on a + b + c = c + (b + a) as a tree with the hidden bracket; the search order; the replacement and the cheap rfl; and a sum hidden inside eval." misread="`rw` matches by meaning, or starts with the innermost sum"

The replacing step makes every such rewrite SAFE ({{lesson 04-03}}): the new goal and the old one are equivalent, because the rule's two sides are equal. A rewrite can fail to find its pattern, or leave a messier goal, but it never loses a provable one.

### The text, not the meaning

`rw [Nat.zero_add]` on the optimiser rule of {{lesson 07-01}}, `(Expr.add (Expr.num 0) e).eval = e.eval`, finds nothing. The goal computes to `0 + e.eval = e.eval`, but its text has no `+` at all: the `+` sits inside the definition of `eval`. `rw` searches only the text. `demos/RwSeesSyntax.lean` pins Lean's answer:

```lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  ((Expr.num 0).add e).eval = e.eval

e : Expr
⊢ ((Expr.num 0).add e).eval = e.eval
-/
#guard_msgs in
example (e : Expr) : (Expr.add (Expr.num 0) e).eval = e.eval := by
  rw [Nat.zero_add]
```

Lean prints `Expr.add (Expr.num 0) e` with dot notation, as `(Expr.num 0).add e`; it is the same term. Two fixes, both from what you know:

- **Put the computed form in the text first.** `change 0 + e.eval = e.eval` ({{lesson 07-01}}) or `show` ({{lesson 04-04}}) restates the goal, Lean checks that both forms compute to the same thing, and then `rw [Nat.zero_add]` finds its pattern. The same demo file does it.
- **Choose the rule whose left side is in the text.** `d ∣ d` (read "d divides d", typed `\mid`) means `∃ c, d = d * c`; after `exists 1` the goal is `d = d * 1`. `rw [Nat.one_mul]` looks for `1 * ?n` and fails; `rw [Nat.mul_one]` looks for `?n * 1` and succeeds (the same demo file). Multiplication commutes, but the text `d * 1` is not the text `1 * d`.

### Which match, which direction, how many rules

Four facts settle the lab's seven rewrites.

**Holes are filled at the first match.** `rw [Nat.add_comm]` has the pattern `?n + ?m`. Every `+` in `a + b + c = c + (b + a)` fits it. The first one Lean meets is the whole left side, `(a + b) + c`, so `?n := a + b` and `?m := c`:

:::state 07-equality/examples/ZeroAddRewrite@f1 both

If you expected `b + a + c`, you expected the search to start inside, where evaluation starts. If you expected every sum swapped, you expected one fill for each match. Neither holds: one fill, at the first match, and then every copy of that one piece changes. In `every_copy` the first match is `a + b`, and both copies of it on the left change, so the goal closes:

```lean
theorem every_copy (a b : Nat) : (a + b) * (a + b) = (b + a) * (b + a) := by
  rw [Nat.add_comm] -- @at e1 -- @safe
```

:::fold Write something before opening: in the goal `a * (b + c) = a * c + a * b`, the left side is a product with a sum inside it, and the right side is a sum. Which sum does `rw [Nat.add_comm]` swap?
The sum inside the left side. The left side as a whole is a product, so it does not fit `?n + ?m`; the search goes into it before it moves on to the right side, finds `b + c`, and swaps it. The goal after `rw [Nat.add_comm]` is {{goals 07-equality/demos/RewriteTargets@s1}}, and `rw [Nat.mul_add]` then closes it (`left_side_first` in `demos/RewriteTargets.lean`). The right side's sum sits fewer brackets deep, but the order is not by depth: the whole left side, with everything inside it, comes first.
:::

**Arguments choose the instance.** With both arguments, `Nat.add_comm a b` has no holes: its pattern is `a + b` and nothing else. In `first_match` it finishes the job:

:::state 07-equality/examples/ZeroAddRewrite@f2 both

**`←` turns the rule round.** `rw [← Nat.add_assoc]` uses `n + m + k = n + (m + k)` from right to left: the pattern is `?n + (?m + ?k)`, and each match becomes `?n + ?m + ?k`.

:::state 07-equality/examples/ZeroAddRewrite@g1 both

The arrow has one trap. With `←` the pattern is the rule's right side, and the right side of {{name Nat.one_mul}}, `1 * n = n`, is a hole on its own. A pattern that is only a hole would match anything, so Lean refuses the rule before it searches. **Metavariable** is Lean's word for such a hole (`demos/RwInvalidArgument.lean`):

```lean src=chapters/07-equality/demos/RwInvalidArgument.lean
/--
error: Invalid rewrite argument: The pattern to be substituted is a metavariable (`?n`) in this equality
  ?n = 1 * ?n
-/
#guard_msgs in
example (k : Nat) : k * 1 = 1 * k := by
  rw [← Nat.one_mul]
```

**A list applies rules in order.** `rw [hk, hm, Nat.mul_add]` is three rewrites, each searching the goal the one before it left, with one `rfl` attempt at the end. `dvd_sum`, in the sum of multiples below, uses it.

### The `rfl` at the end is a cheap one

Here is the hypothesis `h : a = b` used as a rule. `closes` ends with nothing left; `stops` does not:

:::read-the-error 07-equality/demos/RwStopsShort
- Lean underlines the `by` of `stops`, on line {{fact 07-equality/demos/RwStopsShort first_error_line}}: the proof ended with a goal open, and Lean reports that where the proof began.
- The message lists the goal still open, `b + 0 = b`, under the context `h : a = b`. So the rewrite worked: `a` became `b`. What did not happen is the closing.
- The cause is the last step of `rw`. Its `rfl` does not unfold the definitions of `+` and `*`, so `b + 0` stays `b + 0`. The tactic `rfl` computes `b + 0` to `b` ({{lesson 07-01}}); the `rfl` inside `rw` does not.
- The fix: finish with the tactic `rfl` on its own line, or add the rule for `+ 0` to the list, `rw [h, Nat.add_zero]`. `then_rfl` and `one_more_rule` in `examples/ZeroAddRewrite.lean` do each.
:::

So `rw` does close goals itself, as `zero_add_rw` did, but only some. Its `rfl` succeeds when the two sides are then the same term. It does not unfold the definitions of `+` and `*`, so `b + 0 = b` stays open. Lean's built-in support for numerals still handles literals and `+ 1` steps, so `2 * 3 = 6` and `n + 2 = n + 1 + 1` close (the fold below pins both).

:::deeper
`rw [h]` runs `rewrite [h]` and then `with_reducible rfl`. `with_reducible` lets `rfl` unfold only definitions marked `@[reducible]`, and {{name Nat.add}} and `Nat.mul` are not among them. Numerals are different: Lean adds and multiplies them with built-in arithmetic, and it compares `n + 2` with `n + 1 + 1` by counting the `+ 1`s. `demos/RwCheapRfl.lean` (read only: `with_reducible` is not a course tactic) pins both sides of the line:

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  b + 0
is not definitionally equal to the right-hand side
  b

b : Nat
⊢ b + 0 = b
-/
#guard_msgs in
example (b : Nat) : b + 0 = b := by with_reducible rfl
```

```lean
example : (15 : Nat) + 1 = 16 := by with_reducible rfl

example (n : Nat) : n + 2 = n + 1 + 1 := by with_reducible rfl
```

```lean
example (n : Nat) (h : n = 2) : n * 3 = 6 := by
  rw [h]
```

The cheap `rfl` keeps `rw` fast: it never runs a recursive definition on a variable behind your back.
:::

### Rewriting with "if and only if"

{{lesson 05-04}} promised this. A proof of `p ↔ q` works as a rule too: `rw` replaces the statement `p` by `q`. Here `h` trades the goal `a ∣ c` for `b ∣ c`, which `hb` proves:

```lean
theorem dvd_of_iff (a b c : Nat) (h : a ∣ c ↔ b ∣ c) (hb : b ∣ c) : a ∣ c := by
  rw [h] -- @at i1 -- @safe
  exact hb -- @at i2 -- @safe
```

:::state 07-equality/examples/ZeroAddRewrite@i1 both

### Reading a lemma's name

To use a rule you need its name. Core Lean's convention: **the name spells the left side**, the side `rw` looks for. {{name Nat.mul_add}} reads "a product (`mul`) of something and a sum (`add`)": its left side is `n * (m + k)`.

| Part of the name | Meaning | Example |
|---|---|---|
| operations, in order | the left side, read from the outside in | {{name Nat.mul_add}}: `n * (m + k) = …`; `Nat.add_mul`: `(n + m) * k = …` |
| `zero`, `one`, `two` | a constant in that place | {{name Nat.zero_add}}: `0 + n = n`; {{name Nat.add_zero}}: `n + 0 = n`; {{name Nat.mul_zero}}: `n * 0 = 0` |
| `_comm` | the two sides swap the operands | {{name Nat.add_comm}}: `n + m = m + n` |
| `_assoc` | the brackets move | {{name Nat.add_assoc}}: `n + m + k = n + (m + k)` |

Guess, then check. `#check` prints a constant's name and statement. These are the cards of the rules this lesson and its exercises use, pinned in the course's file of cards:

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: Nat.add_zero (n : Nat) : n + 0 = n -/
#guard_msgs in
#check Nat.add_zero

/-- info: Nat.zero_add (n : Nat) : 0 + n = n -/
#guard_msgs in
#check Nat.zero_add

/-- info: Nat.add_comm (n m : Nat) : n + m = m + n -/
#guard_msgs in
#check Nat.add_comm

/-- info: Nat.add_assoc (n m k : Nat) : n + m + k = n + (m + k) -/
#guard_msgs in
#check Nat.add_assoc
```

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: Nat.mul_comm (n m : Nat) : n * m = m * n -/
#guard_msgs in
#check Nat.mul_comm

/-- info: Nat.mul_assoc (n m k : Nat) : n * m * k = n * (m * k) -/
#guard_msgs in
#check Nat.mul_assoc

/-- info: Nat.mul_one (n : Nat) : n * 1 = n -/
#guard_msgs in
#check Nat.mul_one

/-- info: Nat.one_mul (n : Nat) : 1 * n = n -/
#guard_msgs in
#check Nat.one_mul

/-- info: Nat.mul_zero (n : Nat) : n * 0 = 0 -/
#guard_msgs in
#check Nat.mul_zero

/-- info: Nat.zero_mul (n : Nat) : 0 * n = 0 -/
#guard_msgs in
#check Nat.zero_mul

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.two_mul (n : Nat) : 2 * n = n + n -/
#guard_msgs in
#check Nat.two_mul
```

A wrong guess is not a disaster. Lean says the name does not exist:

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- error: Unknown constant `Nat.add_zero_left` -/
#guard_msgs in
#check Nat.add_zero_left
```

That message is your protection when an assistant, a forum post or your memory offers a lemma name: `#check` it before you build on it. More names, such as the cancellation rules and the successor form, are in `CONCEPTS.md` under "More from the lesson".

### Equality as a value

A proof of `a = b` is a value, and library functions take one and return another. The first turns an equation round:

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: Eq.symm.{u} {α : Sort u} {a b : α} (h : a = b) : b = a -/
#guard_msgs in
#check Eq.symm
```

Read past `.{u}` and `Sort u` until chapter 41: they say the tool works for equations in any type. {{name Eq.symm}} `h` turns `h : a = b` into `b = a`. The tactic {{tactic symm}} does the same to the goal (`examples/EqualityTerms.lean`):

:::state 07-equality/examples/EqualityTerms@t1 both

:::deeper
Three more tools from the same file of cards, each used once in `examples/EqualityTerms.lean`:

```lean src=chapters/07-equality/demos/PrintEquality.lean
/-- info: Eq.trans.{u} {α : Sort u} {a b c : α} (h₁ : a = b) (h₂ : b = c) : a = c -/
#guard_msgs in
#check Eq.trans

/-- info: congrArg.{u, v} {α : Sort u} {β : Sort v} {a₁ a₂ : α} (f : α → β) (h : a₁ = a₂) : f a₁ = f a₂ -/
#guard_msgs in
#check congrArg

/-- info: Eq.subst.{u} {α : Sort u} {motive : α → Prop} {a b : α} (h₁ : a = b) (h₂ : motive a) : motive b -/
#guard_msgs in
#check Eq.subst
```

{{name Eq.trans}} chains two equations that share a middle term, the way {{lesson 07-05}}'s `calc` chains many:

```lean
theorem chain (a b c : Nat) (hab : a = b) (hbc : b = c) : a = c :=
  Eq.trans hab hbc
```

{{name congrArg}} applies a function to both sides: equal inputs give equal outputs. `(· + 1)` is short for `fun x => x + 1`; the dot `·`, typed `\.`, marks where the input goes ({{lesson 01-03}}, or {{lesson 01-00}} on the fast lane):

```lean
theorem add_one_both (a b : Nat) (h : a = b) : a + 1 = b + 1 :=
  congrArg (· + 1) h
```

{{name Eq.subst}} is the law of substitution itself. Its `motive` is the statement with a hole where `a` sits, a function from `α` to statements; given `a = b` and a proof that `a` fits the statement, it proves that `b` fits it too. You rarely write it; {{lesson 07-03}} meets the notation built on the same idea, `▸`.
:::

### A sum of multiples, twice

Both examples rewrite a goal until its two sides are the same text. The math one comes first.

:::two-handed math name="the sum of multiples"
If `a` and `b` are both multiples of `d`, so is their sum: `a = dk` and `b = dm` give `a + b = dk + dm = d(k + m)`. The last step is the distributive law. Lean uses it forward, on the right side: `d * (k + m)` becomes `d * k + d * m`, and the two sides meet. In Lean each rule is a reason you would cite on paper: two hypotheses, then distributivity, which core Lean calls {{name Nat.mul_add}}.

```lean
theorem sum_of_multiples (a b d k m : Nat) (hk : a = d * k) (hm : b = d * m) :
    a + b = d * (k + m) := by
  rw [hk] -- @at m1 -- @safe
  rw [hm] -- @at m2 -- @safe
  rw [Nat.mul_add] -- @at m3 -- @safe
```

The same file states it with divides. `dvd_sum` proves `d ∣ a + b` by naming the witness, `exists k + m`, and then the same three rules in one list:

```lean src=chapters/07-equality/examples/SumOfMultiples.lean
theorem dvd_sum (a b d k m : Nat) (hk : a = d * k) (hm : b = d * m) : d ∣ a + b := by
  exists k + m -- @at v1 -- @choice
  rw [hk, hm, Nat.mul_add] -- @at v2 -- @safe
```
:::

:::two-handed code name="the operand swap"
The optimiser is a peephole simplifier for chapter 02's expression trees: it applies rewrite rules such as `a + b ⇒ b + a` to subexpressions. A rule is sound when both sides evaluate to the same number for every subexpression. The `+` is hidden inside `eval` ("The text, not the meaning"), so the proof first restates the goal with the sums in the text, then rewrites.

```lean
theorem eval_add_comm (a b : Expr) : (Expr.add a b).eval = (Expr.add b a).eval := by
  show a.eval + b.eval = b.eval + a.eval -- @at o1 -- @safe
  rw [Nat.add_comm] -- @at o2 -- @safe
```

`show` is accepted because both sides compute to the same thing. Then `Nat.add_comm`'s first match is the left side, `a.eval + b.eval`, and the goal closes.
:::

The sum of multiples, one rule at a time. After `rw [hk]`, `a` is gone:

:::state 07-equality/examples/SumOfMultiples@m1 after

After `rw [hm]` both sides are about `d`, `k` and `m`, and the right side still has its bracket:

:::state 07-equality/examples/SumOfMultiples@m2 after

{{name Nat.mul_add}} has the pattern `?n * (?m + ?k)`. Its only match is the right side, which becomes `d * k + d * m`; the two sides are then the same text, and the cheap `rfl` closes the goal:

:::state 07-equality/examples/SumOfMultiples@m3 both

:::paper
Let a = dk and b = dm. Then a + b = dk + dm, by the two hypotheses, and dk + dm = d(k + m), by distributivity. So a + b = d(k + m), and a + b is a multiple of d, with factor k + m.
:::

:::not-proved
`sum_of_multiples` trusts the library's proof of distributivity, which the kernel checked when the library was built; `rw` adds no assumption of its own. It is about `Nat`, unbounded natural numbers. A program's 64-bit integers wrap around, and nothing here covers them; the operand swap says nothing about overflow either. Axioms of the sum of multiples: {{fact 07-equality/examples/SumOfMultiples axioms}}. The "if and only if" rewrite in `dvd_of_iff` turns `h` into an equation between statements; the axioms of the file that holds it: {{fact 07-equality/examples/ZeroAddRewrite axioms}}.
:::

:::from-code
`rw` is a refactoring tool's "replace this exact expression", with a proof that the replacement is equal attached. It matches the expression tree, not its value, and it never runs the code. Like any text-based refactoring, it misses what is inside a function body that the expression only calls.
:::

:::from-math
This is substitution of equals for equals, Leibniz's law: if a = b, then any property of a is a property of b. {{name Eq.subst}} states that law as a constant. Lean's `=` is propositional equality, so every `rw` step carries a proof term that the kernel checks: `#print` in `demos/RwBuildsTerm.lean` shows one built from `Eq.mpr` and `congrArg`, with the goal abstracted at the rewritten place. Nothing is taken on trust from the pattern matching.
:::

## IN YOUR EDITOR

Open `chapters/07-equality/examples/SumOfMultiples.lean` and put the cursor at the end of the `rw [hm]` line of `sum_of_multiples`. The Infoview shows:

:::state 07-equality/examples/SumOfMultiples@m2 after

Move the cursor down one line, to the end of `rw [Nat.mul_add]`, and the goal is gone. Then put the cursor inside the rule list of `dvd_sum`, right after `hm`: the Infoview shows the goal after the rules to the left of the cursor. That is the quickest way to debug a long list.

Check the lesson's exercises from the repository root:

```sh
./prove check 07-02
```

To check the worked file on its own, run `./prove check chapters/07-equality/examples/SumOfMultiples.lean`. You should see:

:::expected 07-equality/examples/SumOfMultiples

## PRACTICE

**Warm-up** (`07-02-ex1`): rewrite with library rules, with a hypothesis, and turn an equation round with `symm`. In the browser: {{live 07-equality/exercises/02-ex1-rewrite-chains/RewriteChains}}

**Core, code** (`07-02-ex2`): prove two optimiser rules sound, `e * 1 ⇒ e` and `a + (b + c) ⇒ b + (a + c)`. The `show` lines are supplied; the rewrite lists are yours. In the browser: {{live 07-equality/exercises/02-ex2-swap-and-drop/SwapAndDrop}}

**Core, math** (`07-02-ex2m`): show that `a` divides `b * a`, and that a multiple of `d` times `c` is still a multiple of `d`, by rewriting. In the browser: {{live 07-equality/exercises/02-ex2m-multiples-by-rewriting/MultiplesByRewriting}}

Do either Core variant; both count.

**Read the proof state** (`07-02-st`, off the clock): a teammate's rewrite list stops at one of its rules. Name the rule in `ANSWERS.toml`, then write the list that works.

Also off the clock: the review `07-review` and the AI item `07-ai1`, in which an assistant cites a real lemma and gets its statement wrong. `#check` is the tool for that one.

:::exercises

## EXPLAIN IT

Open `chapters/07-equality/NOTES.md` (run `./prove notes 07` first if it does not exist yet) and answer the three prompts under 07-02, about the Core exercise you did (`07-02-ex2` or `07-02-ex2m`).

Compare your answers with "07-02 check your explanation" in `chapters/07-equality/HINTS.md`.

## CARDS

```card
id: 07-02-a
q: What does `rw [h]` do, step by step, and when does it close the goal?
a: It makes a pattern of `h`'s left side (missing arguments become holes), fills the holes at the first match in the goal's text (each piece before the pieces inside it, and the whole left side, with everything inside it, before the right side), replaces every copy of that piece with the right side, then tries a cheap `rfl`. That `rfl` closes the goal when both sides are then the same term. It does not unfold the definitions of `+` and `*`, so `b + 0 = b` stays open; Lean's built-in numeral support still handles literals and `+ 1` steps, so `2 * 3 = 6` and `n + 2 = n + 1 + 1` close.
```

```card
id: 07-02-b
q: `demos/RwSeesSyntax.lean` pins "Tactic `rewrite` failed: Did not find an occurrence of the pattern `0 + ?n` in the target expression `((Expr.num 0).add e).eval = e.eval`". An assistant summarises: "`Nat.zero_add` does not hold for expressions." Is the summary accurate?
a: No. The lemma holds; its pattern is not in the goal's text, because the sum is inside `eval`. Restate the goal with `change` or `show` first, then rewrite.
```
