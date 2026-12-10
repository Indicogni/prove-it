---
id: 44-02
title: Inspecting and building terms
minutes: 43
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [elab, Lean.Meta.whnf, Lean.Meta.inferType, Lean.Meta.isDefEq, Lean.Meta.mkAppM, Lean.Elab.Term.elabTerm, Lean.throwError, Lean.indentExpr, Lean.Syntax, Lean.mkNatLit, Lean.mkApp, Lean.Expr.getArg!, And.left, And.right, True.intro, throwError, "#[…]"]
requires: []
lens: both
lab: none
figures: [I127, I4402, I4407]
recall: [44-01-a, 07-01-a, 10-01-a]
skills: [abstraction, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `decide` has no program to run on an arbitrary proposition ({{lesson 44-01}}), why `rfl` proves `n + 0 = n` but not `0 + n = n` ({{lesson 07-01}}), and what `simp only [l]` rewrites with ({{lesson 10-01}}). The first is about programs that compute answers; today you write programs that read terms. The second card returns in a new place: today a program asks the question `rfl` asks. The third is a reminder that `simp` is a program that builds proofs from lemmas; today you write a small program that builds proofs.

## COMMIT

In {{lesson 44-01}} you read the hook's statement as an `Expr` (read "expression"), Lean's data type for terms, and ran `MetaM` (read "meta M") programs with `#eval`. Lean's library gives those programs a few questions to ask about a term. One of them is `isDefEq` (read "is definitionally equal"): given two terms, it answers `true` or `false`.

```commit
id: a
kind: choice
prompt: With `n : Nat` in the local context, a program asks `isDefEq` whether `0 + n` and `n` are the same term. What is the answer?
choice: w | `true`: the two are equal, and `Nat.zero_add` proves it. | misc=isdefeq-is-provable-eq
choice: x | `false`: they are equal, but not by computation. | correct
choice: y | An error: `n` has no value to compute with. | misc=defeq-needs-values
feedback: w | They are equal, and a lemma proves it, but `isDefEq` does not look for proofs. It computes both sides and compares what it gets, the check `rfl` makes ({{lesson 07-01}}). The reveal shows its answer next to two others.
feedback: x | Right. `+` on `Nat` computes by looking at its second number; with `n` there, `0 + n` is stuck, and a stuck term is not `n`. The reveal shows the pinned answer.
feedback: y | `isDefEq` works on terms with variables in them, open terms. `n + 0` computes to `n` although `n` has no value, because `+` looks only at the second number, `0`. With `0 + n` the computation stops at `n`, and the answer is a plain no, not an error.
```

The second question is about building. `mkAppM` (read "make application, monadic") takes the name of a constant and an array of arguments and builds the application, the term `f a b` for `f` applied to `a` and `b`. The arguments come as one array: `#[a, b]` is an array literal, a list of values written between `#[` and `]`, and `mkAppM` takes its arguments as that one array.

```commit
id: b
kind: choice
prompt: A program runs `mkAppM ``And.intro #[mkConst ``Nat.zero, mkConst ``True.intro]`. Its first argument is the term `Nat.zero`, a number, where a proof of the left side belongs. What happens?
choice: x | It builds the term, and the kernel refuses it later. | misc=mkappm-unchecked
choice: y | It stops with an error while `mkAppM` runs; no term is built. | correct
choice: z | It builds a proof of `Nat ∧ True`. | misc=mkappm-unchecked
feedback: x | A program that builds terms could work that way, but `mkAppM` does not. It reads the type of `And.intro` and checks each argument against it while it builds. The reveal shows where Lean reports the problem.
feedback: y | Right. `mkAppM` compares each argument's type with the type `And.intro` asks for, and stops at the first mismatch. REASON reads the message.
feedback: z | `∧` joins two propositions, and `Nat` is a type of data, not a proposition: `Nat ∧ True` is not even a statement. `mkAppM` notices this, because it checks the arguments while it builds. The reveal shows its message.
```

## LAB

**What you're looking at:** two files in your editor. The first asks Lean's term functions seven questions and pins each answer under the program that printed it; the second is a term elaborator at work.

**1. Questions asked by programs.** Open `chapters/44-writing-tactics/demos/InspectTerms.lean`. Each `#eval` runs a small program, and the docstring above it pins the answer that program printed. Cover the docstrings, or scroll so that only the code shows, and predict each answer before you read it:

1. `whnf` on the constant `swapGoal`: what does the name unfold to?
2. `whnf` on `¬True`: what is a negation, unfolded?
3. `inferType` on `True.intro`, a proof: what is its type?
4. `isDefEq` three times: `2 + 2` against `4`; then, with `n : Nat` in the local context, `n + 0` against `n`, and `0 + n` against `n`.
5. The hook's proof, built by a program: what does it print, and is its type the statement?
6. `mkAppM` on `And.intro` with one argument where two belong: what goes wrong?
7. A quotation, printed before and after it is elaborated: what changes?

Ignore the last advice line that `./prove check` prints for these files; {{lesson 44-01}} explains it.

**2. A first term elaborator.** Open `chapters/44-writing-tactics/examples/SwapElab.lean`. Put the cursor on `swap% h` inside `and_swap`. A term proof has no proof state, so the Infoview shows the type that `swap% h` is expected to have, under the hypotheses `p`, `q` and `h`. Then do the same in `both_swap`, where `h` proves `Both p q`. Then run, from the repository root:

```sh
./prove check chapters/44-writing-tactics/demos/MkAppMChecks.lean
```

:::reveal a
`false`. The pinned table in `demos/InspectTerms.lean`:

```lean
/--
info: 2 + 2 =?= 4: true
---
info: n + 0 =?= n: true
---
info: 0 + n =?= n: false
-/
```

`=?=` is read "are these definitionally equal?". `2 + 2` computes to `4`. `n + 0` computes to `n`, because `+` looks at its second number and finds `0`. `0 + n` is stuck at the variable `n`. These are the three answers `rfl` gave you in {{lesson 07-01}}, from the same check.
:::

:::reveal b
It stops at once. `./prove check` reports an application type mismatch on the line of the `#eval`, and no term was ever printed: the program ended inside `mkAppM`. REASON reads the message line by line.
:::

## REASON

### Four questions a program can ask

If you picked `true`, you read `isDefEq` as "can `0 + n = n` be proved?". It asks something narrower: do the two terms compute to the same term? That is **definitional equality**, the check `rfl` makes ({{lesson 07-01}}).

Where does computing stop? `+` on `Nat` is defined by two equations, Peano's, and {{lesson 07-01}} printed them (`chapters/07-equality/demos/PrintAddition.lean`):

```lean src=chapters/07-equality/demos/PrintAddition.lean lines=21-29
```

Both rows look at the second number: `a + 0` is `a`, and `a + (b + 1)` is `(a + b) + 1`, where `b.succ` is `b + 1`. Two terms are definitionally equal when unfolding definitions such as this one, applying their equations, and putting arguments into `fun`s, as often as needed, takes both to the same term. In `n + 0` the second number is `0`, so the first row applies whatever `n` is, and the result is `n`. In `0 + n` the second number is the variable `n`: it is not `0`, and nobody said it is `b + 1`, so neither row applies. A term in which no equation can take a step, although it is not a finished value, is called **stuck**. `isDefEq` compares the stuck `0 + n` with `n`, finds two different terms, and answers no. `0 + n = n` is still true, but its proof is an induction on `n` (chapter 08), and no amount of unfolding replaces an induction.

:::figure I4407 caption="What you're looking at: whnf unfolds only the head of Both p q, leaving its arguments alone; isDefEq takes n + 0 to n with the first row of +, while 0 + n is stuck, so the answer is no." misread="isDefEq knows which equations are true"

:::lean src=chapters/44-writing-tactics/demos/InspectTerms.lean
`isDefEq a b` answers whether `a` and `b` compute to the same term. It works on terms with free variables and never searches for a proof: with `n : Nat` in the context it answers `true` for `n + 0` and `n`, and `false` for `0 + n` and `n`.
:::

A program that reads goals asks four kinds of question, all in `MetaM`:

| Function | Plain reading | Type, shortened |
|---|---|---|
| `whnf e` | `e` unfolded at its head until its shape shows | `Expr → MetaM Expr` |
| `inferType e` | the type of `e`; for a proof, the statement it proves | `Expr → MetaM Expr` |
| `isDefEq a b` | do `a` and `b` compute to the same term? | `Expr → Expr → MetaM Bool` |
| `mkAppM c #[a, b]` | `c a b`, implicit arguments found, explicit ones checked | `Name → Array Expr → MetaM Expr` |

Their full `#check` cards are in `demos/TermCards.lean` and in the deeper fold at the end of this lesson.

- **`whnf`** is read "weak head normal form". A **normal form** is a term that no equation can rewrite any further. The **head** of a term is its outermost function: in `And p q` the head is `And`, and in the constant `swapGoal` the head is the constant itself. **Weak** means that `whnf` stops as soon as the head shows a shape, a constructor, a binder (`∀`, `fun`) or a stuck term, and never rewrites inside the arguments or under a binder. In `demos/InspectTerms.lean`, `whnf` turns `swapGoal` into its `∀`, and `¬True` into `True → False`, because `¬p` is defined as `p → False`.
- **`inferType`** gives a term's type; a proof's type is the statement it proves.
- **`isDefEq`** compares two terms up to the computation above, and can fill holes on either side (below, after `swap%`).

Why does a program need `whnf`? Because a goal can hide its shape behind a name. In `examples/SwapElab.lean`:

```lean
/-- A conjunction behind a name. -/
def Both (p q : Prop) : Prop := p ∧ q
```

A program that looks for `And` in the type `Both p q` finds the constant `Both` at the head. After `whnf`, the head is `And`. `demos/SwapNoWhnf.lean` holds `swap%`, the elaborator this lesson ends with, with `whnf` left out. It proves the plain conjunction and refuses the same conjunction behind the name:

```lean
/--
error: swap%: expected a proof of a conjunction, got a proof of
  Both p q
-/
```

:::figure I127 caption="What you're looking at: the hook's statement as a tree, as 44-01 drew it: three binders down the left, each ∧ as two app nodes over const And, and each bvar pointing back to its binder." misread="the goal is text"

`whnf` changes only the top of such a tree; `inferType` of a node gives another tree, its type.

### Building: `mkApp` against `mkAppM`

{{lesson 44-01}} built `True ∧ False` with `mkApp2`, which puts a function and two arguments into `Expr.app` nodes. `mkApp` does the same with one argument. These are raw constructors: they check nothing, and they fill in nothing.

That matters for the constants of `∧`. Each has two implicit arguments, the two propositions, written in braces; the card of `And.left`:

```lean
/-- info: And.left {a b : Prop} (self : a ∧ b) : a -/
#guard_msgs in
#check And.left
```

`And.intro` takes the same `{a b : Prop}`, then a proof of `a` and a proof of `b`. With raw constructors you would supply `a` and `b` yourself, in order, before the proofs. `mkAppM` does that work. It looks up the constant's type, makes a hole for each implicit argument (a metavariable, written `?a`, read "a hole"), and fills the holes by matching the type of each explicit argument against the type the constant expects. If an argument does not fit, it stops.

:::read-the-error 44-writing-tactics/demos/MkAppMChecks
- Lean underlines the `#eval`, on line {{fact 44-writing-tactics/demos/MkAppMChecks first_error_line}}, not the `mkAppM` line inside it. The error happened while the program ran, and the `#eval` is what ran it.
- "The argument `Nat.zero` has type `Nat` of sort `Type`": what you passed is a number, and `Nat` is a type of data (its sort is `Type`).
- "is expected to have type `?a` of sort `Prop`": `?a` is the hole `mkAppM` made for the implicit `a` of `And.intro`. Whatever fills it must be a proposition, so the argument must be a proof (its type has sort `Prop`). "in the application `And.intro Nat.zero`" shows how far it got.
- The cause: a number where a proof belongs. The fix: pass proofs, such as `True.intro` for both.
:::

The other way `mkAppM` stops is a hole it cannot fill: give `And.intro` one proof where it needs two, and its error says that the result "contains metavariables" (`demos/InspectTerms.lean`, the sixth question of LAB).

With these, a program can build the hook's proof: take the two halves of `h` with `mkAppM ``And.left` and `mkAppM ``And.right`, and pair them the other way round with `mkAppM ``And.intro`. The fifth program of `demos/InspectTerms.lean` does this, and its last line confirms with `inferType` and `isDefEq` that the proof's type is the statement. The deeper fold "Opening and closing binders" at the end of the lesson reads that program.

### Syntax is not yet a term

{{lesson 43-03}} wrote quotations, `` `(…) ``. A quotation builds a `Syntax` value: a tree of tokens as the parser read them, with no types. `Term.elabTerm` (read "elaborate term") is the step that turns syntax into an `Expr`, resolving names, filling implicit arguments, checking types. The seventh program of `demos/InspectTerms.lean` prints a quotation of the hook's proof, then the term `elabTerm` made of it, then that term's type. In the syntax, the names carry `✝` marks: that is hygiene ({{lesson 43-03}}), names the quotation wrote, kept apart from yours. Only after `elabTerm` is there a term with a type.

:::fold Write something before opening: can you ask `inferType` for the type of a quotation?
No. `inferType` takes an `Expr`, and a quotation is a `Syntax` value, which has no type of its own as a proof or a term; Lean's types would refuse the call. Syntax becomes a term only when something elaborates it.
:::

:::figure I4402 caption="What you're looking at: the road from a quotation to an accepted theorem. mkAppM checks while it builds, the use is checked against its statement, the kernel checks the declaration; dashed exits say where each failure is reported." misread="a term an elaborator builds is trusted without a check"

### A first term elaborator

Put the pieces together and Lean will run your program wherever a term is expected. The `elab` command (read "elaborator") declares a new piece of term syntax and the program that elaborates it, in one step:

```lean
/-- `swap% h`: from a proof of `p ∧ q`, a proof of `q ∧ p`. -/
elab "swap% " h:term:max : term => do
  let h ← elabTerm h none
  let t ← whnf (← inferType h)
  if t.isAppOfArity ``And 2 then
    let hp ← mkAppM ``And.left #[h]
    let hq ← mkAppM ``And.right #[h]
    mkAppM ``And.intro #[hq, hp]
  else
    throwError m!"swap%: expected a proof of a conjunction, got a proof of{indentExpr t}"
```

Line by line:

1. `"swap% "` is the token the user writes. `h:term:max` is an argument parsed at the highest precedence: a name, a numeral, or a term in parentheses or brackets, so `swap% h` never swallows what follows ({{lesson 43-02}}). `: term` is the category. `%` is read "percent"; some of Lean's term elaborators end their token with it by convention, as `type_of%` does, and it has no meaning of its own.
2. `elabTerm h none` turns the syntax `h` into an `Expr`, with no expected type (`none`). The `let` reuses the name: from this line on, `h` is the term, and the syntax is out of reach.
3. `whnf (← inferType h)`: the type of the proof, unfolded at the head. For `both_swap` this turns `Both p q` into `p ∧ q`.
4. If the type is `And` applied to two arguments, three `mkAppM` calls build `And.intro (And.right h) (And.left h)`. The value of the `do` block is the term `swap% h` stands for.
5. Otherwise `throwError` (read "throw error") stops with a message, `m!"…"` (read "message"), and `indentExpr` prints the term indented on its own line.

The second step passed `none`, no expected type, and that is where `isDefEq` fills holes. For an argument `n:term:max` that the user writes as the numeral `3`, `elabTerm n none` gives a term whose type is still a hole, because `3` could be a number of any type; asked whether that hole is `Nat`, `isDefEq … (mkConst ``Nat)` fills it and answers yes. `elabTerm n (some (mkConst ``Nat))` gives the expected type up front instead (`demos/InspectTerms.lean`, its last pin). The math Core exercise meets exactly this.

The term goes back to Lean, which checks it against the statement and then sends the declaration to the kernel, as for any proof. Handed a proof of `p ∨ q`, the elaborator refuses (`demos/SwapElabRefuses.lean`):

```lean
/--
error: swap%: expected a proof of a conjunction, got a proof of
  p ∨ q
-/
```

The text comes from the elaborator's own `throwError`: whoever writes an elaborator writes its messages, as Lean's own elaborators write Lean's.

:::two-handed code name="the swap elaborator"
`swap%` turns a proof of `p ∧ q` into a proof of `q ∧ p`, for any `p` and `q`, including a conjunction behind a name such as `Both`. It is the hook's statement, proved anew at every use by a program that reads the type of its argument.
:::

:::two-handed math name="the transitivity elaborator"
Divisibility chains: `trans% h1 h2` turns proofs of `a ∣ b` and `b ∣ c` into a proof of `a ∣ c` (`∣` is read "divides"), with {{name Nat.dvd_trans}} (`examples/TransElab.lean`):

```lean
elab "trans% " h1:term:max h2:term:max : term => do
  let h1 ← elabTerm h1 none
  let h2 ← elabTerm h2 none
  mkAppM ``Nat.dvd_trans #[h1, h2]
```

`Nat.dvd_trans` has three implicit numbers, and `mkAppM` finds all three in the types of `h1` and `h2`. The stored proof shows none of them:

```lean
/--
info: theorem TransElab.dvd_chain : ∀ (a b c : Nat), a ∣ b → b ∣ c → a ∣ c :=
fun a b c h1 h2 => Nat.dvd_trans h1 h2
-/
```

When the chain does not link, `h1 : a ∣ b` and `h2 : c ∣ d`, the message is `mkAppM`'s, at the use:

```lean
/--
error: Application type mismatch: The argument
  h2
has type
  c ∣ d
but is expected to have type
  b ∣ ?c
in the application
  Nat.dvd_trans h1 h2
-/
```

`h1` already fixed the middle number to `b`; `?c` is the hole still open.
:::

`swap%` and `trans%` differ in one respect: `swap%` checks the shape itself and says so in its own words, while `trans%` lets `mkAppM` find the problem and report it in `mkAppM`'s words. Both are honest, and `swap%`'s message is the one a user can act on without knowing `mkAppM`.

### The other names, with their types

Each card in `demos/TermCards.lean` is the signature Lean prints for a name. Four marks recur, and each has a plain reading:

- `{α : Type}` in braces: an implicit argument, which Lean fills in from the others.
- `[Monad m]` in brackets: an instance argument, which Lean finds by instance search ({{lesson 10-02}}).
- `(usedOnly : Bool := false)`: an argument with a default value, which you may leave out.
- `.{u_1}` after a name: a universe parameter ({{lesson 41-01}}); ignore it here.

| Name | Plain reading | Type, shortened |
|---|---|---|
| `Term.elabTerm stx t?` | turn syntax into a term, against an expected type if given | `Syntax → Option Expr → TermElabM Expr` |
| `throwError msg` | stop with a message | `MessageData → m α` |
| `indentExpr e` | a term as part of a message, on its own indented line | `Expr → MessageData` |
| `Syntax` | the type of syntax trees | `Type` |
| `mkNatLit n` | the numeral `n` as a term | `Nat → Expr` |
| `mkApp f a` | `f a`, unchecked | `Expr → Expr → Expr` |
| `e.getArg! i` | argument `i` of an application, counting from 0 | `Expr → Nat → Expr` |
| `And.left h`, `And.right h` | the two halves of `h : a ∧ b` | `a ∧ b → a`, `a ∧ b → b` |
| `True.intro` | the proof of `True` | `True` |

`getArg!` at work, on `True ∧ False`, which is `And True False` (`demos/TermCards.lean`):

```lean src=chapters/44-writing-tactics/demos/TermCards.lean lines=61-71
```

:::from-code
`mkApp` is an unchecked cast: it builds whatever node you ask for. `mkAppM` is a constructor that validates its arguments and infers the generic parameters, as a compiler infers `T` in `List<T>` from the elements. An `elab` is a compile-time function, like a procedural macro, except that its output is a typed term, and the compiler, here Lean and then the kernel, still type-checks what it returns.
:::

:::from-math
Definitional equality is the equality a proof may use without citing anything: the closure of the defining equations, such as Peano's for `+`, under unfolding and substitution. `0 + n = n` needs induction, so `isDefEq` does not see it. A mathematician's "by definition" is wider than Lean's: a step that is true by a lemma needs that lemma, even when it feels like part of the definition.
:::

:::paper
Claim: for all propositions p and q, if p ∧ q then q ∧ p. Proof: assume p ∧ q. Then p holds, and q holds. Hence q ∧ p. ∎ In Lean's terms, "p holds" and "q holds" are `And.left h` and `And.right h`, and "hence q ∧ p" is `And.intro`: the term `swap%` builds.
:::

:::not-proved
The kernel checked the terms `swap%` built for `and_swap` and `both_swap`, the theorems of `examples/SwapElab.lean`. The axioms they depend on: {{fact 44-writing-tactics/examples/SwapElab axioms}}. Nothing here shows that `swap%` works on every conjunction, or that its message is right whenever it refuses: claims about the program are tested, use by use, not proved. A use it gets wrong is caught when Lean checks that use, never earlier.
:::

:::deeper Opening and closing binders
The fifth program of `demos/InspectTerms.lean` builds the hook's proof from its statement:

```lean
  let stmt := (← getConstInfo ``swapGoal).value!
  let proof ← forallTelescope stmt fun xs _body => do
    let h := xs[2]!
    let hp ← mkAppM ``And.left #[h]
    let hq ← mkAppM ``And.right #[h]
    mkLambdaFVars xs (← mkAppM ``And.intro #[hq, hp])
```

A proof of a `∀` is a function: a proof of `∀ (p q : Prop) (h : p ∧ q), q ∧ p` is `fun p q h => …`. To build that function, the program first opens the statement's binders. A **telescope** is a row of binders, each of which may mention the ones before it, and `forallTelescope stmt k` opens all of them at once: it puts a local variable for each into the context, an `fvar` (the node for a variable of the local context, {{lesson 44-01}}'s last deeper fold), and runs `k` on two arguments, `xs`, the array of those variables, and `_body`, the conclusion `q ∧ p` written with them (the underscore says this program does not use it). Inside, `h` is `xs[2]!`, the third variable: `xs[i]!` reads the entry at position `i` of an array, counting from 0, and stops the program with an error if there is none. `mkLambdaFVars xs e` closes the binders again: it turns the variables back into the `fun p q h =>` of a function whose body is `e`. The program prints `fun p q h => ⟨h.right, h.left⟩`, the proof you wrote by hand in chapter 05.
:::

:::deeper The full cards
The `#check` card of every name this lesson introduces, as Lean prints it (`demos/TermCards.lean`):

```lean src=chapters/44-writing-tactics/demos/TermCards.lean lines=13-59
```

```lean src=chapters/44-writing-tactics/demos/TermCards.lean lines=73-83
```

`elabTerm h (some t)` elaborates `h` knowing it should have type `t`, which lets numerals and implicit arguments inside `h` be resolved against `t`. Some parts of a term cannot be decided at once, such as an instance that waits for a type: the elaborator postpones them as holes and finishes them later, and `Term.synthesizeSyntheticMVarsNoPostponing` forces it to finish them now. The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) documents this course's Lean.
:::

## IN YOUR EDITOR

Open `chapters/44-writing-tactics/examples/SwapElab.lean` and put the cursor at the end of the line `swap% h` inside `and_swap`. A term has no proof state; the Infoview shows the type the term is expected to have, the statement of `and_swap`, under its hypotheses. Then, in the elaborator, replace `whnf (← inferType h)` by `inferType h`, and watch `both_swap`: it now fails with the message that `demos/SwapNoWhnf.lean` pins. Undo the edit.

Check this lesson's exercises from the repository root:

```sh
./prove check 44-02
```

Each item reports its starter state until you fill its GAPs. In the Warm-up, the supplied theorem already uses `pair%`, which does not exist until your `elab` declares it, so the starter stops at that use:

:::expected 44-writing-tactics/exercises/02-ex1-pair-two-proofs/PairElab

## PRACTICE

Each exercise asks for a term elaborator by name. You write the `elab` command in a GAP of commands; the theorems that use it are supplied below the GAP. The course's hidden checks then use your elaborator on goals the file does not state. Your elaborator runs while Lean checks the file, during your check too.

**Warm-up** (`44-02-ex1`): `pair% a b`, a proof of `p ∧ q` from proofs of `p` and `q`, built with `mkAppM`.

**Core, code** (`44-02-ex2`): `mp% h a`, modus ponens with checks: `whnf` the type of `h` to find an implication, even behind a definition `Implies`; `isDefEq` the type of `a` against its premise; then `mkApp h a`, or a message that says what was expected and what was found.

**Core, math** (`44-02-ex2m`): `dvd_mul% a b`, a proof of `a ∣ a * b` from {{name Nat.dvd_mul_right}}, after checking that both arguments are natural numbers.

Do either Core variant; both count.

**Read the proof state** (`44-02-st`, off the clock): read more answers of `isDefEq`, `whnf` and `inferType` in `demos/DefEqTable.lean`, then prove an equation from that table.

:::exercises

## EXPLAIN IT

Open `chapters/44-writing-tactics/NOTES.md` (run `./prove notes 44` first if it does not exist yet) and answer the three prompts under 44-02, about the elaborator you wrote in the Warm-up or the Core exercise:

- **What I proved, and why the statement says what I meant.** Say what the supplied theorems state, and why the term your elaborator built proves exactly that.
- **Which hypothesis or definition, if changed, breaks it.** Consider the definition the elaborator looks through (`Both` in the lesson, `Implies` in `44-02-ex2`): what if `whnf` could not unfold it?
- **What this proof does not establish.** Say what your elaborator would do on a use the hidden checks did not try.

Compare your answers with "44-02 check your explanation" in `chapters/44-writing-tactics/HINTS.md`.

## CARDS

```card
id: 44-02-a
q: What does `isDefEq` check, and why does it answer no for `0 + n` and `n`?
a: Whether the two terms compute to the same term: definitional equality, the check `rfl` makes. It does not look for a proof. `+` on `Nat` computes on its second number, so `0 + n` is stuck at the variable `n` and stays a different term from `n`, although the two are provably equal.
```

```card
id: 44-02-b
q: What does `mkAppM` do that `mkApp` does not?
a: `mkApp` puts a function and an argument into an `Expr.app` node and checks nothing. `mkAppM` looks up the constant's type, makes a hole for each implicit argument, fills the holes from the types of the explicit arguments, and stops with an error when an argument does not fit.
```
