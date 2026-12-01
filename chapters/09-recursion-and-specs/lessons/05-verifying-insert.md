---
id: 09-05
title: Verifying `insert`
minutes: 38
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
lab_model: 09-recursion-and-specs/examples/InsertSorted
figures: [I905]
recall: [09-02-a, 08-06-a, 09-01-b]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 09-02}} on the two halves of a sort's specification, one from {{lesson 08-06}} on what `cases` does with a proof built by rules, and one from {{lesson 09-01}} on what `split` does to an `if`. This lesson proves the first half of that specification, by induction on a proof built by rules, with `split` in every case.

## COMMIT

{{lesson 09-02}} wrote the specification of a sort and left the proof for later. This lesson proves half of it. Here is the sort, insertion sort, from `examples/InsertSorted.lean`:

```lean
/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)
```

`insert` walks along a sorted list and puts `x` in front of the first element that is at least `x` (`≤` is read "is at most" and typed `\le`). `insertionSort` sorts the tail first, then inserts the head into it. On the list `[5, 2, 8, 1, 9, 3]` it returns {{fact 09-recursion-and-specs/examples/InsertSorted#run1 eval}}. The half of the spec proved here is `Sorted`, the three rules from {{lesson 08-06}} and {{lesson 09-02}}:

```lean
/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)
```

The key theorem is `insert_sorted`: if `h : Sorted xs`, then `Sorted (insert x xs)`.

```commit
id: a
kind: number
prompt: The proof of `insert_sorted` starts with `induction h`, where `h : Sorted xs` is the hypothesis. How many goals are open after that line?
answer: {{fact 09-recursion-and-specs/examples/InsertSorted#i1 goals_after}}
band: exact | Right: one goal per rule of `Sorted`. Induction on a proof asks "which rule built it?", and each rule is a case.
band: close | Close, but goal counts are exact. Count again, one goal per thing that can have built `h`.
band: low | Too few. Induction never merges rules: a proof of `Sorted xs` could have come from any of them, so each one is a case of its own. | misc=induct-like-list
band: high | Too many. Induction on `h` gives one goal per rule, not one per element of the list or per hypothesis. | misc=induct-like-list
band: other | If you said two, you counted the cases of induction on a list, `[]` and `x :: xs`. If you said four or more, you counted something else again: the elements of a list, or the hypotheses of the rules. This induction is on the proof `h`, and its cases are the rules that can build `h`. | misc=induct-like-list
```

In the case of the rule `cons`, the list is `y :: z :: rest`. Here is that case when `x ≤ y` is false, after `rw [insert] at ih`, `rw [insert]` and `split` on the goal:

:::state 09-recursion-and-specs/examples/InsertSorted@c6 after

```commit
id: b
kind: choice
prompt: In each of these two goals, the next step is the rule `Sorted.cons`, with `ih` as its last premise. What else is needed before `Sorted.cons` can use `ih`?
choice: x | Nothing: `split` took apart the `if` in `ih` as well. | misc=split-also-hyps
choice: y | Take apart the `if` in `ih` too, and pair its cases with the goal's. | correct
choice: z | A second induction, on `rest`, to reach inside `ih`. | misc=new-induction
feedback: x | `split` works on the goal only. Every hypothesis keeps its `if`, so `ih` still says `Sorted (if x ≤ z then … else …)`, and `Sorted.cons` wants a list with a known head.
feedback: y | Right. `split at ih` does to `ih` what `split` did to the goal. Of the resulting pairings, the ones that match are closed by the rule `cons`, and the ones that contradict each other by `omega`.
feedback: z | `ih` is already the right hypothesis: it is the claim for the shorter list `z :: rest`. Nothing is missing from it; its `if` is still folded up. Unfold and split it, and it fits.
```

## LAB

:::lab proof-theater model=09-recursion-and-specs/examples/InsertSorted caption="What you're looking at: insert_sorted and insertionSort_sorted, proved one tactic at a time, with Lean's goals after each step. Step with Next and Previous, or the arrow keys."
Before `induction h`, say how many goals you expect. In the case `cons`, stop at the `split` that follows `rw [insert]`: read `ih` before and after it. Then step through `split at ih` and say which of the two new cases can happen.
:::

:::reveal a
{{fact 09-recursion-and-specs/examples/InsertSorted#i1 goals_after}} goals, tagged `nil`, `single` and `cons`: one for each rule that could have built `h`. The list `xs` has two shapes, but a proof of `Sorted xs` has three ways to be built, and `induction h` follows the proof. REASON shows the three goals as Lean prints them.
:::

:::reveal b
`split` on the goal leaves `ih` as it was. The demo `demos/InsertIfLeft.lean` hands that `ih` to `Sorted.cons` anyway, and Lean refuses; REASON reads the message. The proof in the lab adds `split at ih` in each case of the goal and pairs the cases: two pairings match, and two cannot happen.
:::

## REASON

If you said two goals in commit a, you counted the shapes of a list. That is the induction of {{lesson 08-02}}, and it is not the one used here. This proof follows the rules that built `h`.

### The plan, on paper first

Before any Lean, here is the proof as you would write it on paper. The phrase "the derivation of `Sorted xs`" means the proof of it, built rule by rule; {{lesson 08-06}} called induction on it **rule induction**.

:::paper
Claim: if `xs` is sorted, so is `insert x xs`. Induction on the derivation of "`xs` is sorted".

- Rule `nil`, so `xs = []`: `insert x []` is `[x]`, sorted by `single`.
- Rule `single`, so `xs = [y]`: if `x ≤ y`, the result is `[x, y]`, sorted by `cons` because `x ≤ y`. Otherwise it is `[y, x]`, sorted by `cons` because `y < x`.
- Rule `cons`, so `xs = y :: z :: rest`, with `y ≤ z`, `z :: rest` sorted, and by induction `insert x (z :: rest)` sorted. If `x ≤ y`, the result is `x :: y :: z :: rest`, sorted by `cons` from `x ≤ y` and the sorted input. Otherwise it is `y :: insert x (z :: rest)`. Its second element is `x` if `x ≤ z`, and `z` otherwise. In the first case `y ≤ x`, because `x ≤ y` is false; in the second, `y ≤ z` is a premise of the rule. Either way `cons` finishes, with the induction hypothesis as its last premise.
:::

Why induct on the derivation and not on the list? Because the rule `cons` hands over exactly what the hard case needs: `y ≤ z`, and an induction hypothesis about `z :: rest`, the list that `insert` recurses into.

:::familiar math
If you write proofs, this is induction over the ways a statement can be derived, used in logic to prove that everything a set of rules generates has some property. The property here is "inserting `x` gives a sorted list", checked once per rule, assuming it for the rule's premise.
:::

Here is the proof in Lean. Each `next` line takes the next case, in the order the rules are listed (`nil`, `single`, `cons`), and names the values that rule was given. The rule `cons` calls its numbers `x` and `y`, but `x` is taken, the number being inserted, so the case line names them `y` and `z`. `(by assumption)` inside a term proves a premise from a hypothesis already in the context.

```lean
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  induction h -- @at i1
  next =>
    exact Sorted.single x -- @at n1
  next y =>
    unfold insert -- @at s1
    split -- @at s2
    · exact Sorted.cons x y [] (by assumption) (Sorted.single y) -- @at s3
    · rw [insert] -- @at s4
      exact Sorted.cons y x [] (by omega) (Sorted.single x) -- @at s5
  next y z rest hyz hs ih =>
    unfold insert -- @at c1
    split -- @at c2
    · exact Sorted.cons x y (z :: rest) (by assumption) (Sorted.cons y z rest hyz hs) -- @at c3
    · rw [insert] at ih -- @at c4
      rw [insert] -- @at c5
      split -- @at c6
      · split at ih -- @at c7
        · exact Sorted.cons y x (z :: rest) (by omega) ih -- @at c8
        · omega -- @at c9
      · split at ih -- @at c10
        · omega -- @at c11
        · exact Sorted.cons y z (insert x rest) hyz ih -- @at c12
```

### The first two rules

Here are the goals right after `induction h`:

:::state 09-recursion-and-specs/examples/InsertSorted@i1 after

The names with a dagger, such as `x✝`, are **inaccessible**: Lean made them up, and you cannot type them. `next y z rest hyz hs ih =>` gives them names you can use, in the order the rule lists its arguments: the numbers, the list, the premise `y ≤ z`, the premise `Sorted (z :: rest)`, and last the induction hypothesis. The `xs : List Nat` at the top is left over from the statement; no goal mentions it.

The case `nil` is one rule: `insert x []` computes to `[x]`, and `Sorted.single x` proves that. In the case `single`, `unfold insert` turns the goal into an `if`, and `split` takes it apart. Two ways to open `insert` appear in this proof. `unfold insert` opens each `insert` that is in the goal once; the `insert x []` that appears inside the result is new and stays, so `rw [insert]` (or `exact`, which computes it) handles it.

:::state 09-recursion-and-specs/examples/InsertSorted@s2 after

Each case carries the test as a hypothesis, `h✝ : x ≤ y` or `h✝ : ¬x ≤ y` (`¬` is read "not", typed `\not`). Its name is inaccessible, so the proof reaches it with `(by assumption)`, which searches the context. In the second case `rw [insert]` unfolds the `insert x []` that is left, and `(by omega)` derives `y ≤ x` from `¬x ≤ y`.

### The last rule, where the induction hypothesis lives

The case `cons` starts the same way. If `x ≤ y`, `x` goes in front, and the input's own proof finishes it: `Sorted.cons y z rest hyz hs` rebuilds `Sorted (y :: z :: rest)`. If not, `y` stays first, and the rest is `insert x (z :: rest)`. To use `Sorted.cons y _`, you must name the second element, and it sits inside `insert`. So the proof unfolds `insert` in `ih` and in the goal, and splits the goal:

:::state 09-recursion-and-specs/examples/InsertSorted@c6 after

This is the state of commit b. Read `ih` in both goals. The goal's `if` is gone; `ih` still has its own. `split` replaces every `if` with its test in the goal, and none in the hypotheses. Here is what happens if you hand that `ih` to the rule anyway, from `demos/InsertIfLeft.lean`:

:::read-the-error 09-recursion-and-specs/demos/InsertIfLeft
- Lean underlines `ih`, the last argument of the first `exact`, on line {{fact 09-recursion-and-specs/demos/InsertIfLeft first_error_line}}. It reports the same problem on the next line, in the other case.
- "Application type mismatch: The argument `ih` has type …" is what `ih` says: still an `if`. "is expected to have type `Sorted (x :: z :: rest)`" is what the last premise of `Sorted.cons y x (z :: rest)` needs. The `?m` stands where `(by omega)` was written: a hole Lean had not filled when it stopped.
- The real cause is a missing step, not this line. The goal's case knows `x ≤ z`, but `ih` was never told. Lean does not rewrite one `if` because another, with the same test, was split.
- The fix: `split at ih` in each case of the goal, then use `ih` in the case where the two tests agree.
:::

`split at ih` does to a hypothesis what `split` does to the goal; you met it in {{lesson 09-04}}, and `rw … at h` works the same way ({{lesson 07-03}}). In the first case of the goal:

:::state 09-recursion-and-specs/examples/InsertSorted@c7 after

The first case has `x ≤ z` twice, and `ih : Sorted (x :: z :: rest)`: exactly the last premise of `Sorted.cons y x (z :: rest)`. Its other premise, `y ≤ x`, comes from `¬x ≤ y` by `omega`. The second case holds both `x ≤ z` and `¬x ≤ z`, which cannot both be true, and `omega` closes it from those two hypotheses alone. The goal's other case is the mirror image.

:::figure I905 caption="What you're looking at: top, the second element after y is x or z, both at least y. Bottom, the goal's split against ih's split: a rule closes the cases where the tests agree; the others cannot happen." misread="splitting the goal also splits the induction hypothesis"

:::fold Write something before opening: the impossible pairings never happen. Why must the proof still close them?
Because nothing has shown it yet. `split at ih` makes one goal for each answer of the test, and a goal whose hypotheses contradict each other is still a goal: a claim that needs a proof. Two hypotheses that cannot both hold prove any claim, and `omega` finds the contradiction in `x ≤ z` and `¬x ≤ z`.
:::

### From `insert` to the whole sort

With `insert_sorted` done, the sort follows by induction on the list, because `insertionSort` recurses on the list:

```lean
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  induction xs -- @at t1
  next => exact Sorted.nil -- @at t2
  next x xs ih => exact insert_sorted x (insertionSort xs) ih -- @at t3
```

The empty list sorts to `[]`. For `x :: xs`, the sort is `insert x (insertionSort xs)`, `ih` says the inner sort is sorted, and `insert_sorted` does the rest. All the work was in the lemma.

:::familiar code
If you program, this split of labour is usual: a helper with a contract (sorted in, sorted out), and a driver that only calls it. The proof has the same shape. The driver's proof is short because the helper's contract is strong enough.
:::

### Same shape, two worlds

The examples below go by rule induction too, and in each case they rebuild the result with the same rule that built the input. They write the cases as `induction h with | nil => … | single x => … | cons … => …`. `case`, `next` and `with |` are three ways to name the cases of the same induction; `with |` lists them by rule name, all at once.

:::two-handed code name="capped readings keep order"
A sensor reports readings in order, and a display caps each one at a maximum `b`. From `examples/ClampSorted.lean`:

```lean
/-- Cap one reading at `b`. -/
def clamp (b x : Nat) : Nat := if x ≤ b then x else b

/-- Cap every reading at `b`. -/
def clampAll (b : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => clamp b x :: clampAll b xs
```

`clampAll 50 [12, 40, 55, 90]` is {{fact 09-recursion-and-specs/examples/ClampSorted#run eval}}. Does capping keep a sorted list sorted? The case `cons` needs `clamp b x ≤ clamp b y` from `x ≤ y`, a fact with two `if`s on different tests, so it gets a lemma of its own with two `split`s (`clamp_le` in the file). The induction is then one line per rule:

```lean
theorem clampAll_sorted (b : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (clampAll b xs) := by
  induction h with -- @at a1
  | nil => exact Sorted.nil -- @at a2
  | single x => exact Sorted.single (clamp b x) -- @at a3
  | cons x y rest hxy hs ih => exact Sorted.cons (clamp b x) (clamp b y) (clampAll b rest) (clamp_le b x y hxy) ih -- @at a4
```
:::

:::two-handed math name="doubling keeps order"
Multiply every element of a sorted list by `2`. The result is sorted, because `x ≤ y` gives `2 * x ≤ 2 * y`. From `examples/DoubleSorted.lean`:

```lean
theorem double_sorted (xs : List Nat) (h : Sorted xs) : Sorted (double xs) := by
  induction h with -- @at d1
  | nil => exact Sorted.nil -- @at d2
  | single x => exact Sorted.single (2 * x) -- @at d3
  | cons x y rest hxy hs ih => exact Sorted.cons (2 * x) (2 * y) (double rest) (by omega) ih -- @at d4
```

Each case is rebuilt by the same rule, applied to the doubled values; `omega` turns `hxy : x ≤ y` into `2 * x ≤ 2 * y`. The same shape of proof works for any map that keeps `≤`; only the reason for the inequality in the case `cons` changes. A map that reverses `≤` breaks exactly that case.
:::

### Half a specification

{{lesson 09-02}} named both halves: `Sorted ys` and `ys ~ xs`, where `~` is read "is a permutation of". `insertionSort_sorted` proves the first half only. `badSort`, which returns `[]`, meets that half too. So does the claim "the sort is verified" hold now? No: what is proved is that the output is in order, not that it holds the input's elements (figure I62 in {{lesson 09-02}}: one promise without the other lets a lazy function through).

The other half uses lemmas about `~` that the course has not introduced yet. Here it is, to read only:

:::preview
From `demos/InsertPermPreview.lean`. `Perm.swap x y ys` is the rule that exchanges the first two elements; it moves `x` back past `y`.

```lean
theorem insert_perm (x : Nat) (xs : List Nat) : insert x xs ~ x :: xs := by
  induction xs with
  | nil => exact Perm.refl _
  | cons y ys ih =>
    unfold insert
    split
    · exact Perm.refl _
    · exact (Perm.cons y ih).trans (Perm.swap x y ys)

theorem insertionSort_perm (xs : List Nat) : insertionSort xs ~ xs := by
  induction xs with
  | nil => exact Perm.nil
  | cons x xs ih => exact (insert_perm x (insertionSort xs)).trans (Perm.cons x ih)
```

You prove the permutation half yourself in {{lesson 10-05}}.
:::

:::not-proved
`insertionSort_sorted` says the output is in order. It does not say the output holds the input's elements: `badSort` meets the same statement, and the permutation half is open until {{lesson 10-05}}. `Sorted`, `insert` and `insertionSort` are this file's own definitions on `Nat` with its `≤`; nothing here covers other element types, other orders, or the library's sorts. Nothing is said about running time. The axioms of the file are {{fact 09-recursion-and-specs/examples/InsertSorted axioms}}. The kernel is the trusted base.
:::

:::from-code
`Sorted` is the loop invariant of insertion sort. Written as a loop, the sort keeps a sorted part and inserts one more element at each step; the invariant is "that part is sorted". `insert_sorted` is the proof that one step keeps the invariant, and `insertionSort_sorted` is the induction over the loop. What a test suite samples, the invariant states for every input.
:::

:::from-math
This is rule induction on the inductively defined set of sorted lists: a property that holds for `[]` and every `[x]`, and passes from `y :: rest` to `x :: y :: rest` whenever `x ≤ y`, holds for every sorted list. Here the property is "inserting `x` keeps it sorted". The case analysis on `x ≤ y` and `x ≤ z` is the order-theoretic content; the rest is bookkeeping that Lean checks for you.
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/InsertSorted.lean` and put the cursor at the end of line {{fact 09-recursion-and-specs/examples/InsertSorted#c10 line}}, the second `split at ih` in the case `cons`. Before you look, say which two cases it makes, and which of them `omega` will close. Then compare:

:::state 09-recursion-and-specs/examples/InsertSorted@c10 after

Now open `chapters/09-recursion-and-specs/demos/InsertIfLeft.lean`, the same proof with both `split at ih` lines left out, and put the cursor on its first `exact` in the case `cons`.

:::fold Write something before opening: what will Lean say there?
`./prove check` prints:

{{output 09-recursion-and-specs/demos/InsertIfLeft}}

`ih` still holds its `if`, and `Sorted.cons` wants a list with a known second element: the read-the-error block on `ih` reads this message line by line.
:::

Run this lesson's checks from the repository root:

```sh
./prove check 09-05
```

Each exercise reports "starter state" until you fill its GAPs. The worked example itself checks clean:

:::expected 09-recursion-and-specs/examples/InsertSorted

## PRACTICE

The Warm-up gives you `insert_sorted` with the case `cons` done; you finish the cases `nil` and `single`. The Core changes the statement and keeps a complete model in the file: in the code variant, a sort that inserts into an accumulator, which needs `generalizing` ({{lesson 08-04}}); in the math variant, two maps in place of doubling, `x ↦ x - c` and `x ↦ 10 - x` (`↦` is read "maps to"), of which only one keeps order, so only one statement fits the model's proof. The read-the-state item asks what `ih` holds where `demos/InsertIfLeft.lean` fails, then has you prove the hard step of `insert_sorted` on its own.

- Warm-up `09-05-ex1` in the browser: {{live 09-recursion-and-specs/exercises/05-ex1-the-first-two-rules/InsertEasy}}
- Core `09-05-ex2` in the browser: {{live 09-recursion-and-specs/exercises/05-ex2-insert-them-all/InsertAll}}
- Core `09-05-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/05-ex2m-which-map-keeps-order/MapOrder}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-05, about the Core exercise you did (`09-05-ex2` or `09-05-ex2m`).

Compare your answers with "09-05 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-05-a
q: How many cases does `induction h` give when `h : Sorted xs`, and why?
a: Three, one per rule of `Sorted` (`nil`, `single`, `cons`): induction on a proof asks which rule built it. Only the case `cons` has an induction hypothesis, because only that rule has a premise that is itself a proof of `Sorted`.
```

```card
id: 09-05-b
q: After `split` on the goal, why does `ih` still contain the `if`, and what do you do?
a: `split` changes the goal only; hypotheses keep their `if`. Write `split at ih` in each case of the goal, use `ih` where the two tests agree, and close the cases where they disagree with `omega`.
```
