---
id: 02-00
title: Lean for people who write proofs, part 2
minutes: 44
track: core
branch: spine
lane: math-fast
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [structure, "{ x := … }", ⟨…⟩, s.f, .1, .2, open, "{ s with x := … }", α × β, "&&", "||", "!", inductive, Option, List, "[a, b]", ::, ++, none, some, List.nil, List.cons, Nat.zero, Nat.succ, match … with, "|", _, ∘, "|>", List.length, List.map, Int.ofNat, Int.negSucc]
requires: []
lens: math
lab: evaluation-stepper
lab_model: 02-data-you-define/examples/ListLength
figures: [I21, I44]
recall: [01-00-a, 01-00-b, 00-04-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 01-00}}, on how Lean's numbers and function calls behave, and one from {{lesson 00-04}}, on what a check settles. This lesson tests functions with `#eval`, `#guard` and `example … := rfl`, and keeps apart what a test settles and what a proof settles.

This is the second half of the fast lane for readers who already write proofs. It replaces {{lesson 02-01}} to {{lesson 02-04}}: the same ideas in one sitting, mapped to mathematics you know, with the programming side explained from zero. The lessons after it are not replaced. {{lesson 02-05}} also uses a login session, the running example of the software lessons, and REASON gives it in one paragraph.

## COMMIT

The two predictions below are a placement check: they test how Lean reads programs, which proof experience alone does not teach. The reveal of the second one says what to do with your result.

In Lean you make your own types. An **inductive type** is given by its **constructors**, the ways to build a value. This one, from the course file `demos/ConstructorsStore.lean`, describes arithmetic expressions. Each line that starts with `|` (read "the case") is one constructor, and the names in parentheses are the data it holds:

```lean src=chapters/02-data-you-define/demos/ConstructorsStore.lean
/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)
```

`rfl`, from {{lesson 01-00}}, accepts an equation when both sides compute to the same value.

```commit
id: a
kind: choice
prompt: Does Lean accept `example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl`?
choice: x | Yes, because `Expr.add` adds the two numbers when the value is built, so the left side is `Expr.num 5`. | misc=ctor-computes
choice: y | No, because the left side is a node `add` holding two smaller expressions, and no function has computed anything with it. | correct
choice: z | Yes, because `rfl` checks that the two sides stand for the same number, whatever they are made of. | misc=M32
feedback: x | A constructor stores its arguments and computes nothing. `Expr.add (Expr.num 2) (Expr.num 3)` is a tree with `add` at the top; what it means is up to a function, such as an evaluator, written later.
feedback: y | Right. Both sides are finished trees of constructors, and they are different trees. Nothing computes, so `rfl` has nothing to work with.
feedback: z | `rfl` knows nothing about what you meant by `add`. It computes both sides, and here neither side computes: each is already a tree of constructors, and the trees differ.
```

The second type lists the remainders after division by 5. `Mod5` has five constructors and nothing else, one per remainder: `r0` is the remainder 0, `r1` the remainder 1, and so on. The function `double` multiplies a remainder by 2, modulo 5. It is defined by cases: `match a with` looks at which constructor built `a` and uses that row, and `=>` is read "gives". So the row for `Mod5.r3` gives `Mod5.r1`, since 2 ⋅ 3 = 6 leaves the remainder 1.

```lean
inductive Mod5 where
  | r0
  | r1
  | r2
  | r3
  | r4
```

```lean
def double (a : Mod5) : Mod5 :=
  match a with
  | Mod5.r0 => Mod5.r0
  | Mod5.r1 => Mod5.r2
  | Mod5.r2 => Mod5.r4
  | Mod5.r3 => Mod5.r1
```

```commit
id: b
kind: choice
prompt: The `match` in `double` lists four of the five constructors of `Mod5`. What does Lean do with this definition?
choice: x | It accepts it, and `double Mod5.r4` fails when it is run. | misc=missing-case-runtime
choice: y | It accepts it, with a warning that a case is missing. | misc=missing-case-warning
choice: z | It refuses the definition, and names the constructor that is missing. | correct
choice: w | It accepts it, and `double Mod5.r4` returns `Mod5.r0`, the first constructor, as a default. | misc=missing-case-default
feedback: x | That is how many programming languages behave, and Lean does not. Lean asks a function to give a value for every input of its type before it accepts the definition; with one case missing there is no function, so there is nothing to run.
feedback: y | A missing case is an error in Lean, not a warning. A definition that leaves an input without a value is not a function from `Mod5` to `Mod5`, and Lean does not accept it.
feedback: z | Right. A function must give a value for every input, so Lean checks the cases against the constructors before it accepts the definition, and the error names the one that is missing.
feedback: w | Lean invents no default value. A missing case is reported where the definition is written, and the definition is refused.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/ProofWritersTour}}

`ProofWritersTour.lean` is this whole chapter in one file. A fraction `Frac` holds a numerator `num` and a denominator `den`; `half` is the fraction with numerator 1 and denominator 2, and `alsoHalf` has 2 and 4. `Frac.sameValue` asks whether two fractions name the same number:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den
```

`Mod5.succ` adds one, modulo 5. Like `double` in commit b, it is defined by cases:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- Add one, modulo 5. One row per constructor, and no wildcard. -/
def Mod5.succ (a : Mod5) : Mod5 :=
  match a with
  | Mod5.r0 => Mod5.r1
  | Mod5.r1 => Mod5.r2
  | Mod5.r2 => Mod5.r3
  | Mod5.r3 => Mod5.r4
  | Mod5.r4 => Mod5.r0
```

`Mod5.double` is commit b's `double` with its fifth row, `Mod5.r4 => Mod5.r3`. `Mod5.r3.double.succ` doubles first, then adds one. The last line adds Peano's two and three with `MyNat.add`, which REASON defines, and `toNat` reads the result as an ordinary number. Read each `#eval` line and write down your prediction before you look at Lean's answers:

| Line | Your prediction |
|---|---|
| `#eval half.sameValue alsoHalf` | |
| `#eval half.den == alsoHalf.den` | |
| `#eval (⟨0, 0⟩ : Frac).sameValue half` | |
| `#eval Mod5.r4.succ` | |
| `#eval Mod5.r3.double.succ` | |
| `#eval (MyNat.add two three).toNat` | |

:::fold Write something before opening: your prediction for each line, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval half.sameValue alsoHalf` | {{fact 02-data-you-define/examples/ProofWritersTour#halves eval}} |
| `#eval half.den == alsoHalf.den` | {{fact 02-data-you-define/examples/ProofWritersTour#sameDen eval}} |
| `#eval (⟨0, 0⟩ : Frac).sameValue half` | {{fact 02-data-you-define/examples/ProofWritersTour#zeroHalf eval}} |
| `#eval Mod5.r4.succ` | {{fact 02-data-you-define/examples/ProofWritersTour#fourSucc eval}} |
| `#eval Mod5.r3.double.succ` | {{fact 02-data-you-define/examples/ProofWritersTour#threeDoubleSucc eval}} |
| `#eval (MyNat.add two three).toNat` | {{fact 02-data-you-define/examples/ProofWritersTour#twoPlusThree eval}} |
:::

Every constructor Lean printed carries the prefix `ProofWritersTour.`, the namespace the course file opens (a namespace is a prefix for names, {{lesson 01-00}}; {{lesson 01-06}}, off the Essentials path, has more).

### One recursion, frame by frame

This `length` counts the elements of a list. A list is either empty, `[]`, or an element in front of a shorter list, `x :: rest` (`::` is read "cons"). The pattern says `_` (read "anything") for the element, which `length` never looks at.

```lean
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1
```

Write the two cases as equations: length [] = 0, and length (x :: rest) = length rest + 1. Evaluating `length [10, 20, 30]` is rewriting with them, outermost call first. Here is the first frame, as a model:

1. length [10, 20, 30] = length [20, 30] + 1, by the second equation (x is 10, rest is [20, 30]).

Write the next frames yourself, one per line, each naming its equation, until only arithmetic remains. Then step through the trace below, which names each step by its row of the code, and compare. Its second trace joins two lists with `append`, whose rows are `[] => ys` and `x :: rest => x :: append rest ys`.

:::lab evaluation-stepper model=02-data-you-define/examples/ListLength caption="What you're looking at: length [10, 20, 30] and append [1, 2] [3], one row of the definition per frame, until no call is left. Lean checked every pair of neighbouring frames by rfl."
Press **Next** and read each "why" before the next frame. Compare frames 2 to 5 of the first trace with yours.
:::

:::fold Write something before opening: Lean accepted each pair of neighbouring frames by rfl. Does that check that each frame is one equation away from the last?
No. `rfl` checks that both sides compute to the same value, not that the right side is one rewriting step away from the left. The course file `demos/LengthSteps.lean` has two lines that `rfl` accepts although neither is one step: the first skips three frames, and the second is no step of `length` at all:

```lean
example : length [10, 20, 30] = ((0 + 1) + 1) + 1 := rfl
example : length [10, 20, 30] = length [7, 8, 9] := rfl
```

Both sides of each line compute to {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}. So the frames are your reading of the definition, and the `rfl` checks confirm only that no frame changed the value.
:::

Each call received a shorter list than the one before, and the lists ran out at `[]`: REASON comes back to that.

:::reveal a
"No, because the left side is a node `add`" is right. Lean refuses, in `demos/ConstructorsStore.lean`:

```lean
/--
error: Type mismatch
  rfl
has type
  ?m.9 = ?m.9
but is expected to have type
  (Expr.num 2).add (Expr.num 3) = Expr.num 5
-/
#guard_msgs in
example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl
```

`rfl` proves "something equals itself" (`?m.9` is that something, not yet worked out), and Lean could not make the two sides one thing. The left side is printed with dot notation, which REASON explains; it is the same tree. On paper, "2 + 3" and "5" name one number. In Lean, `Expr.add (Expr.num 2) (Expr.num 3)` is a tree, and what it means is decided later, by a function.
:::

:::reveal b
"It refuses the definition, and names the constructor that is missing" is right. Lean's message, pinned in `demos/ResidueCases.lean`, is shown in REASON: it names `Mod5.r4`.

**Placement.** Count the predictions you missed. If you missed two or more (here, both), take {{lesson 02-01}} to {{lesson 02-04}} instead of this lesson: the same ideas, more slowly. If you missed one, stay, and read its section of REASON slowly: "Inductive types are freely generated" for a, "Definitions by cases" for b; {{lesson 02-02}} and {{lesson 02-03}} teach the same two points step by step. Your answers are recorded only in this browser.
:::

## REASON

### Structures are products

A **structure** bundles named **fields**, each with its own type, and one value of the structure holds one value for each field. Here is the fraction of the LAB:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat
```

:::familiar math
A structure with fields of types A, B and C is the cartesian product A × B × C (`×` is read "times", typed `\x`), with names on the coordinates. Its values are triples, and the product rule counts them: |A × B × C| = |A| ⋅ |B| ⋅ |C|.
:::

So `Frac` is ℕ × ℕ with named coordinates.

You build a value with field names, `{ num := 2, den := 4 }` (that is `alsoHalf`), or with the **anonymous constructor** `⟨1, 2⟩` (that is `half`), which takes the fields in declaration order (`⟨ ⟩` is read "angle brackets", typed `\<` and `\>`). You read a field with a dot, `half.den`. The dot is not a method call: each field is a function from the structure to the field's type, here applied to `half` (`demos/FracFields.lean`):

```lean
/-- info: Frac.den : Frac → Nat -/
#guard_msgs in
#check @Frac.den
```

The same dot finds any function whose name starts with the type's name: `half.sameValue alsoHalf` means `Frac.sameValue half alsoHalf`, defined after the structure. (That is why reveal a printed `(Expr.num 2).add (Expr.num 3)`.) You can also read fields by position: `half.1` is the first field, and `half.2` evaluates to {{fact 02-data-you-define/demos/FracFields#halfSecond eval}}.

A value has no identity, so "changing a field" builds a new value: `{ half with den := 3 }`, while `half` is unchanged. After that line, `half.den` still evaluates to {{fact 02-data-you-define/demos/FracFields#halfDen eval}} and the new value's `den` to {{fact 02-data-you-define/demos/FracFields#thirdDen eval}}. Two values with the same fields are equal, however they were built:

```lean
/-- The same fields, written with field names in another place. -/
def sameFields : Frac := { num := 1, den := 2 }

example : half = sameFields := rfl
```

**Same number, different values.** `half` and `alsoHalf` name the same number, and they are different values of `Frac`, since two structure values are equal only when every field is. `Frac.sameValue` cross-multiplies: a/b and c/d name the same number when a ⋅ d = c ⋅ b, which is the equation a/b = c/d multiplied by b ⋅ d, valid when b and d are not 0. For `half` and `alsoHalf` it compares 1 ⋅ 4 with 2 ⋅ 2, and says {{fact 02-data-you-define/demos/FracJunk#halves eval}}.

The type also holds a value that names no number, `⟨0, 0⟩`: a **junk value**. Cross-multiplication accepts it next to every fraction: against `⟨5, 7⟩` it compares 0 ⋅ 7 with 5 ⋅ 0 and says {{fact 02-data-you-define/demos/FracJunk#zeroZero eval}}. So the relation stops being transitive. With `zz` for `⟨0, 0⟩` and `fiveSevenths` for `⟨5, 7⟩`, and `&&` read "and", `half.sameValue zz && zz.sameValue fiveSevenths` evaluates to {{fact 02-data-you-define/demos/FracFields#chain eval}}, while `half.sameValue fiveSevenths` evaluates to {{fact 02-data-you-define/demos/FracFields#ends eval}}, since 1 ⋅ 7 and 5 ⋅ 2 differ. (The other operations on `Bool` are `||`, read "or", and `!`, read "not".) The rule needed b and d not 0, and one junk value breaks exactly that.

On paper a fraction is an equivalence class of pairs, and passing to classes may go unstated. In Lean you build the identification, in one of two ways. Keep one pair per class, a normal form: Lean's own `Rat` does this, with two more fields holding proofs that the denominator is not 0 and that the fraction is in lowest terms. Or divide by the relation, a **quotient** (chapter 41); a quotient needs an equivalence relation, so `⟨0, 0⟩` has to go first.

**A session, for {{lesson 02-05}}.** That lesson reuses the running example of the software lessons, a login session stored as three yes-or-no flags.

```lean src=chapters/02-data-you-define/demos/SessionHook.lean
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
```

It has 2 ⋅ 2 ⋅ 2 = {{fact 02-data-you-define/demos/CountSessions#count eval}} values, and the service means {{fact 02-data-you-define/demos/CountSessions#situations eval}} situations by it: signed out, active, expired and revoked. The others are junk. The software lessons list the four situations as a type `Phase` with the four constructors `Phase.signedOut`, `Phase.active`, `Phase.expired` and `Phase.revoked`; {{lesson 02-04}}, off your path, redesigns the session so that junk cannot be written.

### Inductive types are freely generated

An inductive type is given by its constructors, and nothing else is a value. `Mod5` has five constructors without arguments, so it has exactly five values, the five remainders. Lean prints a constructor with its namespace, here the demo file's `ResidueCases`:

```lean
/-- info: ResidueCases.Mod5.r2 -/
#guard_msgs in
#eval Mod5.r2
```

A constructor may take arguments, even of the type being defined; then values are trees.

**`Option`.** `Option Nat` is the type of "a number, or no number". It has two constructors: `none`, and `some n`, holding one `Nat`. `Option` takes a type and returns one: `Option Nat` and `Option Mod5` are two types. `List` works the same way.

**`List`.** `List Nat` has two constructors: the empty list {{name List.nil}}, written `[]`, and `List.cons x rest`, written `x :: rest`, which holds an element and a whole list. The list literal is notation for that tree:

```lean
example : [1, 2, 3] = List.cons 1 (List.cons 2 (List.cons 3 List.nil)) := rfl
```

`++` (read "append") joins two lists:

```lean
/-- info: [1, 2, 3] -/
#guard_msgs in
#eval [1, 2] ++ [3]
```

**`Nat`.** `Nat` itself is inductive, with the two constructors {{name Nat.zero}} and {{name Nat.succ}}, and a numeral is notation for a chain of them:

```lean
example : (3 : Nat) = Nat.succ (Nat.succ (Nat.succ Nat.zero)) := rfl
```

Define the type yourself, as Peano did, and Lean prints a value as the tree it is:

```lean
/-- info: MyNatPeano.MyNat.succ (MyNatPeano.MyNat.succ (MyNatPeano.MyNat.zero)) -/
#guard_msgs in
#eval two
```

:::familiar math
"Freely generated" has two halves. **No junk:** every value is a finite tree of constructors, so a property that holds for each constructor, assuming it of the arguments, holds for every value; that is structural induction. **No confusion:** different trees are different values, so `succ m = succ n` forces `m = n`, and `zero` is never a successor. Peano's axioms for ℕ are exactly these two halves for the type with constructors zero and succ. Reveal a shows only that the two trees do not compute to one value; a failing `rfl` alone never shows that two things differ. "No confusion" is a separate rule that Lean derives from the declaration. `cases` uses it in {{lesson 08-06}} to drop every rule whose conclusion cannot match, and Lean names the injective half for each constructor: `MyNat.succ.inj` turns `succ m = succ n` into `m = n`.
:::

**Constructors are a disjoint union.** A value is built by exactly one constructor, and different constructors never build the same value, so the values are the disjoint union, over the constructors, of the ways to fill each one. `Option Mod5` has 1 + 5 values: `none`, and `some` of each remainder. A recursive constructor gives an equation instead of a number, List A ≅ 1 + A × List A; the inductive type is its least solution, the finite lists ⋃ₙ Aⁿ (infinite lists also satisfy the equation, but finitely many constructor steps never build them). Products for structures, sums for constructors.

:::figure I21 caption="What you're looking at: values of four inductive types drawn as trees of their constructors; each branch is an argument, every tree ends, and False has no tree at all." misread="only data types are inductive"

The last two panels of figure I21 are statements: a proof of p ∨ q (read "p or q") is built by `Or.inl` from a proof of p or by `Or.inr` from a proof of q, the ∨-introduction rules, and `False` has no constructor, so no proof of it can be built. Chapter 05 returns to them.

### Definitions by cases, and by recursion on the pieces

A `match` takes a value apart by its constructor. Its rows are tried from top to bottom, and the first row whose pattern fits wins; a row `_` fits anything. A missing case is refused where the definition is written:

```lean
/--
error: Missing cases:
Mod5.r4
-/
#guard_msgs in
def double (a : Mod5) : Mod5 :=
  match a with
  | Mod5.r0 => Mod5.r0
  | Mod5.r1 => Mod5.r2
  | Mod5.r2 => Mod5.r4
  | Mod5.r3 => Mod5.r1
```

If you picked "fails when it is run" or "returns `Mod5.r0`", you expected languages that accept partial functions. A Lean `double : Mod5 → Mod5` must give a value at every input. A row `_` would silence the message, and would also catch, silently, any constructor added later ({{lesson 02-03}} shows the cost).

Write each constructor with its type's name, `MyNat.zero`: in a pattern, a bare name Lean cannot find as a constructor is a new variable, which fits everything. One exception: Lean makes `some` and `none` available everywhere as short names for {{name Option.some}} and {{name Option.none}}, so the course writes them bare. A row can return either (`demos/BareNamePattern.lean`):

```lean
/-- The first element of a list, if it has one. -/
def first (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: _ => some x
```

A row may call the function being defined on the arguments of its constructor. That is **structural recursion**: each recursive call receives a piece of the input.

:::familiar math
This is the recursion theorem. On a freely generated type, a value for each constructor, given the values already computed on its arguments, determines exactly one function: define f(0) and f(n + 1) from f(n), and f exists and is unique. Every chain of calls reaches a constructor without recursive arguments, because a tree is finite.
:::

Peano's addition, by recursion on the second argument, reads like his equations m + 0 = m and m + succ k = succ (m + k):

```lean
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)
```


:::fold Write something before opening: for a variable `n`, does `rfl` accept `MyNat.add n MyNat.zero = n`? And `MyNat.add MyNat.zero n = n`?
The first, not the second: with a variable `n`, one equation is a row of `add` and the other is not (`demos/MyNatPeano.lean`):

```lean
example (n : MyNat) : MyNat.add n MyNat.zero = n := rfl

/--
error: Type mismatch
  rfl
has type
  ?m.3 = ?m.3
but is expected to have type
  MyNat.zero.add n = n
-/
#guard_msgs in
example (n : MyNat) : MyNat.add MyNat.zero n = n := rfl
```

`add n zero` matches the first row, whatever `n` is. `add zero n` cannot be computed while `n` is unknown, because `add` looks at its second argument first. Chapter 07 explains why one side computes and the other does not, and chapter 08 proves 0 + n = n for every n by induction.
:::

:::figure I44 caption="What you're looking at: the calls of a function on a list, each on a smaller piece, and of a function on a tree, one call per subtree; the dashed calls make no further call." misread="recursion needs a loop counter"

Nothing counts down in figure I44: the calls stop because the pieces run out.

:::fold Write something before opening: what if the recursive call gets the same list back, `badLength (x :: rest)` instead of a piece of it?
Lean refuses the definition. It runs nothing; it reads the definition and looks for an argument that shrinks. Its message, from the course file `demos/NotSmaller.lean`, is below. "Failed to infer structural recursion" says that no argument is passed a piece of itself, and "failed to eliminate recursive application" names the call that is not on a piece. Lean then tries a second method: it looks for a **measure**, a number computed from the arguments that gets smaller at every call, and the last lines show what it was left to prove, `False`. No such proof exists, since a list is not smaller than itself. The "possible solutions" in the message are tools of {{lesson 09-03}}, for a decrease that is real but not structural.

{{output 02-data-you-define/demos/NotSmaller}}
:::

On a tree, a recursion makes one call per subtree: the tour file's `BinTree.leaves` and `BinTree.nodes` count leaves and nodes that way. Its `#guard` lines test "one more leaf than nodes" on three trees only; for every tree it is a theorem, proved by induction in chapter 08.

### Choosing a type without junk

Stored as a sign flag and a size, an integer has two zeros. Lean's `Int` has two constructors instead, {{name Int.ofNat}} n for n and {{name Int.negSucc}} n for −(n + 1), so zero is only `Int.ofNat 0` and every integer has one value ({{lesson 02-04}} has the details). Remainders get the same choice. `Mod5` has one constructor per remainder and no other value. Stored instead as a natural number, in a structure with one field `val : Nat`, a remainder has junk: `⟨7⟩` is a value, though 7 is not a remainder. {{lesson 02-05}} stores remainders that way, under the same name `Mod5`, because a numeral `n` then becomes `n % 5` in one line.

:::not-proved
Nothing new beyond {{lesson 01-00}}.
:::

:::deeper
**Initial algebras.** Read the constructors of `MyNat` as a signature: one constant and one unary operation. A set with a chosen constant and operation is an algebra for that signature, and `MyNat` is the initial one: for any algebra (A, a, s) there is exactly one map f with f(zero) = a and f(succ n) = s(f(n)). That unique map is definition by structural recursion, and its uniqueness is proof by structural induction. Read through the closed constructor terms: "no junk" says every value is denoted by such a term, and "no confusion" says different terms denote different values. The phrase "no junk, no confusion" comes from the algebraic specification of abstract data types, which studies data types as initial algebras of their constructors.

The same reading covers lists (a constant and an operation taking an element and a list) and binary trees (a constant and a binary operation). It also explains why `Frac` misbehaves. `Frac` has one constructor with two `Nat` arguments and no recursive argument, so the initial-algebra reading gives the plain product ℕ × ℕ: every pair is a value, and different pairs are different values. Nothing in it imposes the equation a/b = (k ⋅ a)/(k ⋅ b). Imposing it takes the quotient that REASON names, which chapter 41 builds.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/ProofWritersTour.lean` and put the cursor at the end of the line `#eval two` (line {{fact 02-data-you-define/examples/ProofWritersTour#twoTree line}}). The Infoview shows the tree {{fact 02-data-you-define/examples/ProofWritersTour#twoTree eval}}. Change `two` to `(MyNat.add two three)` and read the larger tree; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-00
```

Both exercises start in starter state: each `sorry` holds the place of a body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/ProofWritersTour.lean`. You should see:

:::expected 02-data-you-define/examples/ProofWritersTour

## PRACTICE

**Warm-up** (`02-00-ex1`, about 5 minutes): the Gaussian integers a + b i as a structure with two `Int` fields. Write their product as one value `⟨real part, imaginary part⟩`, using i ⋅ i = −1.

**Core** (`02-00-ex2`, about 8 minutes): Peano arithmetic on `MyNat`, with `add` supplied. Write the predecessor, which returns an `Option MyNat` because zero has none, and multiplication by recursion on the second argument, from the equations m ⋅ 0 = 0 and m ⋅ succ k = m ⋅ k + m.

Both items ask for function bodies, not proofs. Hidden checks evaluate your functions on a few inputs. Write every constructor with its type's name, `MyNat.succ k`, as this lesson does.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-00, about `MyNat.add`, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Compare `MyNat.add n MyNat.zero` with `MyNat.add MyNat.zero n` for a variable `n`: REASON shows that `rfl` accepts one and refuses the other.)
3. What a test of it can and cannot tell me.

Then open "02-00 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-00-a
q: Why does `add m (succ n) = succ (add m n)` define a function and not loop?
a: The recursive call is on n, a piece of succ n, so every chain of calls reaches zero.
```

```card
id: 02-00-b
q: A structure has a field with a values and a field with b values. How many values does it have?
a: a ⋅ b: one choice for each field.
```
