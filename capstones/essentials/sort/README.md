---
id: capstone-essentials-sort
tier: capstone
minutes: 150
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Option (a): insertion sort, sorted and a permutation

Lesson 12-01 began with a "verified" sort that returns `[]`. Its theorem was true, the kernel checked it, and it said nothing about sorting, because it had only half of the specification. This option finishes the job for insertion sort: both halves, proved for every input, and a proof that neither half can be dropped.

`insert x xs` walks along `xs` and puts `x` in front of the first element that is at least `x`. `insertionSort` inserts each element, from the last to the first, into the sorted rest. `Sorted xs` holds when one of three rules builds it: `nil` (the empty list is sorted), `single x` (a one-element list is sorted) and `cons x y rest` (if `x ≤ y` and `y :: rest` is sorted, then `x :: y :: rest` is sorted). `xs ~ ys` is read "`xs` is a permutation of `ys`": the same elements, as many times each, in any order (lesson 09-02).

File: `capstones/essentials/sort/InsertionSort.lean`

## Part 1: the output is in order

1. **`insert_sorted`.** If `xs` is sorted, so is `insert x xs`. Do the induction on the **proof** `h : Sorted xs`, not on the list (lesson 08-06): `induction h with`, and one case per rule.
   - `nil`: `insert x []` is `[x]`; one rule builds that.
   - `single y`: `insert x [y]` asks whether `x ≤ y`. Ask the same question with `by_cases hxy : x ≤ y`. In each branch, `simp [insert, hxy]` computes `insert` with the answer, and leaves a two-element list to build with `Sorted.cons`. The `≤` it needs is `hxy` in one branch and follows from `¬ x ≤ y` by `omega` in the other.
   - `cons y z rest hyz hs ih`: the list is `y :: z :: rest`, and `ih` says that `insert x (z :: rest)` is sorted. If `x ≤ y`, `x` goes in front and the rest is the list you started from. If not, `insert` keeps `y` in front and inserts `x` into `z :: rest`. To build `Sorted (y :: insert x (z :: rest))` with `Sorted.cons`, you need to know what the head of `insert x (z :: rest)` is. Ask `by_cases hxz : x ≤ z` as well, and simplify `ih` in each branch (`simp [insert, hxz] at ih`) so that it shows that head.

   Do not use `split`. This capstone does not allow it, whatever lesson the course introduces it in, and the grader refuses it here. `by_cases` followed by `simp [insert, h]` does the same work and gives you the case hypothesis by name, for `omega` and `Sorted.cons` to use.
2. **`insert_sorted_witness`.** The line that applies `insert_sorted 2 [1, 3]` is supplied. What is left is its hypothesis: build `Sorted [1, 3]` from the rules, one rule per list cell.
3. **`insertionSort_sorted`.** Induction on the list. In the step, the induction hypothesis says that the sorted rest is sorted, and `insert_sorted` does the rest.

## Part 2: the output holds the same elements

Four facts about permutations do the work in this part. Lesson 10-05 lists them in a fold for its Stretch; here they are again, so you need them from nowhere else. The file has `open List`, so `Perm.swap` means `List.Perm.swap`. Run `#check` on each in a scratch file before you use it, to see its exact form.

| Fact | Arguments | What it states |
|---|---|---|
| `List.Perm.refl l` | a list `l` | `l ~ l`: every list is a permutation of itself |
| `List.Perm.cons x h`, also written `h.cons x` | an element `x` and a proof `h : l₁ ~ l₂` | `x :: l₁ ~ x :: l₂`: put the same element in front of both sides |
| `List.Perm.trans h₁ h₂`, also written `h₁.trans h₂` | proofs `h₁ : l₁ ~ l₂` and `h₂ : l₂ ~ l₃` | `l₁ ~ l₃`: chain two permutations |
| `List.Perm.swap x y l` | two elements and a list | `y :: x :: l ~ x :: y :: l`: swap the first two elements; note that the left side starts with `y` |

4. **`insert_perm`.** `insert x xs ~ x :: xs`. Induction on `xs`, and in the step, `by_cases h : x ≤ y` with `simp [insert, h]` as before. In one branch nothing is left. In the other, the goal is `y :: insert x ys ~ x :: y :: ys`. Build it in two moves: from the induction hypothesis, put `y` in front of both sides (`List.Perm.cons`), then swap the first two elements (`List.Perm.swap`), and chain the two with `List.Perm.trans`.
5. **`insertionSort_perm`.** Induction on the list, chaining `insert_perm` with the induction hypothesis.

## Part 3: why the specification needs both halves

6. **`emptySort_sorted`** and **`keepSort_perm`.** Each wrong sort passes one half. These are one-line proofs once you see what each wrong sort computes.
7. **`emptySort_killed`** and **`keepSort_killed`.** Each wrong sort fails the other half. A statement of the form `¬ ∀ xs, P xs` is proved by assuming `∀ xs, P xs` (`intro h`), applying `h` to one input where `P` fails (`have h1 := h [your input]`), and deriving `False` from `h1`.
   - For `emptySort`, choose a list with one element: `intro h`, then `have h1 := h [0]`, then `simp [emptySort] at h1`. `simp` knows that the empty list is not a permutation of a list with an element, so it turns `h1` into `False` and closes the goal.
   - For `keepSort`, choose a list that is out of order: `intro h`, then `have h1 := h [2, 1]`. Now `h1` is a proof of `Sorted (keepSort [2, 1])`, which is `Sorted [2, 1]`. Such a proof could only come from the rule `cons`, and that rule needs `2 ≤ 1`. `cases h1` asks which rule built it. Only the `cons` case is left, with `2 ≤ 1` among its hypotheses, and `omega` finishes: it refutes that hypothesis.
8. Run `./prove axioms capstones/essentials/sort/InsertionSort.lean`. Every theorem should list only standard axioms, and none `sorryAx`. Then run `./prove check capstones/essentials/sort`, which grades this file alone with every check of the capstone's grader: the statement lock, the axioms, the witness, the hidden checks and the tactic policy.

## Then write it up

Fill in `templates/STATEMENTS.md` for every theorem of this file, `templates/CONTRACT.lean` (the option (a) section), `templates/DECISIONS.md` and `templates/MEMO.md`, then do the audit part (`capstones/essentials/audit/README.md`).

Done when: `./prove check capstones/essentials/sort` prints "goal met: pass" for `InsertionSort.lean`, and then `./prove check --capstone essentials`, which grades this option and the audit part together, ends with "capstone-essentials: passed" (capstone README, "Checking your work").
