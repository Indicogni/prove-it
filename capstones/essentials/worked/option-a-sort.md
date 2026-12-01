<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example, option (a): insertion sort, sorted and a permutation

This is a complete capstone for option (a), written the way a learner would write it: first the reading of the task, then the proofs in the order they were found, then the four documents. If you chose option (b), read all of it before you start. If you chose option (a), this is hint 4.

The reference file is `solutions/capstones/essentials/sort/InsertionSort.lean`. Every Lean block below is copied from it.

## 1. Reading the task

The specification of a sort has two halves (lesson 09-02): the output is in order, and it holds the same elements as the input. The file asks for both halves, for every input, plus four statements about two wrong sorts. Before proving anything, it pays to say why those four are there.

`emptySort` always answers `[]`. Its output is always in order, so a specification that only said "in order" would accept it: that is the sort from lesson 12-01. `keepSort` hands its input back unchanged. Its output always holds the same elements, so a specification that only said "same elements" would accept it. Each wrong sort passes one half and fails the other. Proving all four turns "the specification needs both halves" from an opinion into two theorems.

## 2. Part 1: the output is in order

**`insert_sorted` first, because everything else uses it.** The hypothesis `h : Sorted xs` was built by one of three rules, so induction on `h` gives one case per rule (lesson 08-06). Induction on the list `xs` would also work, but then each case has to take `h` apart by hand; on the proof, the rules arrive already separated.

The first attempt of the `single y` case was `simp [insert]`, with no case hypothesis. It left an `if` in the goal: `simp` does not know whether `x ≤ y`. The fix is to ask that question first and hand the answer to `simp`:

```lean src=solutions/capstones/essentials/sort/InsertionSort.lean
  | single y =>
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      exact Sorted.cons x y [] hxy (Sorted.single y)
    · simp [insert, hxy]
      exact Sorted.cons y x [] (by omega) (Sorted.single x)
```

In the second branch the list is `[y, x]`, and `Sorted.cons` needs `y ≤ x`. The context has `hxy : ¬ x ≤ y`, and `omega` turns that into `y ≤ x`.

The `cons` case is the one that takes thought. The list is `y :: z :: rest`, and the induction hypothesis `ih` says that `insert x (z :: rest)` is sorted. If `x ≤ y`, `x` goes in front of everything, and the old list is the tail. If not, `insert` keeps `y` in front and inserts `x` further on, so the goal is `Sorted (y :: insert x (z :: rest))`. To use `Sorted.cons` on it, you need the head of `insert x (z :: rest)`, and that depends on a second question, whether `x ≤ z`:

```lean src=solutions/capstones/essentials/sort/InsertionSort.lean
    · by_cases hxz : x ≤ z
      · simp [insert, hxy, hxz]
        simp [insert, hxz] at ih
        exact Sorted.cons y x (z :: rest) (by omega) ih
      · simp [insert, hxy, hxz]
        simp [insert, hxz] at ih
        exact Sorted.cons y z (insert x rest) hyz ih
```

`simp [insert, hxz] at ih` rewrites the induction hypothesis with the same answer, so that it states the sorted list with its head visible. In the first branch the head is `x`, and `y ≤ x` comes from `hxy` by `omega`; in the second it is `z`, and `y ≤ z` is `hyz`, one of the hypotheses the rule `cons` came with.

Why not `split`? It takes an `if` apart too, and it would work here, but this capstone does not allow it, whatever lesson the course introduces it in, and the grader refuses it. `by_cases` plus `simp` with the case hypothesis does the same job and leaves a named hypothesis, `hxy`, that `omega` and `Sorted.cons` then use: the point of this part.

**The witness.** `insert_sorted` has a hypothesis, so it needs a witness: values that make the hypothesis true (lesson 12-02). The file supplies `apply insert_sorted 2 [1, 3]`; what is left is `Sorted [1, 3]`, built by two rules:

```lean src=solutions/capstones/essentials/sort/InsertionSort.lean
  exact Sorted.cons 1 3 [] (by decide) (Sorted.single 3)
```

**`insertionSort_sorted`** is then a two-line induction on the list: the empty list by `Sorted.nil`, and the step by `insert_sorted` applied to the induction hypothesis.

## 3. Part 2: the output holds the same elements

`insert_perm` says `insert x xs ~ x :: xs`. In the branch where `x ≤ y`, `simp [insert, h]` closes the goal: both sides are the same list. In the other branch the goal is `y :: insert x ys ~ x :: y :: ys`. Two moves build it. The induction hypothesis gives `insert x ys ~ x :: ys`; putting `y` in front of both sides gives `y :: insert x ys ~ y :: x :: ys` (`ih.cons y`). Then swapping the first two elements of the right side gives `y :: x :: ys ~ x :: y :: ys` (`Perm.swap x y ys`). `.trans` chains the two:

```lean src=solutions/capstones/essentials/sort/InsertionSort.lean
    · simp [insert, h]
      exact (ih.cons y).trans (Perm.swap x y ys)
```

The argument order of `Perm.swap` was checked with `#check List.Perm.swap` before writing the line: it states `y :: x :: l ~ x :: y :: l` for arguments `x y l`, which is the direction needed here. The four permutation facts are in the table of `sort/README.md`.

## 4. Part 3: both halves are needed

The two "passes one half" theorems are one line each: `Sorted.nil` for `emptySort`, and `Perm.refl xs` for `keepSort`. The kills take an input each:

```lean src=solutions/capstones/essentials/sort/InsertionSort.lean
theorem keepSort_killed : ¬ ∀ xs, Sorted (keepSort xs) := by
  -- >>> GAP g9 (capstone): pick one input that is out of order, and ask which rule built its proof
  intro h
  have h1 := h [2, 1]
  cases h1 with
  | cons _ _ _ hle _ => omega
  -- <<< GAP g9
```

`cases h1` asks which rule built `Sorted [2, 1]`. Only `cons` fits a two-element list, and it comes with `2 ≤ 1`, which `omega` refutes. For `emptySort`, `h [1]` says that `[]` is a permutation of `[1]`, and `simp [emptySort] at h1` finds that false.

`./prove axioms` on the finished file lists only standard axioms for every theorem.

## 5. The documents

### STATEMENTS.md (all nine blocks)

### `insertionSort_sorted`

- **In English:** for every list of natural numbers, insertion sort returns a list in non-decreasing order.
- **In Lean:** `theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs)`
- **Wrong version it rejects, or witness:** `keepSort`, which returns its input unchanged; `keepSort_killed` proves the property false for it at `[2, 1]`.
- **Why that wrong version is plausible:** a sort that forgets to recurse, or a loop that exits at once, returns its input. Every test on already-sorted data passes.

### `insertionSort_perm`

- **In English:** for every list of natural numbers, insertion sort returns a rearrangement of it: the same elements, each as many times as in the input.
- **In Lean:** `theorem insertionSort_perm (xs : List Nat) : insertionSort xs ~ xs`
- **Wrong version it rejects, or witness:** `emptySort`, which always returns `[]`; `emptySort_killed` proves the property false for it at `[1]`.
- **Why that wrong version is plausible:** a sort that loses elements passes "in order" every time; the always-empty sort is the extreme case, and lesson 12-01 shows how far it gets.

### `insert_sorted`

- **In English:** for every number `x` and every sorted list `xs`, inserting `x` into `xs` gives a sorted list.
- **In Lean:** `theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs)`
- **Wrong version it rejects, or witness:** witness `insert_sorted_witness`: `x = 2`, `xs = [1, 3]`, and `[1, 3]` is sorted.
- **Why the witness matters:** with a mistake in the definition of `Sorted`, for example without the rule `single`, no non-empty list would be sorted, and `insert_sorted` would be a theorem about the empty list alone. The witness shows that the hypothesis holds for a real list.

### `insert_sorted_witness`

- **In English:** inserting 2 into the sorted list `[1, 3]` gives a sorted list, and `insert_sorted` proves it.
- **In Lean:** `theorem insert_sorted_witness : Sorted (insert 2 [1, 3])`, whose proof applies `insert_sorted 2 [1, 3]`
- **Wrong version it rejects, or witness:** this theorem is the witness: `Sorted [1, 3]`, built by the rules `cons` and `single`.
- **Why it is here:** a proof of `Sorted [1, 2, 3]` by computing would say nothing about the lemma. Applying the lemma shows that its hypothesis holds for a real list.

### `insert_perm`

- **In English:** for every number `x` and every list `xs`, inserting `x` into `xs` gives a rearrangement of `x` followed by `xs`.
- **In Lean:** `theorem insert_perm (x : Nat) (xs : List Nat) : insert x xs ~ x :: xs`
- **Wrong version it rejects, or witness:** an `insert` that drops `x` when it meets an equal element, or one that drops the rest of the list after placing `x`; on `x = 1`, `xs = [1]`, the first returns `[1]`, not a rearrangement of `[1, 1]`. The file has no theorem for this wrong `insert`: it is named here, not killed.
- **Why that wrong version is plausible:** "insert into a set" and "insert into a list" are often confused, and a set keeps one copy of each element.

### `emptySort_sorted`

- **In English:** for every list, the always-empty sort returns a list in order.
- **In Lean:** `theorem emptySort_sorted (xs : List Nat) : Sorted (emptySort xs)`
- **Wrong version it rejects, or witness:** it rejects nothing, by design: it shows that the "in order" half alone accepts a wrong sort. The kill it is paired with is `emptySort_killed`.
- **Why it is here:** it turns "in order is not enough" into a theorem.

### `emptySort_killed`

- **In English:** it is not true that the always-empty sort returns a rearrangement of every input.
- **In Lean:** `theorem emptySort_killed : ¬ ∀ xs, emptySort xs ~ xs`
- **Wrong version it rejects, or witness:** this theorem is the kill of `emptySort` by the permutation half.
- **Why it is here:** together with `emptySort_sorted` it shows that the permutation half is needed.

### `keepSort_perm`

- **In English:** for every list, the do-nothing sort returns a rearrangement of its input.
- **In Lean:** `theorem keepSort_perm (xs : List Nat) : keepSort xs ~ xs`
- **Wrong version it rejects, or witness:** it rejects nothing, by design: it shows that the "same elements" half alone accepts a wrong sort. The kill it is paired with is `keepSort_killed`.
- **Why it is here:** it turns "same elements is not enough" into a theorem.

### `keepSort_killed`

- **In English:** it is not true that the do-nothing sort returns a list in order for every input.
- **In Lean:** `theorem keepSort_killed : ¬ ∀ xs, Sorted (keepSort xs)`
- **Wrong version it rejects, or witness:** this theorem is the kill of `keepSort` by the sortedness half, at `[2, 1]`.
- **Why it is here:** together with `keepSort_perm` it shows that the sortedness half is needed.

### CONTRACT.lean

The option (a) section of the template, unchanged: `Sorted`, `sort` with `sorry` as its body, and `sort_sorted` and `sort_perm`. Nothing else is needed: a list that is sorted and a permutation of `xs` is unique, so the two theorems pin down the output of `sort` exactly, for every input. They say nothing about how `sort` computes it.

### DECISIONS.md

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| The elements are `Nat` | the order `≤` on `Nat` is total and decidable, so `insert` can ask `x ≤ y` | a general type with an order: the same proofs, with the order's laws as hypotheses |
| `Sorted` is three rules | each rule is one case of an induction, and `cases` can ask which rule built a proof | `List.Pairwise (· ≤ ·)`, which says every earlier element is at most every later one; equivalent for a transitive order, and the core library has more lemmas about it |
| "Same elements" is `List.Perm` | it counts repeated elements | "same length": `[1, 1]` and `[1, 2]` pass. "Every element of one is in the other": `[1, 1, 2]` and `[1, 2, 2]` pass. Both admit a sort that changes repeated elements |
| `insert` puts `x` before the first element at least `x` | it is the textbook definition, and the one chapters 09 and 10 use | "before the first element greater than `x`": also correct; it changes where `x` goes among elements equal to it, which for `Nat` nobody can observe |

Edge cases:

| Input | What the statements say there | Meant? |
|---|---|---|
| `[]` | `insertionSort [] = []` is sorted and a permutation of `[]` | yes |
| `[x]` | sorted by the rule `single`; a permutation of itself | yes |
| `[3, 1, 3, 2]`, repeated elements | the output keeps both 3s: `List.Perm` counts them | yes; a "same members" specification would not have said so |

**Not proved.**

- How fast `insertionSort` runs. It takes time proportional to the square of the length in the worst case; nothing here says so, or bounds it.
- Stability: whether equal elements keep their input order. For `Nat` it cannot be observed, because equal numbers are identical; for records sorted by one field it would matter, and it would need its own statement.
- That a compiled program behaves like the Lean definition. The kernel checked the definitions; running them trusts the compiler.
- Anything about other element types or other orders.

### MEMO.md

**What I proved.** For every list of natural numbers, `insertionSort` returns a sorted list that is a permutation of the input; each half alone admits a wrong sort, and the other half kills it. Evidence: `./prove check --capstone essentials` (once available), and `./prove axioms capstones/essentials/sort/InsertionSort.lean`, which lists only standard axioms.

**The evidence table, for this option.**

| Method | What it covers here | What it leaves |
|---|---|---|
| `#guard insertionSort [5, 2, 8, 1, 9, 3] == …` | that one input | every other input |
| `decide` | the closed fact `1 ≤ 3` in the witness | nothing for that fact |
| `native_decide` (not used) | would have checked the same closed fact by running compiled code | it adds an axiom that records trust in the compiler, and graded work refuses it; `decide` was enough here |
| `omega` | each comparison step, such as `¬ x ≤ y` giving `y ≤ x` | nothing for those steps |
| the kernel-checked theorems | both halves of the specification, for every list of `Nat` | whether the specification is what a user of a sort needs; speed; compiled code |
| the kills | that the specification rejects the always-empty and the do-nothing sort | wrong sorts nobody wrote down |

**The audit (format only).** The capstone's audit part is the same for every learner, so this example shows the format on the divisibility pull request of lesson 12-06 (`three_dvd_sub` in `chapters/12-honest-statements/examples/AuditSteps.lean`).

- Verdict: accept. Evidence: `./prove axioms chapters/12-honest-statements/examples/AuditSteps.lean`, the line for `three_dvd_sub`: standard axioms only.
- Tag: `correct`.
- Statement: yes, the agreed claim for every `a` and `b`. Strength: yes, part of question 1. Hypotheses: yes, witness `a = 9`, `b = 3` (`three_dvd_sub_witness`). Junk: yes; at `3 - 9` the statement says 3 divides 0, which is harmless. Axioms: yes. Constructs: yes.

**The hand-off, for my own contract.** An agent given my `CONTRACT.lean` must return the sorted permutation, because the two statements determine it. It could still return a sort that takes far too long, or one whose compiled code differs from its Lean definition; the contract cannot catch either. What I would tighten: nothing in the statements for correctness; a cost bound would need a model of cost, which the Essentials path does not build.

**What I learned from Lean.** I was stuck in the `cons` case of `insert_sorted`: after `simp [insert, hxy]` the goal was about `y :: insert x (z :: rest)`, and `Sorted.cons` needed the head of `insert x (z :: rest)`, which the goal did not show. Asking `x ≤ z` and rewriting `ih` with the answer made the head visible. Library facts: `List.Perm.cons`, `.trans`, `.swap` and `.refl`, from the table in `sort/README.md` (lesson 10-05 lists them in a fold), each checked with `#check` before use.

## 6. Scoring this example against the rubric

No cap applies: the file passes, the one theorem with a hypothesis has a witness, every block's last line names a kill, a wrong version or a witness, and the memo's verdict has a command. Scores: `reading-goals` 3 (the stuck step, the goal, the fix); `intent` 3 (each English line matches its Lean word for word); `evidence` 3 (the table is specific to the option, and the verdict names a command and the line that decides it); `adversarial-inputs` 2 (the empty list, one element and repeated elements are covered, but very long lists and what compiled code does with them are only listed under "Not proved"); `abstraction` 3; `acceptance` 3; `search` 2 (each fact is named and checked, but there is no note on why no other fact was needed). Total 19.

These scores cover the option and its documents. The example does not audit the agent's package, so the audit's share of `evidence` and `acceptance` (the verdict line on the package, a wrong `toClock`) is scored on your own audit, against the rubric row.
