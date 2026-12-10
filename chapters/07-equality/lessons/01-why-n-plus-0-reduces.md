---
id: 07-01
title: Why n + 0 reduces and 0 + n does not
minutes: 43
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [unfold, change]
constructs: ["#reduce", "#print", Nat.add]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 07-equality/demos/AddFrames
figures: [I16, I701]
recall: [01-01-b|01-00-a, 02-03-b|02-00-a, 04-01-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

This lesson builds on {{lesson 01-01}}, {{lesson 02-03}} and {{lesson 04-01}} (on the fast lane, {{lesson 01-00}} and {{lesson 02-00}} in place of the first two): evaluation replaces an expression by an equal one, step by step; a recursive definition takes one argument apart, one constructor at a time; and a statement is different from a proof of it. This lesson asks what happens when evaluation reaches a variable in the argument that the definition takes apart.

## COMMIT

`rfl` ({{lesson 01-05}}, or {{lesson 01-00}} on the fast lane) is the proof that a thing equals itself. You used it on closed tests such as `double 3 = 6`, where every input is a number. Now the equation has a variable `n`, a natural number nobody has chosen, and two ways to add zero to it.

```commit
id: a
kind: choice
prompt: `example (n : Nat) : n + 0 = n := rfl` compiles. What does Lean do with `example (n : Nat) : 0 + n = n := rfl`?
choice: y | An error: Lean cannot compute `0 + n` while `n` is unknown. | correct
choice: x | It compiles: `0 + n` equals `n` for every `n`, so `rfl` accepts it as it accepted `n + 0 = n`. | misc=M32
choice: z | An error: Lean's library holds the fact `n + 0 = n`, but it does not hold the fact `0 + n = n`. | misc=rfl-looks-up-facts
choice: w | An error, and that is a bug in Lean: one of the two answers has to be wrong. | misc=M33
feedback: x | The equation is true for every `n`. But `rfl` does not ask whether it is true. It asks whether both sides compute to the same thing, and `0 + n` does not compute at all.
feedback: y | Right. The definition of `+` decides by the number on its right: one line for `0` there, one for `m + 1` there. With `n` on the right, neither line applies, so the computation stops at `0 + n`.
feedback: z | `rfl` looks nothing up. It computes both sides with the definition's own lines and compares the results. A library fact is used by another tool, `rw`, in the next lesson.
feedback: w | Both answers are correct. `rfl` refusing an equation means "not by computation", not "false". `0 + n = n` is true, and it has a proof; that proof is not a computation.
```

{{lesson 02-03}} (or {{lesson 02-00}} on the fast lane) said that `append` takes apart its first list and passes the second one along. Lean's `xs ++ ys`, read "xs append ys", is defined the same way.

```commit
id: b
kind: choice
prompt: `xs ++ ys` takes apart its first list. For a list `xs` that nobody has chosen, which equation does `rfl` prove: `[] ++ xs = xs`, or `xs ++ [] = xs`?
choice: y | Both of them, since each one is true for every list. | misc=M32
choice: x | Only `[] ++ xs = xs`. | correct
choice: z | Only `xs ++ [] = xs`: appending nothing at the end changes nothing. | misc=recursion-side-guess
choice: w | Neither: `rfl` never proves an equation that has a variable in it. | misc=rfl-needs-closed
feedback: x | Right. `++` looks at its first list. In `[] ++ xs` that list is the known `[]`, so the first line applies and gives `xs`. In `xs ++ []` it is the unknown `xs`.
feedback: y | Both are true. But `xs ++ []` would have to take apart `xs`, and nobody said whether `xs` is empty, so the computation cannot start.
feedback: z | That is the reason a person gives. A definition does not reason; it takes apart one fixed argument, and for `++` that is the first list. In `xs ++ []` the first list is the unknown `xs`.
feedback: w | `rfl` works with variables whenever the computation never needs to know them. In `[] ++ xs` the definition looks only at `[]`, and `xs` comes out unchanged.
```

## LAB

Lean computes by **reducing**, as in {{lesson 01-01}} (or {{lesson 01-00}} on the fast lane): it replaces an expression by an equal one, using one line of a definition at a time. Each expression in the sequence is a **frame**.

Two definitions run in the lab. The first is `+` on `Nat`, with two lines: `n + 0 = n` and `n + (m + 1) = (n + m) + 1`. They are the two rows of Peano's `MyNat.add` from {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane), written with `0` and `m + 1` in place of `zero` and `succ m`. The trailing `+ 1` is that `succ`, read "successor" ({{lesson 02-02}}): `Nat.succ m` is one more than `m`. It is a constructor, so `Nat.succ m` is a finished value, and nothing is left to compute in it. A numeral counts as one more than the numeral before it: when it computes, Lean reads `2` as `1 + 1`, so the second row applies to `n + 2` with `m = 1`.

The second is the evaluator of chapter 02's expression tree. Some traces run the rules of an **optimiser**: a compiler pass that replaces code by faster code with the same meaning. A rule such as `e + 0 ⇒ e`, read "replace `e + 0` by `e`", is about a tree, so here is the tree and its evaluator, as `examples/FreeRules.lean` defines them:

```lean src=chapters/07-equality/examples/FreeRules.lean
/-- An arithmetic expression, as in chapter 02: a number, a sum, or a product. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/-- The number an expression stands for. -/
def Expr.eval (e : Expr) : Nat :=
  match e with
  | Expr.num n => n
  | Expr.add a b => a.eval + b.eval
  | Expr.mul a b => a.eval * b.eval
```

An `Expr` is a number (`num`), a sum of two expressions (`add`) or a product of two (`mul`). `eval` has one row for each: a number stands for itself; a sum evaluates both parts and adds them with `+` on `Nat`; a product does the same with `*`. `e.eval` is Lean's short way of writing `Expr.eval e`. So the expression for "`e` plus 0" is `Expr.add e (Expr.num 0)`, a tree with `add` at the root:

:::figure I701 caption="What you're looking at: the expression Expr.add e (Expr.num 0) as a tree. eval works from the root: the add row turns it into a sum of the two branches' values." misread="`Expr.add` adds numbers by itself"

:::lab evaluation-stepper model=07-equality/demos/AddFrames caption="What you're looking at: sums, optimiser rules and appends, reduced one line of a definition per frame. rfl confirmed that each pair of neighbouring frames has the same value; each stuck trace shows Lean's real refusal."
Before you press **Next** on a trace, say which line you expect to fire. For `n + 0` and `n + 2`, look at the number on the right of `+`. For `0 + 3`, the right number is known too. For `0 + n` it is not. In the two optimiser traces, `eval` fires first, then `+`. In the two list traces, look at the list on the left of `++`.
:::

:::reveal a
"An error: Lean cannot compute `0 + n` while `n` is unknown". Lean accepts the first `example` and refuses the second:

{{output 07-equality/demos/HookTwoSums}}

Read the message from the inside. `rfl` has type `?m = ?m`, where `?m` is a placeholder, as in {{lesson 03-04}}: one value that both sides must be. To fill it, Lean computes `0 + n` and `n` and looks for one term that both reach. The Stepper showed that `0 + n` does not move, so the two sides stay different, and Lean reports that `rfl`'s type does not fit the statement. Lean found no proof by computation. It did not find a counterexample.
:::

:::misconception M32 src=chapters/07-equality/demos/ZeroAddStuck.lean
"Equal" and "provable by `rfl`" are different things. `rfl` proves an equation only when both sides compute to the same term. `0 + n = n` is true for every `n`, and the computation still stops at `0 + n`.
:::

:::misconception M33 src=chapters/07-equality/demos/PrintAddition.lean
Lean is not inconsistent here, that is, it has not proved a statement and also its negation. `+` on `Nat` takes apart its second argument, so `n + 0` meets a line of the definition and `0 + n` meets none. A refusal by `rfl` says "not by computation", and never "false".
:::

:::reveal b
Only `[] ++ xs = xs`. The Stepper's trace `[x] ++ xs` took one element off the left list per frame and reached `x :: xs`. The trace `xs ++ []` stopped at its first frame. The course file `demos/DefEqTable.lean` pins both answers:

```lean
example (xs : List Nat) : [] ++ xs = xs := by rfl

/--
error: Tactic `rfl` failed: The left-hand side
  xs ++ []
is not definitionally equal to the right-hand side
  xs

xs : List Nat
⊢ xs ++ [] = xs
-/
#guard_msgs in
example (xs : List Nat) : xs ++ [] = xs := by rfl
```

Lists and numbers are mirror images. `++` waits for its left list, and `+` waits for its right number.
:::

## REASON

### What `rfl` checks

If you picked "it compiles", you read `rfl` as "these two sides are equal". That reading is natural, and it is wrong in a useful way. `rfl` proves `a = a`, and nothing else. To accept `x = y`, Lean must show that `x` and `y` are the same term. It is allowed to compute while it checks: it may replace a function call by the function's definition, and take a step of a `match` when it can see which row applies. If the two sides meet, the equation holds by computation. {{lesson 04-01}} gave this its name: the two sides are **definitionally equal**, the same after unfolding definitions and computing.

So the question about `0 + n` is a question about the definition of `+`.

:::lean src=chapters/07-equality/demos/DefEqTable.lean
`rfl` proves `x = y` exactly when `x` and `y` compute to the same term. It does not look up library facts: the library proves `0 + n = n`, and `rfl` still refuses it. A refusal reads "is not definitionally equal to".
:::

### How `+` is defined

`+` on `Nat` is the function {{name Nat.add}}, and it is defined by the two rows the Stepper used. Both look at the second number:

- `a + 0 = a`;
- `a + (b + 1) = (a + b) + 1`, where both `+ 1`s are `succ`.

The first number, `a`, is carried along and never inspected.

:::familiar math
These are Peano's equations for addition, and the rows of `MyNat.add` in {{lesson 02-03}} or {{lesson 02-00}}. On paper they define `a + b` for every `b`, by recursion on `b`.
:::

Now run the two sums through the rows. In `n + 0`, the second number is `0`, so the first row applies whatever `n` is, and the result is `n`. In `0 + n`, the second number is `n`. Is `n` zero? Is it `b + 1` for some `b`? Nobody said, so neither row applies. Lean has nothing to do, and the computation is **stuck**.

:::figure I16 caption="What you're looking at: the two rows of + as a reader of the right number. A known 0 on the right fires row 1; an unknown n on the right fires neither row, so 0 + n waits." misread='Lean "knows" one fact and not the other'

Why not split into the two cases, `n = 0` and `n = k + 1`, and compute each? Computation never splits: it reduces only when it can see which row applies. Splitting is a step of a proof, and you can take it by hand. The case `n = 0` is fine: `0 + 0 = 0` by the first row. The case `n = k + 1` gives, by the second row, `0 + (k + 1) = (0 + k) + 1`, and now you need `(0 + k) + 1 = k + 1`, which is the same question about `k`. A proof that answers it for every `k` at once is a proof by induction, the subject of chapter 08.

Lean will show you the rows. `#check Nat.add.eq_def` prints the definition's equation (`demos/PrintAddition.lean`):

```lean
/--
info: Nat.add.eq_def (x✝ x✝¹ : Nat) :
  x✝.add x✝¹ =
    match x✝, x✝¹ with
    | a, Nat.zero => a
    | a, b.succ => (a.add b).succ
-/
#guard_msgs in
#check Nat.add.eq_def
```

`x✝` and `x✝¹` are the two inputs (`✝`, read "inaccessible name" and typed `\dag`, marks names you cannot type, as in {{lesson 04-01}}; the small `¹` tells the two apart). `x✝.add x✝¹` is Lean's way of printing `Nat.add x✝ x✝¹`, that is, `x✝ + x✝¹`. `match x✝, x✝¹ with` looks at both inputs, and each row below it shows the pair it expects: the first row takes any `a` and `Nat.zero`, the second any `a` and `b.succ`, which is `b + 1`. The left input is `a` in both rows, a name that accepts anything: only the right input chooses the row.

:::fold Write something before opening: `0 + 3` also has a zero on the left. Does `rfl` prove `0 + 3 = 3`?
Yes. The number on the right is the known `3`, so the second row fires three times and the first row once. The Stepper's trace `0 + 3` applies the rows by hand, one per frame, and ends at `Nat.succ (Nat.succ (Nat.succ 0))`, which is the number `3`: `succ` applied three times to `0`. The zero on the left was never the problem; what stops `0 + n` is the unknown number on the right.

Read the Stepper's checks with care here. For numbers that are all known, Lean computes with built-in arithmetic, so `rfl` accepts any two sums of the same value, frames or not: `demos/AddFrames.lean` also proves `0 + 3 = (0 + 1) + 2` by `rfl`. The traces with a variable, `n + 0` and `n + 2`, are the ones where the rows themselves decide whether `rfl` succeeds.
:::

### `#reduce`: compute as far as possible

`#reduce` asks Lean to compute an expression as far as it can and to print what is left. Here it is on two sums, each written as a function of `n` so that `n` stays a variable:

```lean
/-- info: fun n => n -/
#guard_msgs in
#reduce fun n : Nat => n + 0

/-- info: fun n => n.succ.succ -/
#guard_msgs in
#reduce fun n : Nat => n + 2
```

`n + 0` became `n`. `n + 2` became `n.succ.succ`, which is `n + 1 + 1`, the last frame of the Stepper's trace. On `0 + n`, `#reduce` prints a long term that waits for `n`; the deeper fold at the end of this section shows it.

:::deeper
The definition as the kernel sees it. `#print` shows a definition as Lean stores it, after the recursion has been compiled into Lean's basic recursion operator:

```lean
/--
info: @[instance_reducible] protected def Nat.add : Nat → Nat → Nat :=
fun x x_1 => Nat.brecOn (motive := fun x => Nat → Nat) x_1 Nat.add._f x
-/
#guard_msgs in
#print Nat.add
```

Most of it is machinery. One part is worth reading: `Nat.brecOn … x_1`. `brecOn` is the recursion, and it runs on `x_1`, the **second** argument; the first, `x`, is passed along at the end. `@[instance_reducible]` is a status of its own, about how type-class search may unfold the definition; it is not the "reducible" status that {{lesson 07-02}}'s cheap `rfl` unfolds.

`#reduce` on `0 + n` prints the stuck recursion itself:

```lean
/--
info: fun n => (Nat.rec ⟨fun x => x, PUnit.unit⟩ (fun n n_ih => ⟨fun x => (n_ih.1 x).succ, n_ih⟩) n).1 0
-/
#guard_msgs in
#reduce fun n : Nat => 0 + n
```

Read only its shape: `Nat.rec … n`, a recursion that waits for `n`. This is Lean's internal form, which changes between Lean versions, so never quote it as stable.
:::

### `unfold`: see one definition at work

{{tactic unfold}} `f` replaces the name `f` in the goal by its definition. `demos/UnfoldPeano.lean` copies Peano's `MyNat.add` from chapter 02 and runs `unfold MyNat.add` on two goals. On `MyNat.add m MyNat.zero = m`, the zero row applies, and this is what is left:

:::state 07-equality/demos/UnfoldPeano@u1 after

On `MyNat.add MyNat.zero n = n`, no row applies, and the whole `match` stays in the goal, waiting for `n`:

:::state 07-equality/demos/UnfoldPeano@u3 after

This is "stuck" in full view: the definition is there, and it cannot take a step until it knows whether `n` is `zero` or `succ k`.

### `change`: ask Lean whether two statements compute alike

{{tactic change}} `t` replaces the goal by `t`, and Lean accepts only if `t` and the goal are definitionally equal. That makes it a probe. Here it is on both sums (`demos/ChangeRefuses.lean`):

```lean
example (n : Nat) : n + 0 = n := by
  change n = n
  rfl

/--
error: 'change' tactic failed, pattern
  n = n
is not definitionally equal to target
  0 + n = n
-/
#guard_msgs in
example (n : Nat) : 0 + n = n := by
  change n = n
  rfl
```

`show` ({{lesson 04-04}}) makes the same check. Use `change` to write down the goal you think the computation reaches; if Lean agrees, the next step is easier to read.

### Read the error

The tactic `rfl` on `0 + n = n` gives a longer message than the term in the hook, with the same meaning:

:::read-the-error 07-equality/demos/ZeroAddStuck
- Lean underlines `rfl` on line {{fact 07-equality/demos/ZeroAddStuck first_error_line}}: the proof step failed, and the statement above it is fine.
- "The left-hand side `0 + n`" and "the right-hand side `n`" are the two sides of the equation; `0 + n` is printed as you wrote it, because computing did not move it. "Is not definitionally equal to" means the computation did not make them the same term, not that they are different numbers.
- The real cause is in the definition of `+`: both rows need to know the number on the right, and here it is the variable `n`.
- The fix is a different kind of proof: {{lesson 07-02}} uses the library fact `0 + n = n` with `rw`, and chapter 08 proves it by induction.
:::

### Which argument does the definition take apart?

One habit sums up the lesson. Before you try `rfl` on an equation with variables, find the argument that each function in it takes apart, and ask whether that argument is known. Every row below is checked in `demos/DefEqTable.lean`, `demos/AddFrames.lean` and `demos/MulOneComputes.lean`:

| Expression | The definition takes apart | Here that is | Computes to |
|---|---|---|---|
| `n + 0` | the right number | `0`, known | `n` |
| `0 + n` | the right number | `n`, unknown | nothing: stuck |
| `n * 0` | the right number | `0`, known | `0` |
| `n * 1` | the right number, then `+` takes its right number | `1`, known; then `n`, unknown | `0 + n`, then stuck |
| `[] ++ xs` | the left list | `[]`, known | `xs` |
| `xs ++ []` | the left list | `xs`, unknown | nothing: stuck |

The `n * 1` row is the one to study. The first step goes through, and the stuck place moves inside, to a sum. A computation can make progress and still stop short of the goal.

### Two kinds of equality

Every equation `a = b` in Lean is a **proposition**, a statement that may or may not have a proof, and a proof of it is a value like any other. Logicians call this equality **propositional**. Some equations are also true for a cheaper reason:

- **Equal by computation:** both sides compute to the same term; they are definitionally equal. Then `rfl` is a proof, and `change`, `show` and `exact` see through the difference.
- **Equal only by proof:** the equation is true, but no computation shows it; an argument does, such as induction or a library fact.

So "definitionally equal" is not a second kind of `=`. It is a property that some true equations have: their proof is `rfl`. `0 + n = n` is the standard equation without it. Which equations have it depends on how the functions in them are defined. The course file `demos/OtherSide.lean` defines Peano's addition the other way round, by recursion on the first number, and there `rfl` proves the zero-on-the-left equation and refuses the zero-on-the-right one. The numbers did not change. Only the definition did.

The same split runs through code and mathematics.

:::two-handed code name="the optimiser's two rules"
A **peephole** optimiser looks at one small piece of code at a time; on chapter 02's tree its rules look like `e + 0 ⇒ e`. A rule is sound when both sides evaluate to the same number for every `e`. The Stepper's trace for this rule ran `eval` and then the first row of `+`, so the proof is a computation. The `change` line writes down the state the computation reaches, and `rfl` closes it:

```lean
theorem eval_add_zero (e : Expr) : (Expr.add e (Expr.num 0)).eval = e.eval := by
  change e.eval + 0 = e.eval -- @at f1 -- @safe
  rfl -- @at f2 -- @safe
```

The mirror rule `0 + e ⇒ e` reaches `0 + e.eval` and stops, because `e.eval` is a number nobody has computed: `rfl` refuses it, as the Stepper's last optimiser trace showed (`demos/DefEqTable.lean` pins both rules). The second rule is sound. Its proof needs the fact `0 + n = n`, which no computation supplies.
:::

:::two-handed math name="zero and self divisibility"
`d ∣ n` ({{lesson 03-04}}), read "d divides n" and typed `\mid`, is defined as `∃ c, n = d * c` ({{lesson 05-01}}). Multiplication, like addition, looks at its second number: `d * 0 = 0` and `d * (m + 1) = d * m + d` (`#check Nat.mul.eq_def` in `demos/MulOneComputes.lean`). So every `d` divides `0`, with witness `0`, by computation. `exists 0` names the witness, then runs `trivial` on what is left, as {{lesson 06-04}} showed. {{lesson 06-04}} warned that when the rest mentions a variable, `trivial` may not close it. Here it does: `trivial` tries `rfl`, and `rfl` computes, so `0 = d * 0` closes because `d * 0` computes to `0` (`demos/MulOneComputes.lean` checks `0 = d * 0` by `trivial`):

```lean
theorem dvd_zero_free (d : Nat) : d ∣ 0 := by
  exists 0 -- @at f3 -- @choice
```

Every `d` also divides itself, with witness `1`. But `d * 1` computes to `d * 0 + d`, then to `0 + d`, and there it stops: multiplication meets the same wall as addition. The course file `demos/MulOneComputes.lean` checks the first part:

```lean
example (n : Nat) : n * 1 = 0 + n := by rfl
```

So the term proof with `rfl` fails, at `d = d * 1` (`demos/DefEqTable.lean`):

```lean
/--
error: Application type mismatch: The argument
  rfl
has type
  ?m.8 = ?m.8
but is expected to have type
  d = d * 1
in the application
  Exists.intro 1 rfl
-/
#guard_msgs in
example (d : Nat) : d ∣ d := ⟨1, rfl⟩
```
:::

The badges are SAFE and CHOICE ({{lesson 04-03}}). `change` and `rfl` are SAFE: a `change` that Lean accepts leaves a goal that is the same up to computation, and one it refuses changes nothing. `exists 0` is a CHOICE: a wrong witness, such as `1` for `d ∣ 0`, leaves the equation `0 = d * 1`, which is false for every `d` except `0` (try `d = 1`).

:::paper
Claim: n + 0 = n for every natural number n. This is the first defining equation of addition, so there is nothing to prove beyond computing. The claim 0 + n = n is different: the definition says nothing directly about a zero on the left. It is true, but it needs an argument, by induction on n (chapter 08). First, 0 + 0 = 0, by the first equation. Then, if 0 + k = k, it follows that 0 + (k + 1) = (0 + k) + 1 = k + 1, by the second equation and then the assumption.
:::

:::not-proved
`eval_add_zero` shows that the rule `e + 0 ⇒ e` preserves `eval` on this `Expr` type. It does not show that an optimiser's code applies the rule correctly, and it says nothing about `0 + e`. `dvd_zero_free` is about `Nat` only. `Nat` has no largest number, so neither theorem says anything about the fixed-width integers of most programming languages. Axioms of the worked file: {{fact 07-equality/examples/FreeRules axioms}}.
:::

:::from-code
Definitional equality is what an evaluator can do with some inputs unknown. Constant folding (a compiler computing the parts of an expression whose values are known when it compiles) and partial evaluation (running a whole program with only some of its inputs known) can take a branch only when the value it branches on is known. `n + 0` branches on `0`; `0 + n` branches on `n`, so it stops. A compiler that rewrites `0 + x` to `x` uses an algebraic law that someone proved, not evaluation. {{lesson 07-02}} gives you such laws.
:::

:::from-math
Type theory names the two equalities. Martin-Löf's type theory has judgmental equality, which holds by the computation rules and carries no proof, and the identity type `Id(A, a, b)`, a proposition whose elements are proofs. Lean's "definitionally equal" is the first and `Eq` is the second, as in the intensional theory of Martin-Löf's "An intuitionistic theory of types: predicative part" (Logic Colloquium '73, 1975). The extensional theory of his *Intuitionistic Type Theory* (Bibliopolis, 1984) adds a rule that turns every proof of `Id(A, a, b)` into a judgmental equality. Lean has no such rule, so `0 + n = n` stays on the proof side.
:::

:::deeper
Why does recursion run on the second number? Convention. Dedekind (*Was sind und was sollen die Zahlen?*, 1888) and Peano (*Arithmetices principia*, 1889) define `a + b` by fixing `a` and recursing on `b`: `a + 1` is the successor of `a`, and `a + (b + 1)` is the successor of `a + b`. Read that way, adding `b` means applying "successor" `b` times to `a`, and `a` is a parameter that never changes. Lean's core library follows the same convention for `+` and `*`. List append goes the other way because a list is built from its front: `x :: xs` puts `x` before `xs`, so `xs ++ ys` must walk `xs` to find where `ys` goes. A definition by recursion on one argument makes one equation of each pair free and leaves the other to induction; `demos/OtherSide.lean` shows the trade for addition.
:::

## IN YOUR EDITOR

Open `chapters/07-equality/examples/FreeRules.lean` and put the cursor at the end of the `change` line of `eval_add_zero` (line {{fact 07-equality/examples/FreeRules#f1 line}}). The Infoview shows the state the computation reached:

:::state 07-equality/examples/FreeRules@f1 after

Move the cursor to the line before and compare: the goal with `Expr.add` and `eval` has become a plain sum, `e.eval + 0`. Then probe the goal yourself. Replace the `change` line with `change e.eval = e.eval`: Lean accepts it, because the computation goes one row further. Replace it with `change 0 + e.eval = e.eval`: Lean refuses, because the zero is on the wrong side. The course file `demos/ChangeProbe.lean` pins both outcomes. Undo your edits, then check this lesson's exercises from the repository root:

```sh
./prove check 07-01
```

To check the worked file on its own, run `./prove check chapters/07-equality/examples/FreeRules.lean`. You should see:

:::expected 07-equality/examples/FreeRules

## PRACTICE

**Warm-up** (`07-01-ex1`): four equations that hold by computation, one of them worked: `+` twice, Peano's `MyNat.add` with `unfold`, and `*` with `change`. In the browser: {{live 07-equality/exercises/01-ex1-equal-by-computation/ByComputation}}

**Core, code** (`07-01-ex2`): three optimiser rules on the expression tree. Two are free; the third, `0 + e ⇒ e`, needs a fact that is handed in as a hypothesis. In the browser: {{live 07-equality/exercises/01-ex2-the-free-optimiser-rules/FreeOptimiserRules}}

**Core, math** (`07-01-ex2m`): `d ∣ 0` and `a ∣ a * b` by computation, and `d ∣ d` with a handed-in fact about `d * 1`. In the browser: {{live 07-equality/exercises/01-ex2m-divisibility-for-free/DivisibilityForFree}}

Do either Core variant; both count.

**Read the proof state** (`07-01-st`, off the clock): a teammate tried `rfl` on the rule `e * 1 ⇒ e`. Work out what the left side computes to, write it in `ANSWERS.toml`, then prove the rule.

:::exercises

## EXPLAIN IT

Open `chapters/07-equality/NOTES.md` (run `./prove notes 07` first if it does not exist yet) and answer the three prompts under 07-01, about the Core exercise you did (`07-01-ex2` or `07-01-ex2m`).

Compare your answers with "07-01 check your explanation" in `chapters/07-equality/HINTS.md`.

## CARDS

```card
id: 07-01-a
q: Why does `rfl` prove `n + 0 = n` but not `0 + n = n`?
a: `+` on `Nat` computes by looking at its second number. `0` on the right fires the first row; an unknown `n` on the right stops the computation. The second equation is true, but it needs a proof.
```

```card
id: 07-01-b
q: Lean refuses `rfl` on `0 + n = n` with the message in this lesson's "Read the error": the left-hand side `0 + n` is not definitionally equal to the right-hand side `n`. An assistant sums it up as "Lean says 0 + n and n are different numbers". Is the summary accurate?
a: No. The message says the two sides do not compute to the same term. They are equal for every `n`; the equation needs a proof, not a computation.
```
