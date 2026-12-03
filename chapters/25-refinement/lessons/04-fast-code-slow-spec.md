---
id: 25-04
title: Fast code, slow spec
minutes: 39
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["attr-implemented_by", "attr-csimp", List.dropLast, List.length_eq_lengthTR, List.map_eq_mapTR, List.head?]
requires: []
lens: both
lab: proof-theater
lab_model: 25-refinement/examples/ChecksumCsimp
figures: [I89]
recall: [23-05-b, 09-06-b, 08-04-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 23-05}}: what the axiom of a `native_decide` proof trusts, including any definition that compiled code replaces at run time. From {{lesson 09-06}}: what a theorem about a function does not cover once that function runs inside a program. From {{lesson 08-04}}: what to change when an induction step is stuck because the hypothesis is about one fixed accumulator. This lesson needs all three: it is about the code that runs in place of the definition your proofs are about.

## COMMIT

In {{lesson 25-01}} the model was a definition short enough to read in one look, and the implementation was faster code proved to agree with it. This lesson keeps that pair but looks at a different link: what the program actually runs. The running example is a checksum.

An **8-bit additive checksum** is the sum of a packet's bytes, modulo 256. A sender appends it; a receiver recomputes it and drops the packet when the two disagree, which catches many accidental corruptions cheaply. The spec, `checksum`, adds one byte at a time. Here, **spec** means the slow, simple definition that every proof in the file is about; it plays the part the model played in {{lesson 25-01}}. A teammate wrote a faster version and attached it to the spec:

```lean src=chapters/25-refinement/demos/ImplementedByGap.lean
/-- The fast version: one left fold over the bytes. -/
def checksumFast (bytes : List Nat) : Nat :=
  bytes.dropLast.foldl (· + ·) 0 % 256

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. Compiled code runs
`checksumFast` in its place. -/
@[implemented_by checksumFast]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256
```

Read the fast version from the inside out. `bytes.dropLast` is the list without its last element. `(· + ·)` is the function that adds its two arguments, and `foldl (· + ·) 0` walks a list from the left, adding each element to a running total that starts at `0`. `@[implemented_by checksumFast]` is an attribute ({{lesson 10-01}}): a label in front of a declaration that tells one of Lean's tools how to treat it. This one is for the **compiler**, the tool that turns definitions into the program that `#eval` and `lake exe` run ({{lesson 09-06}}). It says: whenever a program calls `checksum`, run `checksumFast` instead. The same file proves a fact about the spec:

```lean src=chapters/25-refinement/demos/ImplementedByGap.lean
theorem checksum_123 : checksum [1, 2, 3] = 6 := by
  decide
```

Lean accepts the whole file, theorem included.

```commit
id: a
kind: choice
prompt: `checksum_123` is proved. What does `#eval checksum [1, 2, 3]` print in the same file?
choice: x | 6: the theorem says so. | misc=M79
choice: y | Something other than 6: compiled code runs `checksumFast`, which drops the last byte. | correct
choice: z | Nothing: Lean refuses to attach a function that computes something different. | misc=implemented-by-checked
choice: w | An error at `#eval`: the compiler notices that the two functions disagree. | misc=implemented-by-checked
feedback: x | The theorem is about `checksum` as its definition reads. `#eval` runs whatever the compiler was told to run, and the attribute told it to run `checksumFast`. Nothing ties the two answers together.
feedback: y | Right. The theorem and the program read different definitions. LAB shows both answers in one file, and REASON explains the two readers.
feedback: z | The file elaborates with no error. Lean checks that the two functions have the same type, list of numbers in, number out, and nothing about what they compute. REASON shows the one mismatch it does catch.
feedback: w | `#eval` has nothing to compare with: it runs the fast version and prints what that returns. No step of the compiler or the run looks at the spec, so a disagreement goes unnoticed.
```

A second question about the same file. `#print axioms` ({{lesson 12-05}}) lists the axioms a theorem depends on, and you have seen it expose `sorryAx` and the extra axiom of `native_decide`.

```commit
id: b
kind: choice
prompt: What does `#print axioms checksum_123` list?
choice: x | No axioms at all. | correct
choice: y | A native axiom, like the one `native_decide` adds, because compiled code is involved. | misc=axioms-show-swap
choice: z | `sorryAx`, because nobody proved anything about `checksumFast`. | misc=axioms-show-swap
feedback: x | Right. `decide` built a proof the kernel checked from `checksum`'s definition alone. The swap is not part of that proof, so it leaves no trace in the list.
feedback: y | `native_decide` adds an axiom because it runs compiled code to build the proof. `decide` runs no compiled code: it evaluates the definition itself, and the kernel checks that evaluation. The attribute changes the program, not the proof.
feedback: z | `sorryAx` appears where someone wrote `sorry`. Nobody did: `checksumFast` was never meant to be proved, and the theorem never mentions it.
```

## LAB

Your lab is the editor and one command. Open `chapters/25-refinement/demos/ImplementedByGap.lean` and put the cursor on the `#eval` at line {{fact 25-refinement/demos/ImplementedByGap#compiled line}}:

```lean src=chapters/25-refinement/demos/ImplementedByGap.lean
#eval checksum [1, 2, 3] -- @at compiled
```

It prints {{fact 25-refinement/demos/ImplementedByGap#compiled eval}}; the Infoview shows the same. Then put the cursor on `decide` in `checksum_123`, the proof that `checksum [1, 2, 3] = 6`: the goal is gone, so the kernel accepted the proof. Both answers come from one definition, in one file, with no error and no `sorry`. From the repository root, run:

```sh
./prove check chapters/25-refinement/demos/ImplementedByGap.lean
```

You should see:

:::expected 25-refinement/demos/ImplementedByGap

A pass, with no axioms. Notice what the check cannot tell you. Every proof in the file is correct, so there is nothing for it to report; the disagreement between the theorem and the program is not an error Lean can see. Only the two answers, side by side, show it. Now open `chapters/25-refinement/demos/CsimpChecksum.lean`. It has the same spec, a different fast version, and no `@[implemented_by]`. Its fast version is attached by a theorem instead, and its `#eval` agrees with the spec:

```lean src=chapters/25-refinement/demos/CsimpChecksum.lean
/-- info: 6 -/
#guard_msgs in
#eval checksum [1, 2, 3]
```

REASON explains what that theorem must say before Lean lets it change the program.

The proof that makes such a swap honest is an accumulator lemma, the move of {{lesson 08-04}}. Step through it in `examples/ChecksumCsimp.lean`:

:::lab proof-theater model=25-refinement/examples/ChecksumCsimp caption="What you're looking at: the accumulator lemma checksumAcc_eq, proved by induction on the bytes with acc generalized, then the @[csimp] theorem built on it."
Before you step past `induction bytes generalizing acc with`, predict: in the `cons` case, what does `ih` quantify over, and at which value of `acc` will the proof use it?
:::

:::reveal a
`#eval checksum [1, 2, 3]` printed {{fact 25-refinement/demos/ImplementedByGap#compiled eval}}. `checksum_123` says 6, and it is proved. Both are right about different things. `decide` evaluated `checksum` from its definition, adding every byte and taking the remainder after each addition, and the kernel checked that evaluation. `#eval` ran compiled code, and the compiled code for `checksum` is `checksumFast`, which drops the last byte and adds 1 and 2.
:::

:::misconception M79 src=chapters/25-refinement/demos/ImplementedByGap.lean
A theorem about a Lean function is about its definition. The program runs whatever the compiler runs for that name. Usually the two are the same code; `@[implemented_by]` and `@[extern]` are where they part.
:::

:::reveal b
No axioms. The file pins Lean's answer with `#guard_msgs`:

```lean src=chapters/25-refinement/demos/ImplementedByGap.lean
/-- info: 'ImplementedByGap.checksum_123' does not depend on any axioms -/
#guard_msgs in
#print axioms checksum_123
```

The axiom list is the right tool for a proof that someone filled with `sorry`, and the wrong tool for a swapped program: the swap is not in any proof.
:::

## REASON

### Two readers of one definition

If you picked 6, you assumed that what Lean proved and what Lean runs are the same thing. Usually they are. Every definition has two readers. The **kernel** reads it when it checks a proof: `decide`, `rfl` and every tactic proof end in a term the kernel checks against the definition itself. The **compiler** reads it when it builds a program: `#eval` and `lake exe` run what the compiler produced. Without attributes, both read the same text, so a theorem about `checksum` is a theorem about the code that runs (up to the compiler itself, the bottom rungs of the trust ladder in {{lesson 12-05}}).

`@[implemented_by f]` splits the two readers. The kernel keeps reading `checksum`; the compiler reads `f`. What does Lean check before it agrees? If you picked "Lean refuses", here is the one refusal there is, from `demos/ImplementedByType.lean`, where the attached function returns text:

```lean src=chapters/25-refinement/demos/ImplementedByType.lean
/--
error: Invalid `implemented_by` argument `ImplementedByType.checksumText`: `ImplementedByType.checksumText` has type
  List Nat → String
but `checksum` has type
  List Nat → Nat
-/
#guard_msgs in
@[implemented_by checksumText]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256
```

The types must match. Nothing else is compared: `checksumFast` has the right type and the wrong answer, and the file in LAB passed. That missing link between a proved definition and the code that runs in its place is the **trust gap**.

:::figure I89 caption="What you're looking at: one spec and two ways to attach fast code. implemented_by checks only the type; a csimp theorem proves the two functions equal. Either way the compiler and runtime stay trusted." misread="the fast function inherits the proof"

:::lean src=chapters/25-refinement/demos/ImplementedByGap.lean
`@[implemented_by f]` changes compiled code only: in the demo, `decide` proved the spec's answer from its definition, while `#eval` printed what `f` returns. Lean's own documentation of the attribute says the replacement "is not checked to be equivalent to the original definition" ([source at the pinned version](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Compiler/ImplementedByAttr.lean)).
:::

Why would anyone want such an attribute? Some fast code cannot be written as an ordinary Lean definition at all: code that compares two arrays by their memory address before comparing their elements, or that calls a library written in C. The attribute lets that code stand behind a definition that proofs can reason about. Lean's core library does the same thing with a sibling attribute, `@[extern]`, which hands a definition to a C function: `Nat.add` is marked `extern "lean_nat_add"` ([source](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Prelude.lean)). In both cases the proofs are about one thing and the program does another, and only a person can say whether the two match.

### Ask the question the attribute skipped

The pull request (the change proposed for review) that added `checksumFast` said "same function, faster". That is a statement, and Lean can check it at one input. `demos/FastDiffers.lean` asks it at `[1, 2, 3]`:

:::read-the-error 25-refinement/demos/FastDiffers
- Lean underlines `decide`, on line {{fact 25-refinement/demos/FastDiffers first_error_line}}: the tactic ran and reported a result, not a syntax problem.
- "proved that the proposition … is false" is a verdict, not a shrug: `decide` evaluated both sides at `[1, 2, 3]` and they differ. When `decide` cannot evaluate a statement, it prints a different message, as {{lesson 10-02}} showed for a statement with a variable.
- The real cause sits in the definition of `checksumFast`, several lines up: `dropLast` removes the last byte before the fold, so the last byte never reaches the sum. It is an off-by-one in a loop bound, the kind a test with one-byte packets would also catch.
- The fix is one of two. Remove the attribute, so the program runs the spec. Or write a fast version you can prove equal to the spec on every input, and let the proof attach it. That second road is `@[csimp]`.
:::

### `@[csimp]`: a theorem as the bridge

The tag `@[csimp]` goes on a theorem, not on a definition. The theorem must say that two functions are equal, `@f = @g`; once Lean has checked it, code compiled after the theorem runs `g` wherever it calls `f`. The equation is between the functions themselves, not between their values at some input. The `@` only stops Lean from filling in implicit arguments ({{lesson 01-04}}) on its own, so that `@f` names the whole function.

`demos/CsimpChecksum.lean` writes the fast version as a **tail-recursive** loop: the recursive call is the last thing each step does, so no step waits for the rest of the list. A running program keeps, for each call still waiting for an answer, a **stack frame**: a small block of memory holding where to resume and what to add. The spec leaves one waiting call per byte. The loop carries the running checksum in an extra argument, the **accumulator** `acc`, and leaves none:

```lean src=chapters/25-refinement/demos/CsimpChecksum.lean
/-- The loop: carry the running checksum in `acc`. -/
def checksumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | b :: bs, acc => checksumAcc bs ((acc + b) % 256)

/-- The fast version: the loop, started at `0`. -/
def checksumTR (bytes : List Nat) : Nat := checksumAcc bytes 0
```

On `[1, 2, 3]` the difference is visible. The spec's computation, written out by `specShape` in `examples/ChecksumCsimp.lean`, is {{fact 25-refinement/examples/ChecksumCsimp#nested eval}}: every addition waits until the rest of the list is done. The loop's running value after 0, 1, 2 and 3 bytes is {{fact 25-refinement/examples/ChecksumCsimp#running eval}}: one number, nothing waiting.

To prove `checksumTR` equals the spec, first say what the loop computes from any starting value, not only from `0`. This is the accumulator lemma of {{lesson 08-04}}, in `examples/ChecksumCsimp.lean`:

```lean src=chapters/25-refinement/examples/ChecksumCsimp.lean
theorem checksumAcc_eq (bytes : List Nat) (acc : Nat) (h : acc < 256) :
    checksumAcc bytes acc = (acc + checksum bytes) % 256 := by
  induction bytes generalizing acc with -- @at s1
  | nil =>
    simp only [checksumAcc, checksum] -- @at s2
    omega -- @at s3
  | cons b bs ih =>
    simp only [checksumAcc, checksum] -- @at s4
    rw [ih ((acc + b) % 256) (by omega)] -- @at s5
    omega -- @at s6
```

`generalizing acc` matters because the loop changes `acc` on every step: the hypothesis `ih` must hold for the new value `(acc + b) % 256`, not only for the `acc` you started with. The hypothesis `h : acc < 256` is there for the empty list, where the loop returns `acc` as it is and the spec side is `(acc + 0) % 256`; those agree only for a value below 256. The remainders are by a numeral, which is inside `omega`'s territory ({{lesson 10-02}}). From the lemma, the pointwise theorem `checksum_eq_checksumTR_at` follows: `checksum bytes = checksumTR bytes` for every `bytes`.

That theorem is not yet in the shape `@[csimp]` accepts. The demo pins Lean's refusal:

```lean src=chapters/25-refinement/demos/CsimpChecksum.lean
/--
error: invalid 'csimp' theorem, only constant replacement theorems (e.g., `@f = @g`) are currently supported.
-/
#guard_msgs in
attribute [csimp] checksum_eq_checksumTR_at
```

The compiler replaces one name by another, so it wants an equation between the two functions themselves. {{tactic funext}} ({{lesson 07-04}}) turns that equation back into the pointwise one:

```lean src=chapters/25-refinement/demos/CsimpChecksum.lean
/-- The two functions are equal; compiled code may run `checksumTR` wherever `checksum` appears. -/
@[csimp] theorem checksum_eq_checksumTR : @checksum = @checksumTR := by
  funext bytes
  exact checksum_eq_checksumTR_at bytes
```

The library does this to itself. Its textbook `List.length` and `List.map` are the definitions proofs work with, and each has a tail-recursive twin attached by a `@[csimp]` theorem ([source](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Data/List/Basic.lean)), so programs do not need one stack frame per list element. The `#check` cards show the two equations:

```lean src=chapters/25-refinement/demos/CsimpChecksum.lean
/-- info: List.length_eq_lengthTR : @List.length = @List.lengthTR -/
#guard_msgs in
#check @List.length_eq_lengthTR

/-- info: List.map_eq_mapTR : @List.map = @List.mapTR -/
#guard_msgs in
#check @List.map_eq_mapTR
```

### What each attribute asks you to trust

| | `@[implemented_by f]` | `@[csimp]` on `@f = @g` |
|---|---|---|
| What Lean checks | that `f` has the same type | the proof of the equation, in the kernel |
| What proofs read | the definition | the definition |
| What the program runs | `f` | `g`, in code compiled after the theorem |
| What `#print axioms` shows | nothing about the swap | the axioms of the equation's proof, like any theorem |
| What you still trust | the author of `f`, the compiler, the runtime | the compiler, the runtime |

Use `@[csimp]` whenever the fast version is ordinary Lean; keep `@[implemented_by]` for code you cannot prove equal, and treat each use as a claim someone must review. The checksum swap and the odd-number sum show the same move twice.

:::two-handed code name="the checksum swap"
The spec adds one byte at a time and waits for the rest of the packet at every step. The loop carries its running checksum and waits for nothing. The `@[csimp]` theorem in `examples/ChecksumCsimp.lean` is the only reason compiled code may run the loop for `checksum`:

```lean src=chapters/25-refinement/examples/ChecksumCsimp.lean
@[csimp] theorem checksum_eq_checksumTR : @checksum = @checksumTR := by
  funext bytes -- @at u1
  exact checksum_eq_checksumTR_at bytes -- @at u2
```

Its `#eval checksum [1, 2, 3]` prints {{fact 25-refinement/examples/ChecksumCsimp#small eval}}, the spec's answer, because the loop is proved to give it.
:::

:::two-handed math name="the odd-number sum"
The sum of the first n odd numbers, 1 + 3 + 5 + … + (2n − 1), is n². `sumOdd` in `examples/OddSum.lean` adds the terms one at a time; `sq` multiplies once. The induction proves them equal, and the `@[csimp]` theorem lets compiled code use the formula:

```lean src=chapters/25-refinement/examples/OddSum.lean
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- The formula: one multiplication. -/
def sq (n : Nat) : Nat := n * n

/-- The sum of the first `n` odd numbers is `n * n`. -/
theorem sumOdd_eq (n : Nat) : sumOdd n = n * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ n ih =>
    simp only [sumOdd, ih] -- @at s3
    grind -- @at s4

/-- The two functions are equal, so compiled code may run `sq` wherever `sumOdd` appears. -/
@[csimp] theorem sumOdd_eq_sq : @sumOdd = @sq := by
  funext n -- @at u1
  exact sumOdd_eq n -- @at u2
```

`#eval sumOdd 100000000` prints {{fact 25-refinement/examples/OddSum#big eval}}. The definition would need a hundred million additions; the compiled code needs one multiplication. Proofs about `sumOdd` still read the slow definition, and the theorem is what makes the swap honest.
:::

:::paper
The accumulator lemma, as you would write it. Claim: for every list of bytes `bs` and every `acc < 256`, the loop started at `acc` returns `(acc + checksum bs) mod 256`. Induction on `bs`, for all `acc` at once. If `bs` is empty, the loop returns `acc`, and `(acc + 0) mod 256 = acc` because `acc < 256`. If `bs = b :: rest`, the loop continues from `acc' = (acc + b) mod 256`, which is below 256, so the hypothesis gives `(acc' + checksum rest) mod 256`. Both that and `(acc + (b + checksum rest) mod 256) mod 256` equal `(acc + b + checksum rest) mod 256`, since taking remainders early does not change the final remainder. With `acc = 0`, the loop is the spec.
:::

:::not-proved
`checksum_eq_checksumTR` proves two Lean functions equal, from their definitions, using the axioms {{fact 25-refinement/examples/ChecksumCsimp axioms}}. It does not prove that the compiler translates either one faithfully, nor anything about `@[extern]` code ({{name Float}} arithmetic is such code, opaque to the kernel), memory or running time. `checksum_123` says nothing about a program that runs a different implementation: in `demos/ImplementedByGap.lean` that program printed another number. And an additive checksum misses errors by design: two swapped bytes have the same sum.
:::

:::deeper
`native_decide` ({{lesson 12-05}}) builds a proof by running compiled code. Put it next to `@[implemented_by]` and the trust gap reaches the logic. `demos/NativeFalse.lean` attaches the wrong `checksumFast` again and asks both deciders about `checksum [1, 2, 3]`:

```lean src=chapters/25-refinement/demos/NativeFalse.lean
/-- The kernel's answer. -/
theorem kernel_says : checksum [1, 2, 3] = 6 := by
  decide

/-- The compiled program's answer. -/
theorem compiled_says : checksum [1, 2, 3] = 3 := by
  native_decide

theorem oops : False := by
  have h6 := kernel_says
  have h3 := compiled_says
  omega
```

Each decider proves its own answer, so `False` follows, and from `False` anything does. The file's axiom list names the culprit: {{fact 25-refinement/demos/NativeFalse axioms}}. Next to the standard axioms sits the per-use axiom that `native_decide` adds, and it is why graded work in this course refuses `native_decide`. Lean's documentation of `@[implemented_by]` warns about exactly this combination.
:::

:::from-code
`@[implemented_by]` is how "a fast path behind a reference implementation" looks in Lean. In most languages the link between the two is a comment, a code review, or a property test that compares them on random inputs. Here the link is either a type check (`implemented_by`) or a proof (`csimp`), and you can see which one by reading the attribute.
:::

:::from-math
A theorem about `sumOdd` is a proof about the definition. A program that evaluates `sumOdd` with the formula n² is a computation that relies on an identity. `@[implemented_by]` lets a computation rely on an identity nobody proved; `@[csimp]` accepts only an identity the kernel has checked, much as a careful computer-algebra user rewrites with a proved lemma, not a remembered one.
:::

## IN YOUR EDITOR

Open `chapters/25-refinement/examples/ChecksumCsimp.lean` and put the cursor at the end of line {{fact 25-refinement/examples/ChecksumCsimp#s5 line}}, the `rw [ih …]` line in the `cons` case of `checksumAcc_eq`. The Infoview shows the goal before and after the rewrite:

:::state 25-refinement/examples/ChecksumCsimp@s5 both

`ih` holds for every starting value below 256, which is what `generalizing acc` bought. Here it is used at the loop's new value, `(acc + b) % 256`. Before the rewrite, the left side still mentions the loop; after it, neither side does. Both sides are remainders by 256 of sums built from `acc`, `b` and `checksum bs`, and `omega` treats `checksum bs` as one unknown number, so the last line is arithmetic it can finish. Then check this lesson's exercises from the repository root:

```sh
./prove check 25-04
```

To check the worked file on its own, run `./prove check chapters/25-refinement/examples/ChecksumCsimp.lean`. You should see:

:::expected 25-refinement/examples/ChecksumCsimp

## PRACTICE

**Warm-up** (`25-04-ex1`, 5 minutes): a request log's server errors, counted by a spec and by a loop. Prove what the loop computes from any count so far, then the `@[csimp]` theorem that attaches it. The attribute is already on the locked header; your work is the two proofs.

**Core** (`25-04-ex2`, 8 minutes): a teammate wants to attach three fast functions with `@[implemented_by]`. For each pair, prove they agree on every input or refute the claim with one input where they differ. Then say which attribute the true pair deserves.

**Read the proof state** (`25-04-st`, off the clock): five questions about the two readers on two short packets the lesson never tried, in `demos/ShortPackets.lean`.

**AI** (`25-ai1`, off the clock): an assistant's pull request attaches a fast function to a spec with proofs about it. Judge it before you change anything.

:::exercises

## EXPLAIN IT

Open `chapters/25-refinement/NOTES.md` (run `./prove notes 25` first if it does not exist yet) and answer the three prompts under 25-04, about the Core exercise `25-04-ex2`.

Compare your answers with "25-04 check your explanation" in `chapters/25-refinement/HINTS.md`.

## CARDS

```card
id: 25-04-a
q: Name the two attributes that attach fast code to a definition, and what Lean checks for each.
a: `@[implemented_by f]` on the definition: only that `f` has the same type. `@[csimp]` on a theorem `@f = @g`: the proof of that equation, checked by the kernel.
```

```card
id: 25-04-b
q: Asked to prove `checksumFast [1, 2, 3] = checksum [1, 2, 3]` (`demos/FastDiffers.lean`), Lean prints "Tactic `decide` proved that the proposition", then the proposition, then "is false". An assistant summarises: "decide could not decide whether the two checksums agree, so the result is unknown." Is the summary accurate?
a: No. `decide` did decide: it evaluated both sides at `[1, 2, 3]` and proved the statement false, so the two functions differ there. A `decide` that cannot evaluate a statement says something else (lesson 10-02 shows it for a statement with a variable).
```
