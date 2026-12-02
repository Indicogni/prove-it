---
id: 09-02
title: Specifying a sort
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [List.Perm, ~, open List, List.mem_cons]
requires: []
lens: both
lab: goal-tree
lab_model: 09-recursion-and-specs/examples/SortedRules
figures: [I61, I62, I152]
recall: [08-06-a, 05-02-a, 06-04-a]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: one from {{lesson 08-06}} on what `cases` does with a proof built by rules, one from {{lesson 05-02}} on splitting a proof of `p ∨ q`, and one from {{lesson 06-04}} on proving an `∃` with a witness. This lesson uses all three, the first one most.

## COMMIT

A sorting function takes a list of numbers and returns the same numbers in order. Before you prove anything about one, you need a statement that says what "sorts the list" means. {{lesson 08-06}} defined `Sorted xs` by three rules, the way it defined `Ev`: the empty list is sorted, a list of one element is sorted, and a head that is at most the next element, in front of a sorted list, gives a sorted list. Here is a candidate statement built from it, and a function that meets it.

```lean
def badSort (_ : List Nat) : List Nat := []
```

```commit
id: a
kind: choice
prompt: A teammate proves `theorem badSort_sorted : ∀ xs, Sorted (badSort xs)` and says the sort is now verified. `badSort` returns `[]` for every input. Is "the output is sorted" a specification of sorting?
choice: x | Yes: the theorem covers every input, not a few tests. | misc=M71
choice: y | No: a function that throws its input away meets it. | correct
choice: z | No: `Sorted` cannot hold for every output, so the proof must be wrong. | misc=sorted-unprovable
choice: w | Yes, once a few `#guard` tests on real inputs pass as well. | misc=M2
feedback: x | Covering every input is the strength of a theorem, and the theorem is true. What it says about each input is too little: "the output is sorted" holds for an output that has nothing to do with the input.
feedback: y | Right. The statement asks only that the output is in order, and the empty list is in order. A function that keeps nothing meets it.
feedback: z | The proof is fine, and the theorem is true. `badSort` returns `[]`, and the rule `nil` proves `Sorted []` in one step. Lean checked a correct proof of a weak statement.
feedback: w | A test checks the inputs it lists. A test like `badSort [3, 1, 2] == [1, 2, 3]` would catch `badSort`, but a function that is right on your test inputs and wrong elsewhere passes both the tests and this theorem. Tests do not make a weak statement strong.
```

Two more functions join `badSort`. `idSort` returns its input unchanged. `insertionSort` is a correct sort: it inserts each element into its place in the sorted rest. Some choices below use the symbol `~`: `ys ~ xs` is read "`ys` is a permutation of `xs`", and means that `ys` is `xs` with its elements put in some order.

```commit
id: b
kind: choice
prompt: Call the input `xs` and the output `ys`. Which statement rejects both `badSort` (returns `[]`) and `idSort` (returns its input unchanged), and accepts `insertionSort`?
choice: x | `Sorted ys` | misc=M71
choice: y | `Sorted ys`, and `ys` has the same length as `xs` | misc=length-enough
choice: z | `Sorted ys`, and `ys ~ xs` | correct
choice: w | `ys ~ xs` | misc=perm-alone-enough
choice: v | `ys ~ xs`, and `ys` has the same length as `xs` | misc=perm-alone-enough
feedback: x | `badSort` meets it, as the first prediction showed. A condition that only looks at the output cannot notice that the output forgot the input.
feedback: y | The length rejects `badSort`. It does not reject a function that returns as many zeros as the input has elements: `[0, 0, 0]` is sorted and as long as `[3, 1, 2]`. Length keeps the count, not the elements.
feedback: z | Right. `Sorted` rejects `idSort`, whose output can be out of order. `~` rejects `badSort`, whose output lost the elements. Each half rejects what the other lets through.
feedback: w | `~` rejects `badSort`, but `idSort` returns its input, and every list is a permutation of itself. A rearrangement that is not in order is still a rearrangement.
feedback: v | The length adds nothing: a permutation already has as many elements as the list it rearranges. So this is `~` alone, and `idSort` still meets it.
```

## LAB

:::lab goal-tree model=09-recursion-and-specs/examples/SortedRules caption="What you're looking at: the proof that [1, 3, 3, 7] is sorted, drawn as a tree of goals. Each apply of a rule opens a comparison and a shorter list. Step with Next and Previous."
Before you step: how many uses of a rule does a proof of `Sorted [1, 3, 3, 7]` need, and which rule ends it?
:::

:::reveal a
No, although Lean accepts the theorem. It is one line, the rule `nil` applied to whatever list came in:

```lean
theorem badSort_sorted : ∀ xs, Sorted (badSort xs) := fun _ => Sorted.nil
```

The file `examples/BadSort.lean` holds `badSort_sorted` and the other theorems of this lesson, and the built-but box below shows what `./prove check` prints for it.
:::

:::built-but 09-recursion-and-specs/examples/BadSort prompt="The file builds green, and badSort_sorted is in it. Before you open the answer: what has Lean checked, and why is badSort still not a sort?"
Lean checked that the proof proves the statement, for every list `xs`. That is all a green build ever says. The statement asks for one thing, that the output is in order, and `[]` is in order: the derivation of `Sorted []` is a single use of `nil`, with nothing above it. The kernel checked it. It still says nothing about your sort. A theorem is as good as its statement, and reading the statement is your job.
:::

:::misconception M71 src=chapters/09-recursion-and-specs/examples/BadSort.lean
"Whatever it returns is right" is half of a specification. A function that returns nothing, or nothing useful, meets it. Every specification in this chapter has a second half that forces the function to do its work.
:::

:::reveal b
`Sorted ys` together with `ys ~ xs`. The file `examples/BadSort.lean` runs the four functions on `[3, 1, 2]` and proves, for each candidate condition, whether that output meets it. Each cell names the theorem that settles it.

| Function | Output on `[3, 1, 2]` | `Sorted ys` | same length | `ys ~ xs` |
|---|---|---|---|---|
| `badSort` | {{fact 09-recursion-and-specs/examples/BadSort#outBad eval}} | meets: `badSort_sorted` | fails: `badSort_length` | fails: `badSort_not_perm` |
| `zeroSort` | {{fact 09-recursion-and-specs/examples/BadSort#outZero eval}} | meets: `zeroSort_sorted` | meets: `zeroSort_length` | fails: `zeroSort_not_perm` |
| `idSort` | {{fact 09-recursion-and-specs/examples/BadSort#outId eval}} | fails: `idSort_not_sorted` | meets: `idSort_length` | meets: `idSort_perm` |
| `insertionSort` | {{fact 09-recursion-and-specs/examples/BadSort#outIns eval}} | meets: `insertionSort_sorted` | meets: `insertionSort_length` | meets: `insertionSort_perm` |

`zeroSort` returns as many zeros as the input has elements. Only the pair `Sorted ys` and `ys ~ xs` rejects all three wrong functions and keeps `insertionSort`. A table like this, one row per wrong function and a mark where a condition rejects it, is called a **kill table**: a condition that rejects a wrong function "kills" it.
:::

## REASON

If you picked "the theorem covers every input", you trusted the word "every" and did not read what was claimed about each input. That is the trap of this lesson, and it catches experienced people.

### What a sort should promise

A **specification**, or **spec**, says what the right answer is. An **implementation** says how to compute it. `insertionSort` is an implementation. The spec is a statement about its input `xs` and its output `ys`, and a theorem then says that the implementation meets the spec, for every input. This lesson writes the spec; {{lesson 09-05}} proves the first half of it for `insertionSort`.

A spec comes in one of two kinds:

| Kind of spec | What you write | What the theorem says | Example |
|---|---|---|---|
| reference implementation | a second, plain function `spec` | `impl x = spec x` | `fibFast_eq` in {{lesson 09-01}}, on the core paths |
| property | a statement `P` about an input and an output | `P x (impl x)` | the sort spec below |

A sort's spec is a property: it does not say how to sort, only how to recognise a sorted rearrangement of the input. It has two halves:

1. `ys` is in order: `Sorted ys`.
2. `ys` holds exactly the elements of `xs`: `ys ~ xs`.

### Half one: sorted, as rules

Core Lean has no `List.Sorted`. The demo file `demos/PermRules.lean` pins what Lean says when you ask:

```lean
/-- error: Unknown constant `List.Sorted` -/
#guard_msgs in
#check List.Sorted
```

Core has `List.Pairwise`, a relation that asks a condition of every pair of elements, earlier against later, which this chapter does not use. The chapter writes its own `Sorted`, the same three rules as in {{lesson 08-06}}, with the premises written as arrows:

```lean
/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)
```

Read them aloud. The empty list is sorted. A list of one element is sorted. If `x ≤ y` (`≤` is read "at most", typed `\le`) and `y :: rest` is sorted, then `x :: y :: rest` is sorted. The rule says "at most", not "less than", so repeated elements are allowed: the derivation of `Sorted [1, 3, 3, 7]` uses `3 ≤ 3`. A proof that a list is sorted is a **derivation**: a tree of rule uses, what the lab drew.

:::fold Write something before opening: how many rule uses does a proof of `Sorted []` need, the output of `badSort`?
One: the rule `nil`, with nothing above it. No comparison is checked, because there is nothing to compare. That is why the theorem about `badSort` is one line.
:::

:::fold Write something before opening: `Sorted` compares only neighbours. Does it also say that every earlier element is at most every later one?
Yes. From `x ≤ y` and `y ≤ z` follows `x ≤ z` (`≤` is transitive), so neighbour by neighbour, every element is at most every element after it. This chapter does not prove that step in Lean. The all-pairs form exists in core as `List.Pairwise (· ≤ ·)`, where `(· ≤ ·)` is the comparison as a function of two arguments; this chapter keeps the three rules, because `cases` reads them one neighbour at a time.
:::

:::figure I61 caption="What you're looking at: top, a derivation of Sorted [1, 3, 3, 7], one bar per rule use, premises above. Bottom, the only attempt at Sorted [1, 4, 2] needs 4 ≤ 2, which has no proof." misread="an inductive predicate is a function returning `Bool`"

The same rules refute. `cases` asks which rule built a proof ({{lesson 08-06}}), and for `[1, 4, 2]` only `cons` fits, twice:

```lean
theorem not_sorted_142 : ¬ Sorted [1, 4, 2] := by
  intro h -- @at n1
  cases h -- @at n2
  next _ hrest => -- @at n3
    cases hrest -- @at n4
    next h42 _ => omega -- @at n5
```

After the first `cases`, the state is:

:::state 09-recursion-and-specs/examples/SortedRules@n2 after

The two hypotheses with a dagger are the premises of `cons`, and `next _ hrest =>` names them. The second `cases` asks the same about `hrest`; only `cons` fits again, and its comparison, named `h42`, says that 4 is at most 2. `omega` refutes it.

:::figure I152 caption="What you're looking at: the picture from 08-06. A derivation is a stack of rule uses; cases keeps only the rules whose conclusion can match the proof you hold." misread="an inductive predicate is computed like a `Bool`"

:::familiar math
An inductive predicate is an inductively defined set: here, the smallest set of lists that contains `[]` and every `[x]`, and is closed under putting a head that is at most the next element in front.
:::

:::familiar code
A function `isSorted : List Nat → Bool` would answer yes or no. `Sorted` answers nothing: it lists the ways to build evidence. A test calls a validator; a proof builds the evidence.
:::

:::fold Write something before opening: why not write a function isSorted that returns a Bool, and make the spec isSorted ys = true?
You can, and `decide` could then check it on lists written out in full. The price is that the spec is now a program, and a bug in `isSorted` is a bug in the spec. The three rules can be read and checked by eye, and nothing runs. Whichever you pick, a theorem can tie the two together, the way `ev_double` in {{lesson 08-06}} tied `Ev` to `2 * k` in one direction.
:::

### Half two: a permutation

Core Lean does have permutations. Here is `#print List.Perm` from the same demo:

```lean
/--
info: inductive List.Perm.{u} : {α : Type u} → List α → List α → Prop
number of parameters: 1
constructors:
List.Perm.nil : ∀ {α : Type u}, [].Perm []
List.Perm.cons : ∀ {α : Type u} (x : α) {l₁ l₂ : List α}, l₁.Perm l₂ → (x :: l₁).Perm (x :: l₂)
List.Perm.swap : ∀ {α : Type u} (x y : α) (l : List α), (y :: x :: l).Perm (x :: y :: l)
List.Perm.trans : ∀ {α : Type u} {l₁ l₂ l₃ : List α}, l₁.Perm l₂ → l₂.Perm l₃ → l₁.Perm l₃
-/
#guard_msgs in
#print List.Perm
```

The first line names the type of `List.Perm`. `.{u}` and `Type u` say that it works for lists of any type, of any size class (a *universe level*, which keeps types of types consistent); in this chapter the type is always `Nat`, so read past them. {{name List.Perm}} is rules again, four of them. `nil`: the empty list is a permutation of itself. `cons`: put the same element in front of two lists that are permutations of each other. `swap`: exchanging the first two elements gives a permutation. `trans`: two rearrangements in a row are a rearrangement. `l₁.Perm l₂` is written `l₁ ~ l₂`, read "`l₁` is a permutation of `l₂`" and typed with the tilde key, `~`.

The notation is **scoped**: it exists only after `open List`, which makes the names and notations of the namespace `List` available. `demos/PermScoped.lean` writes `[3, 1, 2] ~ [1, 2, 3]` without it:

:::read-the-error 09-recursion-and-specs/demos/PermScoped
- Lean stops at line {{fact 09-recursion-and-specs/demos/PermScoped first_error_line}}, at the `~`, and skips the rest of that command.
- "unexpected token" means the parser met a symbol it has no rule for at that point. Without `open List`, `~` is not an operator, so Lean reads `[3, 1, 2]` as the whole statement and expects `:=` next.
- The cause is a missing line above the statement, not the statement itself, and the message does not mention `open`.
- The fix: write `open List` after the `namespace` line, as `examples/BadSort.lean` does, or write `List.Perm [3, 1, 2] [1, 2, 3]`.
:::

On lists written out in full, `decide` checks `~`:

```lean
example : [3, 1, 2] ~ [1, 2, 3] := by decide
example : ¬ ([] : List Nat) ~ [5] := by decide
example : ¬ [1, 1, 2] ~ [1, 2, 2] := by decide
```

Read the third line twice. Both lists hold a `1` and a `2`, and both have three elements, but one has two copies of `1` and the other two copies of `2`. Reordering never changes how often an element occurs, so they are not permutations of each other. Put another way, `~` is equality of multisets, collections where order does not count and repeats do. That the four rules capture exactly this is a theorem of the library, not their definition.

:::lean src=chapters/09-recursion-and-specs/demos/PermRules.lean
Core Lean supplies a procedure that decides `~` for two lists of numbers, so `decide` settles it when both lists are written out. For a list it does not know, such as a variable `xs`, there is nothing to run.
:::

Now both halves fit in one definition:

```lean
/-- `ys` is a sort of `xs`: it is sorted, and it is a permutation of `xs`. -/
def IsSortOf (ys xs : List Nat) : Prop := Sorted ys ∧ ys ~ xs
```

The kill table of the second prediction is this definition at work: `Sorted` kills `idSort`, `~` kills `badSort` and `zeroSort`, and only `insertionSort` survives both.

### Two words for two promises

Two words name the two promises that most specs make. A program is **sound** when nothing wrong is in its output: everything it returns is right. It is **complete** when nothing right is left out: everything that belongs in the output is there. A search that may report that there is no answer is one instance: sound means every answer it gives is a real answer, complete means it gives one whenever one exists. A filter is a second instance, and the sort spec's `~` a third.

:::fold Write something before opening: in the sort spec, which promise does `ys ~ xs` make, and which does `Sorted ys`?
`ys ~ xs` makes both at once. Every element of the output came from the input, as often: nothing wrong in the output, soundness. Every element of the input is in the output, as often: nothing right left out, completeness. `Sorted ys` is neither; it is a promise about the order of the output, not about which elements are in it, and a function meets it by returning little.
:::

:::two-handed math name="the divisor finder"
A divisor finder takes `n` and may return a divisor `d` of `n` with `1 < d < n`, or `none` (`∣` is read "divides", typed `\mid`). Its two promises, from `examples/DivisorFinder.lean`:

```lean
def IsSoundFinder (f : Nat → Option Nat) : Prop :=
  ∀ n d, f n = some d → 1 < d ∧ d < n ∧ d ∣ n
```

```lean
def IsCompleteFinder (f : Nat → Option Nat) : Prop :=
  ∀ n, (∃ d, 1 < d ∧ d < n ∧ d ∣ n) → f n ≠ none
```

The finder `neverFinds` returns `none` for every `n`. It is sound, because it never answers:

```lean
theorem neverFinds_sound : IsSoundFinder neverFinds := by
  intro n d h -- @at s1
  cases h -- @at s2
```

`h` says `neverFinds n = some d`, which computes to `none = some d`. No rule builds an equation between two different constructors, so `cases h` leaves nothing. It is not complete: `4` has the divisor `2`, and the finder says `none`.

```lean
theorem neverFinds_incomplete : ¬ IsCompleteFinder neverFinds := by
  intro h -- @at c1
  have h4 := h 4 ⟨2, by decide, by decide, by decide⟩ -- @at c2
  exact h4 (by rfl) -- @at c3
```
:::

:::two-handed code name="the filter spec"
A filter keeps the elements of a list that pass a test `p : Nat → Bool`. Soundness: every element of the output passes. Completeness: every element of the input that passes is in the output. From `examples/FilterSpec.lean`, where `y ∈ xs` is read "`y` is an element of `xs`" and typed `\in`:

```lean
/-- Soundness: every element of the output passes the test. -/
def IsSoundFilter (p : Nat → Bool) (f : List Nat → List Nat) : Prop :=
  ∀ xs y, y ∈ f xs → p y = true

/-- Completeness: every element of the input that passes the test is in the output. -/
def IsCompleteFilter (p : Nat → Bool) (f : List Nat → List Nat) : Prop :=
  ∀ xs y, y ∈ xs → p y = true → y ∈ f xs
```

`dropAll` returns `[]` for every list. Nothing it returns fails the test, because it returns nothing:

```lean
theorem dropAll_sound (p : Nat → Bool) : IsSoundFilter p dropAll := by
  intro xs y h -- @at f1
  cases h -- @at f2
```

`h` says `y ∈ []`, and no rule builds that, so `cases h` leaves no goal. The file also proves the mirror image: `keepAll`, which returns its input, is complete (`keepAll_complete`) and not sound, since it keeps the odd `3` when the test asks for even numbers (`keepAll_unsound`). Each lazy filter keeps one promise and breaks the other.
:::

:::figure I62 caption="What you're looking at: three divisor finders against two promises. The finder that never answers keeps soundness only, the one that always answers 1 keeps completeness only, and a correct finder keeps both." misread="soundness alone is a full spec"

Other specs name their two halves by what they say. Gate 09 asks for a function that returns the largest element of a list, and its spec has a **membership** half (the result is in the list) and an **upper-bound** half (every element is at most the result). In the two words, membership is soundness, since the answer is never something that is not in the list, and the upper bound is completeness, since no larger element is missed. The lesson for every kind of spec is the same: a spec with only one half lets a lazy function through.

### Membership, one element at a time

The membership half says "the result is in the list". `x ∈ xs` is read "`x` is an element of `xs`" and typed `\in`. To prove or use it, you look at the list one element at a time with {{name List.mem_cons}}, whose card is in `demos/PrintSpecs.lean`:

```lean
/--
info: List.mem_cons.{u_1} {α✝ : Type u_1} {b : α✝} {l : List α✝} {a : α✝} : a ∈ b :: l ↔ a = b ∨ a ∈ l
-/
#guard_msgs in
#check List.mem_cons
```

Ignore the type parameter; here it is always `Nat`. The card says: `a` is in `b :: l` exactly when `a = b` or `a` is in `l`. `rw [List.mem_cons]` turns a membership goal into an "or", and you pick a side:

```lean
theorem three_mem : 3 ∈ [1, 3] := by
  rw [List.mem_cons] -- @at m1
  right -- @at m2
  rw [List.mem_cons] -- @at m3
  left -- @at m4
  rfl -- @at m5
```

After the first rewrite the goal is {{goals 09-recursion-and-specs/examples/SortedRules@m1}}. To use a hypothesis `h : x ∈ y :: ys` instead, write `rcases List.mem_cons.mp h with h | h`: `.mp` takes the left-to-right direction of the `↔` ({{lesson 05-04}}), and `rcases` splits the "or" ({{lesson 05-02}}). The read-the-state item practises this.

:::paper
Every list of one element is sorted: the rule `single` concludes it, with nothing to check. The list `[3, 1]` is not sorted. Suppose it were. A sorted list with two elements in front can only come from the rule `cons`, which needs `3 ≤ 1`. That is false, so no proof exists.
:::

:::not-proved
`IsSortOf` says nothing about stability (the order of equal elements, which only matters for records with keys), speed, or lists of anything other than numbers. The facts about `insertionSort` here are checked on one input, `[3, 1, 2]`; {{lesson 09-05}} proves the `Sorted` half for every input, and the permutation half waits for {{lesson 10-05}}. `Sorted` is this chapter's own definition: whether it means "in order" is your reading of three rules. The axioms of `examples/BadSort.lean` are {{fact 09-recursion-and-specs/examples/BadSort axioms}}: Lean's standard axioms, harmless; worry about `sorryAx` or an axiom of your own.
:::

:::from-math
Core Lean already proves both halves for its own merge sort, `List.mergeSort`: `List.pairwise_mergeSort` says the output is in order, stated with `List.Pairwise`, and `List.mergeSort_perm` that it is a permutation of the input; their cards are in `demos/PrintSpecs.lean`. Neither half is left to tests. Mathlib (chapter 30) goes one step further: it defines sortedness once, for a list of any type with an order, proves both halves for its own insertion sort, and proves that its sortedness says the same as core's `List.Pairwise (· ≤ ·)`.

Live link (optional, ungraded): the file below shows Mathlib's cards for each of these, both halves on `[3, 1, 2]`, and `insertionSort_sorts`, the lesson's `IsSortOf` stated for every list in any linear order. Open it, then state and prove the same pair for the descending order `(· ≥ ·)`. Mathlib names the lemmas for that order by writing `GE` where the file's names have `LE`.

{{live 09-recursion-and-specs/live/MathlibSort}}
:::

:::from-code
Property-based testing checks these two halves on random inputs: generate a list, sort it, check that the result is in order and has the same elements. That finds bugs fast. A theorem checks the same two properties for every input. Mutation testing, which plants bugs and asks whether the tests notice, is the kill table of the second prediction, run by a tool.
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/SortedRules.lean` and put the cursor at the end of the second `cases` line in `not_sorted_142`, `cases hrest`, line {{fact 09-recursion-and-specs/examples/SortedRules#n4 line}}. Before you look, say which hypotheses the one remaining case holds, and which of them `omega` will use. Then compare:

:::state 09-recursion-and-specs/examples/SortedRules@n4 after

Now change the list to `[1, 2, 4]`, in the statement, and read what Lean says at `omega`. Then change it back.

:::fold Write something before opening: what will `omega` say about `[1, 2, 4]`?
`demos/SortedTrue124.lean` is the same proof on `[1, 2, 4]`:

{{output 09-recursion-and-specs/demos/SortedTrue124}}

Both `cases` steps still go through, but the comparisons they leave, `1 ≤ 2` and `2 ≤ 4`, are true. To prove `False`, `omega` needs hypotheses that contradict each other, and facts about fixed numbers that hold give it nothing to use. The list is sorted, so a refutation was the wrong proof to attempt.
:::

In `examples/BadSort.lean`, delete the line `open List` and read the first error: it is the one the read-the-error block on `~` explains. Put the line back.

Run this lesson's checks from the repository root:

```sh
./prove check 09-02
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 09-recursion-and-specs/examples/SortedRules

## PRACTICE

The Warm-up builds one derivation, refutes a list two rules deep, and proves a membership one element at a time, with the first step of each supplied. The Core gives you a complete model for `badSort` and a changed function: in the math variant, a divisor finder that answers `1` every time, and you decide which promise it keeps; in the code variant, `headSort`, which keeps the first element and drops the rest. The read-the-state item uses a membership hypothesis through `List.mem_cons`, the move Gate 09 needs.

- Warm-up `09-02-ex1` in the browser: {{live 09-recursion-and-specs/exercises/02-ex1-build-a-derivation/SortedBuild}}
- Core `09-02-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/02-ex2m-the-finder-that-always-answers/AlwaysOne}}
- Core `09-02-ex2` in the browser: {{live 09-recursion-and-specs/exercises/02-ex2-the-sort-that-keeps-one/HeadSort}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-02, about the Core exercise you did (`09-02-ex2m` or `09-02-ex2`).

Compare your answers with "09-02 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-02-a
q: Name the two halves of a sort's specification, and a function that meets each half alone.
a: `Sorted ys` (the output is in order), met by `badSort`, which returns `[]`; and `ys ~ xs` (the output is a permutation of the input), met by `idSort`, which returns its input. A sort must meet both.
```

```card
id: 09-02-b
q: Why does `[3, 1, 2] ~ [1, 2, 3]` fail to parse in a file without `open List`?
a: `~` is scoped notation for `List.Perm`: it exists only after `open List`. Without it, Lean meets `~` as an unknown token and stops with a parse error; write `open List` or `List.Perm [3, 1, 2] [1, 2, 3]`.
```
