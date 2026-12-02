---
id: 21-04
title: Structures that carry invariants
minutes: 41
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 21-invariants-in-types/examples/CanarySplit
figures: [I74, I2101]
recall: [21-02-a, 02-01-a, 02-01-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a value of a subtype is and how you take it apart ({{lesson 21-02}}), how many values a structure with three `Bool` fields has ({{lesson 02-01}}), and what `{ s with … }` does to `s` ({{lesson 02-01}}). All three return today. A port was a number with a proof beside it; today the proof sits in a structure beside several numbers, it changes how many values the structure has, and every new value has to bring a proof of its own.

## COMMIT

The edge service is about to roll out a new version of the web application behind it. It does this as a **canary release**: a small share of the traffic goes to the new version (the canary), the rest to the old one (the stable version), and the share grows while the error rate stays low. Shares are counted in **basis points**, hundredths of a percent, so 10000 basis points is all of the traffic. A split of the traffic is a structure ({{lesson 02-01}}) with three fields:

```lean
/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000
```

The first two fields are numbers. The type of the third is a statement, so its value is a proof ({{lesson 03-01}}): `total` is a proof that the two shares add up to all of the traffic.

```commit
id: a
kind: choice
prompt: A release ticket asks for one fifth of the traffic on the canary. The release script builds `{ stable := 9000, canary := 2000, total := by decide }`. What happens?
choice: x | It builds; the mistake shows up later, when the router sends traffic by this split. | misc=invariant-checked-at-run-time
choice: z | It builds: proofs are erased from the compiled program, so nothing checks the field. | misc=erased-means-unchecked
choice: y | Lean refuses the definition: `decide` finds that `9000 + 2000 = 10000` is false. | correct
feedback: x | Nothing about this value waits for the router. The field `total` needs a proof of `9000 + 2000 = 10000`, and `decide` evaluates that closed statement when Lean checks the file ({{lesson 21-02}} did the same for a port of 70000). The file does not build, so there is nothing to route.
feedback: z | Erasure is real, but it comes second. Lean checks every proof first, when it checks the file; only a program whose proofs all checked is compiled, and then the proofs are dropped. Here the check fails, so the file does not build and there is nothing to compile.
```

A teammate wants splits by percent and writes `Split.ofPercent p`, which fills `stable` and `canary` from `p` and leaves the proof for later: `total := by sorry` ({{lesson 03-03}}). Proofs are erased from the compiled program, they argue, so the `sorry` costs nothing.

```commit
id: b
kind: choice
prompt: A teammate proves theorems about the splits `Split.ofPercent` returns, whose `total` is `sorry`. Which declarations does `#print axioms` flag with `sorryAx`?
choice: x | Only `Split.ofPercent`; proofs about the values it returns are unaffected. | misc=sorry-field-harmless
choice: y | `Split.ofPercent` and every theorem that uses one of its values. | correct
choice: z | None: proofs are erased at run time, so the `sorry` never takes part. | misc=erased-means-unchecked
feedback: x | A theorem about `(Split.ofPercent 150).canary` mentions `Split.ofPercent`, and `#print axioms` follows every name a theorem uses, down to the `sorry` in its body ({{lesson 03-03}}). The warning appears once, on the definition; the dependency reaches every theorem built on it.
feedback: z | `#print axioms` does not run the program; it reads the definitions and proofs Lean checked. Erasure happens later, in the compiler, and it removes the proof term, not the fact that a promise was never kept.
```

## LAB

Settle both commits with Lean first. `demos/SplitTooMuch.lean` holds commit a's split, and `demos/SorryField.lean` the teammate's `Split.ofPercent` with two theorems about its values. From the repository root, run

```sh
./prove check chapters/21-invariants-in-types/demos/SplitTooMuch.lean
./prove axioms chapters/21-invariants-in-types/demos/SorryField.lean
```

Does the first file build? In the second report, which declarations does `sorryAx` appear under? Then step through the lab, which shows what a valid split buys.

:::lab proof-theater model=21-invariants-in-types/examples/CanarySplit caption="What you're looking at: two theorems about Split, one tactic at a time, with Lean's goals after each step: a bound read off the proof field, and what the smart constructor returns."
Step through `canary_le` first. Before the first step, look at the context: is there anything in it about the sum of the shares? Then step through `ofCanary_canary`: after `split at h`, what does `h` say in each case, and which case is impossible?
:::

:::reveal a
Lean refuses `fifth` in `demos/SplitTooMuch.lean`. `decide` evaluated `9000 + 2000 = 10000`, found it false, and reported that instead of a proof. The file stops building with an error at `fifth`, so the release script never gets a program to run, let alone a split to send to the router. REASON reads the message line by line, and finds the real mistake, which is not in the proof.
:::

:::reveal b
`Split.ofPercent` and every theorem that uses one of its values. In `demos/SorryField.lean`, one theorem uses the proof field and another only computes a share; both depend on `sorryAx`:

```lean
/-- info: 'SorryField.claim' depends on axioms: [propext, sorryAx, Quot.sound] -/
#guard_msgs in
#print axioms claim

/-- info: 'SorryField.not_claim' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms not_claim
```

`propext` and `Quot.sound` are standard axioms of Lean's logic ({{lesson 00-04}}, {{lesson 12-05}}), the ones graded work accepts; `sorryAx` is the one that marks a gap. The last section of REASON shows what the two theorems say. Together they contradict each other.
:::

## REASON

### A proof as a field

In {{lesson 21-02}} a port was a number with a proof beside it, and the proof was about that one number. A `Split` has two numbers, and its invariant relates them. Neither share is wrong on its own: 9000 is a fine stable share, and 2000 a fine canary share. Only the pair can be wrong. A subtype of one number cannot say that, but a structure can, because the type of a later field may mention the earlier ones. The field `total` has type `stable + canary = 10000`, about the two values given for `stable` and `canary` in the same structure.

To build a `Split`, you give all three fields. Leave the proof out and Lean refuses to build the value at all (`demos/SplitInvariant.lean`):

```lean
/--
error: Fields missing: `total`

Hint: Add missing fields:
  ,̲ ̲t̲o̲t̲a̲l̲ ̲:̲=̲ ̲_̲
-/
#guard_msgs in
def noProof : Split := { stable := 9000, canary := 1000 }
```

The underlined text in the hint is what Lean suggests you add. With a proof, the value builds, and `#eval` prints the proof field as `_`, because a proof has nothing a program could print:

```lean
/-- One tenth of the traffic to the canary. -/
def tenth : Split := { stable := 9000, canary := 1000, total := by decide }

/-- info: { stable := 9000, canary := 1000, total := _ } -/
#guard_msgs in
#eval tenth
```

In {{lesson 02-01}} you counted values: a structure with three `Bool` fields has one value per choice of each field. Count again. The proof field adds no choices, since any two proofs of the same statement are equal ({{lesson 21-02}}). It removes some: of all the pairs of numbers, only those that add up to 10000 have a proof. So there is one `Split` for each stable share from 0 to 10000, and no others.

### Two ways in

A literal split, written in the file, gets its proof from `by decide`. `decide` runs when Lean checks the file, the first moment of {{lesson 21-01}}. Lean's own word for that work is **elaborating** the file: reading it, filling in what you left implicit and checking every proof, in your editor or under `./prove check`, before any program exists. That is where commit a's split died.

:::read-the-error 21-invariants-in-types/demos/SplitTooMuch
- Lean underlines `decide`, at the end of the line that defines `fifth`, line {{fact 21-invariants-in-types/demos/SplitTooMuch first_error_line}}: the proof of `total` failed, and the file has an error until it is fixed.
- "proved that the proposition … is false" is a verdict, not a search that gave up: `decide` computed both sides of the closed statement `9000 + 2000 = 10000` and they differ.
- The real mistake is a line earlier in your head: the ticket asks for one fifth, 2000 basis points, on the canary, so the stable share is 8000, not 9000. The proof was the right proof of the wrong numbers.
- The fix is `stable := 8000`. Then `decide` proves `8000 + 2000 = 10000` and the value builds. The invariant stopped a split that promised 11000 basis points of traffic from ever existing.
:::

A canary share that arrives while the service runs, from a deploy request, is not known when Lean checks the file. For it, a **smart constructor** ({{lesson 21-02}}) tests the number and returns an `Option`. By convention, the `?` at the end of the name marks a function that can return `none`. `Split.ofCanary?` is in `examples/CanarySplit.lean`, and here with its evaluations:

```lean
/-- Send `c` basis points to the canary, if `c` is at most 10000. -/
def Split.ofCanary? (c : Nat) : Option Split :=
  if h : c ≤ 10000 then some { stable := 10000 - c, canary := c, total := by omega } else none

/-- info: some { stable := 9500, canary := 500, total := _ } -/
#guard_msgs in
#eval Split.ofCanary? 500

/-- info: none -/
#guard_msgs in
#eval Split.ofCanary? 12000
```

Two checks happen here, at two times. The test `c ≤ 10000` runs on every call, while the service runs, because `c` is data. The proof `by omega` is checked once, when Lean checks the file, for every `c` at once: inside the `then` branch, `h : c ≤ 10000` is in the context ({{lesson 21-01}}), and `omega` proves that `10000 - c` and `c` add up to 10000. Without `h`, it could not: for `c` above 10000, `10000 - c` stops at zero ({{lesson 12-03}}).

:::figure I74 caption="What you're looking at: two doors into Split, a literal proved by decide and a smart constructor testing each number at run time, giving some value with its proof or none; inside, every value carries total; operations owe new ones." misread="invariants are checked at run time"

### The invariant for free

Once a value is inside, the invariant comes with it. `canary_le` says that every split sends at most all of the traffic to the canary. It has no hypothesis, because `s.total` is part of `s`. Which bounds does `omega` see by itself? It reads the goal and the hypotheses in the context. You saw in {{lesson 21-02}}, with `statusOfLine`, that it reads one more thing: `omega` has built-in support for `Subtype` and `Fin` values (directly, or through an `abbrev` alias; a `def` alias hides the subtype, as it hides it from `ext`, `demos/DefHidesSubtype.lean`), and adds the bound they carry. It never reads the proof field of a structure you define yourself, such as `Split`. `demos/OmegaWithoutField.lean` shows all three: `port_below`, about a port, and `slot_below`, about a slot, close by `omega` alone, while `canary_le_bare`, about a `Split`, fails. So the first step brings the field out:

:::state 21-invariants-in-types/examples/CanarySplit@c1 after

`this` is the name Lean gives a `have` ({{lesson 04-04}}) written without a name. Now the goal is linear arithmetic about the numbers in the context, and `omega` closes it. The same holds for any function that receives a `Split`: the router, a dashboard, a rollback script. Each gets "the shares add up to 10000" with no check and no extra argument.

### Every operation pays

The price is paid where values are built. Every function that returns a new `Split` must supply a new `total`, even for fixed numbers:

```lean
/-- Roll the release back: all of the traffic to the stable version. A new value needs a new
proof, even when its numbers are fixed. -/
def Split.rollback : Split := { stable := 10000, canary := 0, total := by decide }
```

A step of the release, `Split.shift s d`, moves `d` basis points from the stable version to the canary. The record update of {{lesson 02-01}} does not escape the cost: `{ s with canary := s.canary + d }` copies every field it does not name, `total` included, and the old proof is about the old numbers (`demos/SplitWith.lean`):

```lean
/--
error: Type mismatch
  s.total
has type
  s.stable + s.canary = 10000
but is expected to have type
  s.stable + (s.canary + d) = 10000
-/
#guard_msgs in
def Split.bump (s : Split) (d : Nat) : Split := { s with canary := s.canary + d }
```

`shift`'s new value needs a proof that `(s.stable - d) + (s.canary + d) = 10000`. Which facts would prove that, and where in the program do they come from? The Warm-up asks you to write it. Note where the cost lands: once, inside `shift`, and not in each of its callers. {{lesson 21-05}} weighs that trade.

### The shape is an invariant too

The edge service sends each request to a backend from its pool, and a pool with no backend is a request with nowhere to go. A list can be empty, so code that takes the first backend of a `List` must say what happens then: `List.head?` returns an `Option`, and a `!` read panics and returns a default value ({{lesson 21-01}}). Change the shape instead (`examples/BackendPool.lean`):

```lean
/-- A list with at least one item: `head`, then the list `tail` of the others. There is no way
to write an empty one. Used here for a pool of backend addresses; it leaves out ordering and
duplicates. -/
structure NonEmptyList (α : Type) where
  head : α
  tail : List α
  deriving Repr
```

Two functions read it. `toList` lists the items, `head` first; `first` returns the head:

```lean
/-- The items as a plain list, `head` first. -/
def NonEmptyList.toList {α : Type} (xs : NonEmptyList α) : List α :=
  xs.head :: xs.tail

/-- The first item. It needs no `Option` and no default value: what would it return for an
empty pool? -/
def NonEmptyList.first {α : Type} (xs : NonEmptyList α) : α :=
  xs.head
```

Every `NonEmptyList` has a `head`, so the first backend is a plain read, with no `Option` and nothing made up. On a pool of two backends:

```lean
/-- A pool of two backends. -/
def pool : NonEmptyList String := { head := "10.0.0.1:8080", tail := ["10.0.0.2:8080"] }

/-- info: "10.0.0.1:8080" -/
#guard_msgs in
#eval pool.first

/-- info: some "10.0.0.1:8080" -/
#guard_msgs in
#eval pool.toList.head?

/-- info: none -/
#guard_msgs in
#eval ([] : List String).head?
```

There is no proof field here. The invariant "at least one item" is the shape itself: the only constructor takes a first item, so no empty value exists to guard against. `omega` does not see a shape, though: it treats `xs.toList.length` as one more unknown number, which might be 0. So state the shape once as a lemma, and hand it over where it is needed:

```lean
/-- A pool always holds at least one backend. Which field makes the list non-empty? -/
theorem length_pos {α : Type} (xs : NonEmptyList α) : 0 < xs.toList.length := by
  unfold NonEmptyList.toList -- @at p1
  simp -- @at p2
```

`unfold` exposes `head :: tail`, and `simp` counts it. In a later proof about a pool `xs`, `have := length_pos xs` puts "the pool `xs` is not empty" into the context, where `omega` can use it. The Core proves and uses a lemma of that kind.

### Checked, then erased

If you picked "it builds: proofs are erased" in commit a, you put the two events in the wrong order. The timeline of {{lesson 21-01}} has them the right way round:

:::figure I2101 caption="What you're looking at: the life of a file. Lean checks every proof once; the compiler then drops the proofs; the program runs many times, where only if, ? and ! act on data." misread="proofs are checked again each time the program runs"

Lean checks every proof when it checks the file, and only then does the compiler turn the definitions into a program, dropping every proof on the way.

:::lean src=chapters/21-invariants-in-types/demos/ErasedAtRunTime.lean
The compiler erases proofs: the compiled `shardOf` of {{lesson 21-02}}, which takes its shard count as a number with a proof, receives the bare number.
:::

So an invariant in a type costs nothing while the program runs, and a value that breaks it never gets that far. If you picked "the mistake shows up when traffic is routed", there is no check left to run then: nothing in the compiled program can tell a good split from a bad one, because no bad one was ever built (unless a `sorry` stands in for the proof, as the next section shows).

### A `sorry` in the field

Erasure removes the proof. It does not remove the promise. The teammate's `Split.ofPercent` (`demos/SorryField.lean`):

```lean
/-- `p` percent of the traffic to the canary; the proof is left for later. -/
def Split.ofPercent (p : Nat) : Split :=
  { stable := 10000 - p * 100, canary := p * 100, total := by sorry }

/--
error: Aborting evaluation since the expression depends on the 'sorry' axiom, which can lead to runtime instability and crashes.

To attempt to evaluate anyway despite the risks, use the '#eval!' command.
-/
#guard_msgs in
#eval Split.ofPercent 150
```

`#eval` refuses to run it. Theorems about its values are another matter. For 150 percent, the canary share is 15000 basis points, and the sum is not 10000. The same file proves both of these:

```lean
theorem claim : (Split.ofPercent 150).canary ≤ 10000 :=
  canary_le (Split.ofPercent 150)

theorem not_claim : ¬ (Split.ofPercent 150).canary ≤ 10000 := by
  decide
```

`claim` uses `canary_le`, which trusts the field `total`; `not_claim` computes the share. Together they would prove `False`. Yet the build shows one warning, on the definition:

:::expected 21-invariants-in-types/demos/SorryField

Only `#print axioms`, as in commit b's reveal, shows `sorryAx` under both theorems. The chapter's review item, `21-review`, starts from this file.

:::paper
Claim: if `Split.ofCanary? c` returns `some s`, then `s.canary = c`. By definition, `Split.ofCanary? c` tests whether `c ≤ 10000`. If the test succeeds, it returns `some` of the split with canary share `c`; since it returned `some s`, that split is `s`, so `s.canary = c`. If the test fails, it returns `none`, and `none` is not `some s`, so this case cannot occur.
:::

:::not-proved
The theorems say that every `Split` has shares adding up to 10000 and that `Split.ofCanary?` keeps the share it was given. Nothing here says the router honours a split, how basis points are rounded to whole requests, or which version a given request reached. The deployment itself is outside the model. `Split.ofPercent` shows that a `sorry` in a proof field voids every promise about its values. Axioms of the worked file: {{fact 21-invariants-in-types/examples/CanarySplit axioms}}.
:::

:::from-code
In an object-oriented language you would protect this invariant with a class whose constructor is private and a factory method that validates its input, or in Rust with a type whose `new` returns a `Result`. The invariant then holds as long as every method of the class keeps it, and only tests and reviews watch that. Here each method that builds a value must prove it, and the proofs cost nothing at run time. Lean does not hide the constructor: anyone can write the three fields, but only with a proof.
:::

:::from-math
The values of `Split` are the points of {(s, c) ∈ ℕ² | s + c = 10000}, each paired with its certificate. Algebra bundles data the same way: a group is a carrier with operations that satisfy axioms. Mathlib's `Group G` is a structure over a carrier type `G`, given as a parameter, whose fields are the operations and proofs of the axioms; building an instance means proving them, which is the math path's chapter 36.
:::

:::deeper What the compiled program keeps
`demos/SplitErased.lean` builds a split from a canary share and a proof `h`, and prints the low-level code the compiler produces:

```lean
/--
trace: [Compiler.IR] [result]
    def SplitErased.Split.withCanary._redArg (x_1 : tobj) : obj :=
      let x_2 : tagged := 10000;
      let x_3 : tobj := Nat.sub x_2 x_1;
      let x_4 : obj := ctor_0[SplitErased.Split.mk] x_3 x_1;
      ret x_4
[Compiler.IR] [result]
    def SplitErased.Split.withCanary (x_1 : tobj) (x_2 : ◾) : obj :=
      let x_3 : obj := SplitErased.Split.withCanary._redArg x_1;
      ret x_3
-/
#guard_msgs in
set_option trace.compiler.ir.result true in
def Split.withCanary (c : Nat) (h : c ≤ 10000) : Split :=
  { stable := 10000 - c, canary := c, total := by omega }
```

`x_1` is the canary share. The value is built by `ctor_0[…Split.mk] x_3 x_1`: two numbers, `10000 - c` and `c`, and no slot for `total`. The proof argument `h` arrives as `x_2 : ◾`, the mark for an erased argument, and the inner function does not even take it. `demos/ErasedAtRunTime.lean` shows the same for a subtype: `shardOf`'s count arrives as a plain number, and `.val` compiles to nothing. This text format belongs to the compiler and changes between Lean releases; the demos pin it on this course's version only.
:::

## IN YOUR EDITOR

Open `chapters/21-invariants-in-types/examples/CanarySplit.lean` and put the cursor at the end of the line `have := s.total` in `canary_le`, line {{fact 21-invariants-in-types/examples/CanarySplit#c1 line}}. The Infoview shows:

:::state 21-invariants-in-types/examples/CanarySplit@c1 after

Now change `10000` to `100` in the type of `total`, and only there. Which declarations does Lean underline, and why? Does `canary_le` still build? Write your prediction down before you look.

:::fold Write something before opening: after the edit, which declarations fail, and does `canary_le` still build?
Every definition that builds a `Split` must now prove that its shares add up to 100, and the two that build one with fixed or computed numbers fail: `Split.rollback`'s `decide` finds `10000 + 0 = 100` false, and the `omega` inside `Split.ofCanary?` cannot prove the new sum. `canary_le` still builds: a split whose shares add up to 100 sends at most 10000 basis points to the canary, a weaker claim that still follows. `demos/SplitHundred.lean` pins both messages, from a copy of the file with the edit made.
:::

Undo the change, then run this lesson's checks from the repository root:

```sh
./prove check 21-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked file checks clean:

:::expected 21-invariants-in-types/examples/CanarySplit

## PRACTICE

**Warm-up** (`21-04-ex1`): write `Split.shift`, one step of the release, so that every split it returns carries its proof.

**Core** (`21-04-ex2`): merge two backend pools into one `NonEmptyList`, and prove that the merged pool lists both pools and always has more backends than the first. One of the proofs needs the shape as a lemma, supplied as a statement for you to prove.

**Off the clock.** `21-04-st` asks which number `omega` sees in `canary_le` before the proof field is in the context, and what the field adds. `21-mx` asks for the largest weight of a pool of backends, with no `Option` in sight.

**Review** (`21-review`, off the clock, in `review/`): a teammate's pull request turns a percentage into a `Split`. Review it the way you would review any code, then fix it.

:::exercises

## EXPLAIN IT

Open `chapters/21-invariants-in-types/NOTES.md` (run `./prove notes 21` first if it does not exist yet) and answer the three prompts under 21-04, about the Core exercise (`21-04-ex2`).

Compare your answers with "21-04 check your explanation" in `chapters/21-invariants-in-types/HINTS.md`.

## CARDS

```card
id: 21-04-a
q: Where is the invariant of a `Split` checked, and what does the compiled program keep of it?
a: Where each value is built, when Lean checks the file: a literal's `by decide`, the `by omega` inside a smart constructor, the proof inside each operation. The compiled program keeps the two numbers, not the proof.
```

```card
id: 21-04-b
q: Why is `total := by sorry` not harmless, if proofs are erased?
a: Every theorem that uses such a value inherits `sorryAx`, and the value may break the sum its type promises, so a claim and its negation can both be proved. Erasure removes the proof, not the promise.
```
