---
id: 12-01
title: A proof is only as good as its statement
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [List.Pairwise, List.count]
requires: []
lens: both
lab: mutation-arena
lab_model: 12-honest-statements/SortSieve
figures: [I3, I1201, I1202]
recall: [00-04-a, 05-05-a, 03-03-a]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 00-04}}: what you look for before you say "Lean accepted it", and what is still your job afterwards. From {{lesson 05-05}}: a theorem whose hypotheses can never hold builds, and says nothing. From {{lesson 03-03}}: what a `sorry` warning tells you and what it does not. The first card is this lesson's subject: the part of the job that stays yours.

## COMMIT

If you did {{lesson 09-02}}, predict anyway; the link to its `Sorted` and `~` comes after the reveal. If you skipped {{lesson 09-02}}, this lesson starts from zero.

This lesson introduces no new tactic. It is about what a green check means. A teammate writes what "sorted" means, writes a sort, and proves that its output is always sorted. Here is the file, from the chapter's opening page:

```lean
/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- The teammate's sort. -/
def mySort (_xs : List Nat) : List Nat := []

theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by
  simp [mySort, Sorted]
```

`[]` is the empty list, and the underscore in `_xs` marks an argument the body does not use. Read the definitions before you answer.

```commit
id: a
kind: choice
prompt: Lean checks this file with no error and no warning. What does `mySort_sorted` establish about `mySort`?
choice: x | `mySort` sorts every list: the kernel checked the proof. | misc=M1
choice: y | Only that what `mySort` returns is in order; nothing about which values it returns. | correct
choice: z | It is a full specification: every list `mySort` returns is a right answer. | misc=M71
choice: w | `mySort` returns its input in order, so its output keeps the input's values. | misc=sorted-is-spec
feedback: x | The kernel did check the proof, and the proof is correct. What it checked is the statement `Sorted (mySort xs)`, and that statement is about order only. Read the body of `mySort`: it never looks at `xs`.
feedback: y | Right. The statement talks about the output's order and never mentions the input. The lesson shows how to read a statement for what it rules out.
feedback: z | "Every list it returns is in order" is a promise about outputs that exist. A function that always returns the empty list keeps that promise without sorting anything. A full specification must also say which output should come out.
feedback: w | That is what a sort should do, and it is not what the statement says. `Sorted` takes one list, the output, and asks only whether it is in order. Nothing in the statement compares the output with the input.
```

Three more wrong sorts, each on the input `[3, 1, 2, 1]`. `zeroSort` returns one zero per element: {{fact 12-honest-statements/demos/SortSieve#zeroOut eval}}. `dedupSort` sorts and drops repeated values: {{fact 12-honest-statements/demos/SortSieve#dedupOut eval}}. `padSort` does what `dedupSort` does, then repeats its last value until the output is as long as the input: {{fact 12-honest-statements/demos/SortSieve#padOut eval}}.

```commit
id: b
kind: choice
prompt: You strengthen the statement to "sorted, as long as the input, and every value of the input appears in the output". Which of these wrong sorts does it still accept on `[3, 1, 2, 1]`?
choice: x | `mySort`, the always-empty sort. | misc=more-clauses-accept-more
choice: y | `dedupSort`, which sorts and drops repeats. | misc=sorted-is-spec
choice: z | `padSort`, which drops repeats and pads with its last value. | correct
choice: w | None of them: with the length fixed, membership leaves no room for a wrong output. | misc=membership-is-counting
feedback: x | A new clause is one more condition to meet, so the statement can only accept fewer sorts. The empty list has length 0 and the input has 4 elements, so the length clause rejects `mySort`.
feedback: y | Its output feels right: sorted, with the input's values. It has three elements, though, and the input has four, so the length clause rejects it.
feedback: z | Right. Its output is sorted, has four elements, and contains 3, 1 and 2. The statement asks whether each value appears, not how often.
feedback: w | Membership asks whether a value appears at least once. `padSort`'s output contains 1, 2 and 3 and has four places, so it passes while holding 1 once and 3 twice.
```

## LAB

:::lab mutation-arena model=12-honest-statements/SortSieve caption="What you're looking at: four statements about a sort and the wrong sorts they are tested on; pick a statement, predict which wrong sorts it rejects on the sample inputs, then see what Lean decided when the course was built."
Each wrong sort is a **mutant**: a copy of a function with one small, realistic change. Here the function is an honest insertion sort, and each mutant replaces its body; the hand-written ones are this lesson's wrong sorts, and the engine adds systematic ones, each a one-line change. A statement **rejects** a mutant on a sample when Lean finds it false for that mutant at one of the sample inputs. A mutant that no input tried rejects is a **survivor**: the statement held on every sample, which does not show that it holds on every input. Pick a statement, tick each mutant you think it rejects, then see what Lean decided. Start with the first statement and work down; the last, `sortsTo`, is the statement the reasoning builds up to.
:::

:::reveal a
Only that what `mySort` returns is in order. On the running input, `mySort [3, 1, 2, 1]` returns {{fact 12-honest-statements/demos/EmptySortHook#emptyOut eval}}, and the file still passes every check `./prove check` runs on it. Here is that output.
:::

:::expected 12-honest-statements/demos/EmptySortHook

:::reveal b
`padSort`. {{fact 12-honest-statements/demos/SortSieve#padOut eval}} is sorted, has four elements, and contains every value of the input, yet it holds 1 once where the input holds it twice. `zeroSort` fails the new clause, since 3 is not among its zeros. In the arena, the third statement, `sortedLengthMembers`, accepts `padSort`. To reject it, the statement must count: how often does each value occur in the output, compared with the input?
:::

:::misconception M1 src=chapters/12-honest-statements/demos/EmptySortHook.lean
Lean accepted the file, and the theorem is true. Neither fact makes `mySort` a sort. The kernel checks that the proof proves the statement written; whether the statement is the one you meant is a separate check, and it is yours.
:::

## REASON

If you picked "the kernel checked the proof", you trusted the right tool for the wrong question. Lean answered exactly one question: does this proof prove `Sorted (mySort xs)`? It does. It was never asked whether `mySort` sorts. If you picked "keeps the input's values", or "membership leaves no room", read the statement for what it checks, not for what a sort should do.

:::built-but 12-honest-statements/demos/EmptySortHook prompt="The file built green with no warning. Is mySort a verified sort?"
No. It is verified to satisfy `Sorted (mySort xs)`, and the empty list satisfies that for every input. A "verified" claim is only as wide as its statement, so the first thing to read in any proof is the line after `theorem`.
:::

### What "sorted" says

`Sorted` is built from a library definition. Here is its `#check` card:

```lean
/-- info: List.Pairwise.{u} {α : Type u} (R : α → α → Prop) : List α → Prop -/
#guard_msgs in
#check List.Pairwise
```

It takes a relation `R` between two elements and returns a statement about a list. {{name List.Pairwise}} `R l` is read "every element of `l` is related by `R` to every element after it". `(· ≤ ·)` is the cdot notation from 01-03, a piece of **sugar**: a shorter way to write the same term, here `fun a b => a ≤ b`. So `ys.Pairwise (· ≤ ·)` is read "every element of `ys` is at most every element after it". For `≤`, checking only neighbours would give the same answer, because `≤` chains along a list; `Pairwise` states the claim for every pair directly, so no argument about chaining is needed.

If you did {{lesson 09-02}}, you met this problem there: a sort that returns `[]` satisfies "the output is sorted", and the fix is a statement that also ties the output to the input. This chapter states the same idea in a form Lean can evaluate on concrete lists. "Sorted" is written with {{name List.Pairwise}}, not with 09-02's three rules, and "the same values" is written with counts, "each value occurs as often in the output as in the input", not with the permutation `~`. Both forms are decidable, so `decide` can check them on a list and the course's tools can test them against wrong sorts. They say the same thing: the core theorem `List.perm_iff_count` (pinned in `demos/PermCount.lean`) says two lists are permutations of each other exactly when every value has the same count in both.

:::familiar code
If you write tests, the statement plays the role of the assertion. A test named `test_sort` that asserts only `is_sorted(result)` passes for a sort that returns an empty list. The test runner reports green; the assertion was weak.
:::

:::familiar math
A mathematician would call `mySort_sorted` a true lemma with a weak conclusion. Nobody doubts the proof. The question is whether the conclusion is the property you will later use, and "the output is ordered" is not "the output is the input, ordered".
:::

:::figure I1201 caption="What you're looking at: a list as boxes, with an arc from each element to every element after it; one failing arc is enough to make a list unsorted, and the empty list has no arcs at all." misread="the empty list fails “sorted”"

A statement about every pair is true when there are no pairs. The empty list has none, so `Sorted []` holds, and `mySort_sorted` follows. On paper, "every pair of elements is in order" is true of a list with no elements, for the same reason "every user in an empty group is an admin" is true. {{lesson 05-05}} met the same logic for hypotheses.

### The statement card

{{lesson 00-04}} split a theorem into two parts with two auditors: Lean audits the proof, and you audit the statement. Here is the card you fill in for the statement half:

:::figure I3 caption="What you're looking at: a theorem as two parts: the statement, which you check says what you meant, and the proof, which Lean checks against that statement." misread="a checked proof makes the statement right"

| Row | `mySort_sorted` |
|---|---|
| In words | the output of `mySort` is sorted, for every input |
| In Lean | `Sorted (mySort xs)` |
| Rules out | a sort that returns `[2, 1]`; it does not rule out one that returns `[]` |

The third row is the one people skip. To fill it, name a wrong answer and check whether the statement rejects it, as the lab does with mutants. When the statement rejects a mutant, there is an input where it is false for that mutant. A **kill** is that counterexample written as a proof: a proof of `¬ spec mutant`. So every rejection on a sample gives a kill (`./prove mutate` reports it as "killed"), while a survivor may still be killed at an input nobody tried; only a proof of `spec mutant` shows that it cannot be.

How do you find wrong answers to try? Ask how a function could meet the letter of the statement and miss its point. For a sort, five habits cover most cases: return nothing; return a constant; drop something, such as a repeat; add a value that was not there; keep the right values in the wrong order.

### A finer sieve, one clause at a time

Each clause you add is one more condition a sort must meet. Here is the first kill, from `examples/SortStatements.lean`: "every output has the input's length" is false for `mySort`.

```lean
theorem mySort_wrong_length : ¬ ∀ xs : List Nat, (mySort xs).length = xs.length := by
  intro h -- @at s1
  have h1 := h [1] -- @at s2
  contradiction -- @at s3
```

To refute "for every list", assume it (`intro h`) and use it at one list you choose. After `have h1 := h [1]`, the state is:

:::state 12-honest-statements/examples/SortStatements@s2 after

`h1` says that `mySort [1]`, which is `[]`, has the length of `[1]`. Both sides compute to numbers, 0 and 1, so `contradiction` recognises `h1` as false and closes the goal.

:::fold Write something before opening: why does one input settle a statement about every list?
`∀ xs, …` promises something for every list. If the promise fails for `[1]`, it is broken, and no other list can repair it. Proving the statement true needs an argument that covers every list; proving it false needs one list. That is why a kill is usually short, and why choosing the input is the creative step.
:::

The last clause counts. Here is the statement the chapter calls "`ys` is `xs` sorted":

```lean
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x
```

Read it aloud: `ys` is sorted, `ys` is as long as `xs`, and for every `x` in `xs`, `ys` holds `x` as many times as `xs` does. `xs.count x` is "how many times `x` occurs in `xs`", and `∈` is read "is an element of" (typed `\in`). `[3, 1, 2, 1]` holds 1 twice; `padSort`'s output {{fact 12-honest-statements/demos/SortSieve#padOut eval}} holds it once, so the counts clause fails at `x = 1`. On the smaller input `[1, 1, 2]`, `padSort` returns {{fact 12-honest-statements/examples/SortStatements#padSmall eval}}, and the kill is:

```lean
theorem padSort_not_sortsTo : ¬ SortsTo [1, 1, 2] (padSort [1, 1, 2]) := by
  unfold SortsTo Sorted -- @at k1
  decide -- @at k2
```

Why `unfold` first? Here is what happens without it, asked of the honest answer:

:::read-the-error 12-honest-statements/demos/DecideNeedsUnfold
- Lean underlines `decide`, on line {{fact 12-honest-statements/demos/DecideNeedsUnfold first_error_line}}, the line of the tactic that could not start. The statement above it is fine.
- "failed to synthesize `Decidable (SortsTo …)`": `decide` needs a decision procedure for the statement, a `Decidable` instance (03-01). **Instance search** is Lean's lookup of a registered decision procedure, keyed by the outermost name of the statement, and it found none for `SortsTo`.
- The cause: `SortsTo` and `Sorted` are definitions this chapter wrote, and instance search does not look inside them. The rule behind it: a definition whose value is a statement (a `Prop`) hides its decision procedure until you unfold it, while a function that computes a number or a list, such as `mySort` or `averageOf`, is evaluated anyway. Lean has procedures for `∧`, `=` on lists, `∀ x ∈ xs` and {{name List.Pairwise}}, but it has to see them.
- The fix: `unfold SortsTo Sorted`, then `decide`. The goal is then built from pieces Lean can decide. That works when every quantifier is bounded by a concrete list, as in `∀ x ∈ xs, …`. A quantifier over every natural number, `∀ x : Nat, …`, has no decision procedure even after `unfold`, and `decide` fails the same way (`demos/DecideUnboundedForall.lean`).
:::

### Two halves of a spec

`mySort` returns something with the right shape and leaves out what should be there. For a function that may refuse, that failure has names. Here is a withdrawal that refuses when the balance is short, from `demos/SoundnessOnly.lean`, and one that refuses every request:

```lean
/-- Take `amt` from `bal` if there is enough; otherwise refuse with `none`. -/
def tryWithdraw (bal amt : Nat) : Option Nat :=
  if amt ≤ bal then some (bal - amt) else none
```

```lean
/-- Refuse every request. -/
def stonewall (_bal _amt : Nat) : Option Nat := none
```

`Option Nat` is "a number, or nothing": `some 15` or `none` (02-02). A specification of a withdrawal has two halves. The **shape half**, also called **soundness**: whatever it returns is right, "if it returns `some r`, then `r` plus the amount is the old balance". The **content half**, also called **completeness**: it returns what it should, "whenever the amount is at most the balance, it returns `some`". `stonewall` keeps the first and breaks the second:

```lean
theorem stonewall_sound (bal amt r : Nat) (h : stonewall bal amt = some r) :
    r + amt = bal := by
  cases h
```

It never returns `some`, so the hypothesis `h` can never hold, and `cases h` finds no case to prove. `tryWithdraw 20 5` returns {{fact 12-honest-statements/demos/SoundnessOnly#tryOut eval}}; `stonewall 20 5` returns {{fact 12-honest-statements/demos/SoundnessOnly#stonewallOut eval}}; both satisfy the shape half. (In logic, "soundness of a proof system" means something different, that everything it proves is true; {{lesson 12-02}} uses that sense.)

:::figure I1202 caption="What you're looking at: the two halves of a withdrawal's specification, soundness and completeness, and a withdrawal that refuses everything, which passes the first and fails the second." misread="a function that passes the first half is half correct"

:::misconception M71 src=chapters/12-honest-statements/demos/SoundnessOnly.lean
"If it returns `some r`, then `r` is right" is the shape half only. A function that always returns `none` satisfies it, the same way the empty list satisfies "sorted". A specification also needs the content half: when the request is valid, it returns `some`.
:::

### Two statements that say less than they seem

:::two-handed code name="the empty sort"
`mySort_sorted` is true, proved, and accepted by every check. It says the output is ordered. A sort's specification is `SortsTo xs (f xs)`: sorted, as long as the input, and each value as often as in the input. Each clause rejected a mutant the earlier ones let through: the length clause `mySort`, the counts clause `padSort`.
:::

:::two-handed math name="half on the evens"
`half n` is `n / 2`, rounding down. A function is **injective** when different inputs give different outputs: `f a = f b` forces `a = b`. "`half` is injective on the evens" says that for even inputs. From `demos/HalfInjective.lean`:

```lean
theorem half_injOn_evens (a b : Nat) (ha : 2 ∣ a) (hb : 2 ∣ b) (h : half a = half b) :
    a = b := by
  unfold half at h
  omega
```

Drop the evenness hypotheses and it is false: `half 2` is {{fact 12-honest-statements/demos/HalfInjective#halfTwo eval}} and `half 3` is {{fact 12-honest-statements/demos/HalfInjective#halfThree eval}} (`half_not_injective`). The **converse** of "P gives Q" is "Q gives P", and the tempting wrong statement is the converse of injectivity:

```lean
theorem half_congr (a b : Nat) (h : a = b) : half a = half b := by
  rw [h]
```

It is true and useless: `every_function_congr` proves it for every function `f : Nat → Nat`, so it tells you nothing about `half`.
:::

Both statements were true and proved, and both missed what was meant. Proving does not catch that; reading the statement against a wrong answer does.

:::paper
Let `a` and `b` be even, with `a / 2 = b / 2`. Since `a` is even, `a = 2j` for some `j`, and then `a / 2 = j`; in the same way `b = 2k` and `b / 2 = k`. So `j = k`, and `a = 2j = 2k = b`. Evenness is used: for `a = 2` and `b = 3`, the halves agree and the numbers do not.
:::

:::not-proved
`mySort_sorted` says nothing about which values come out, and `stonewall_sound` nothing about whether anything comes out. `padSort_not_sortsTo` and the arena check finitely many inputs by `decide`, so they trust the kernel's evaluation of those inputs and say nothing about other lists. `half_injOn_evens` holds only for even inputs, and it rests on {{fact 12-honest-statements/demos/HalfInjective axioms}}. No theorem here shows that `SortsTo` is the statement you meant; that is a judgement the statement card helps you make.
:::

:::from-code
Property-based testing has the same failure mode. A property such as "the output is sorted" passes for a function that returns `[]`, on every random input the tool tries. The property is the statement; a weak one passes broken code, with or without a proof. A useful habit from mutation testing carries over: run your property against a broken version, and expect it to fail.
:::

:::from-math
A sort is pinned down by a characterization: the output is sorted and is a rearrangement of the input. Only one list has both properties, so the statement determines the output; "sorted" alone does not. The same mismatch appears with injectivity: `a = b → f a = f b` holds for every function, since you may always substitute equals for equals (`every_function_congr`; the library's `congrArg`), so it says nothing about `f`. Injectivity is the converse, `f a = f b → a = b`.
:::

:::deeper
Why does `SortsTo` force a rearrangement, when its counts clause only speaks about values of `xs`? Add up, over the distinct values of `xs`, how often each occurs in `xs`: the total is the length of `xs`. By the counts clause, the same values occur equally often in `ys`, so they fill that many places of `ys`. The length clause says `ys` has exactly that many places, so no room is left for any other value, and every value has the same count in both lists. A shorter statement would do: `∀ x, ys.count x = xs.count x`, over every `x`, already forces the same length and the same values. The chapter writes the sieve form, sorted, then length, then counts over `xs`, so that each clause rejects one mutant the earlier clauses let through. The bridge at the top of this lesson gives the link to 09-02's `~`, `List.perm_iff_count`.
:::

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/SortStatements.lean` and put the cursor at the end of the line `unfold SortsTo Sorted -- @at k1` in `padSort_not_sortsTo`. The Infoview shows:

:::state 12-honest-statements/examples/SortStatements@k1 after

Every piece of the goal is now a list comparison, a length, a `∀ x ∈ …` over a concrete list, or {{name List.Pairwise}} on a concrete list, and `decide` evaluates each of them. Two display forms differ from the source: `ys.count x` shows as `List.count x ys`, and `∀ x ∈ xs, …` shows as `∀ x, x ∈ xs → …`. Then move to `mySort_not_sortsTo` and put the cursor after `unfold SortsTo Sorted at h1`: the hypothesis `h1` is now spelled out, and the next line, `contradiction`, closes the goal.

:::lean src=chapters/12-honest-statements/demos/ContradictionNeedsUnfold.lean
`contradiction` also recognises a false hypothesis by deciding it, and it has the same blind spot as `decide`: given `h1 : SortsTo [1] (mySort [1])` it fails, and after `unfold SortsTo Sorted at h1` it succeeds (`mySort_not_sortsTo` in `examples/SortStatements.lean`).
:::

Check this lesson's exercises from the repository root:

```sh
./prove check 12-01
```

Before you fill any GAP, the warm-up reports its starter state:

:::expected 12-honest-statements/exercises/01-ex1-the-zero-sort/ZeroSort

## PRACTICE

From here, `split` and `simpa` are refused in the checks of 12-01, 12-02, 12-03, 12-05 and 12-06, as in 11-03: split an `if` with `by_cases h : c` and then `simp [f, h]` in each case.

**Warm-up** (`12-01-ex1`, 5 minutes): prove that `zeroSort` passes "sorted and same length" for every list, then kill it with `SortsTo`. Browser version: {{live 12-honest-statements/exercises/01-ex1-the-zero-sort/ZeroSort}}

**Core**, in two lens variants; do either (8 minutes each). In both you write the statement, and locked theorems test it: it must hold for the right objects and be refuted for the wrong ones.

- `12-01-ex2` (code): "each value once, in increasing order", for a report. Browser version: {{live 12-honest-statements/exercises/01-ex2-unique-values/UniqueValues}}
- `12-01-ex2m` (math): "`f` reaches every even number", tested on doubling, quadrupling, shifted, capped and skipping maps. Browser version: {{live 12-honest-statements/exercises/01-ex2m-covers-the-evens/CoversEvens}}

**Off the clock.** `12-01-st` asks you to read the proof state of `examples/ZeroSortStuck.lean`, a teammate's attempt to prove that `zeroSort` sorts every list, and to name the goal that no step could close. The AI item `12-ai1` (in `ai/1-weak-spec/`) is an assistant's sort with a proof that builds; read its statement the way this lesson reads `mySort_sorted`, and give a verdict with evidence.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-01, about the Core exercise you did (`12-01-ex2` or `12-01-ex2m`). For the first prompt, name a wrong answer each clause of your statement rejects.

Compare your answers with "12-01 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## CARDS

```card
id: 12-01-a
q: `Sorted (mySort xs)` is proved for every `xs`. Is `mySort` a sort?
a: No. The empty list is sorted, so a function that always returns `[]` satisfies it. A sort's statement must also say which values come out: as long as the input, each value as often as in the input (`SortsTo`).
```

```card
id: 12-01-b
q: How do you test whether a statement says what you meant?
a: Try it on a mutant, a wrong version of the function. If the statement still holds there, it does not rule that wrong answer out. A kill, a proof of `¬ spec mutant`, shows that it does.
```
