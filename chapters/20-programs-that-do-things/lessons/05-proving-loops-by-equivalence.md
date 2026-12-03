---
id: 20-05
title: Proving loops by equivalence
minutes: 39
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [List.foldl, List.foldl_cons, List.foldl_nil, List.foldl_append, List.range, List.range_succ, List.sum, List.sum_cons, apply_ite, Array.forIn_pure_yield_eq_foldl, Array.foldl_toList, List.exists_mem_of_ne_nil, Array.forIn_toList, List.forIn_cons, List.forIn_nil, Option.or]
requires: []
lens: both
lab: proof-theater
lab_model: 20-programs-that-do-things/examples/CountErrors
figures: [I72, I2051]
recall: [08-04-a, 08-05-b, 20-01-a]
skills: [abstraction, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what to change when an induction step needs the claim at a different accumulator ({{lesson 08-04}}), which cases `fun_induction` opens ({{lesson 08-05}}), and what `s := s + x` inside a loop becomes ({{lesson 20-01}}). {{lesson 20-01}} showed that a `for` loop is a call of `forIn`, an ordinary function. Today you prove things about it, with no tool you have not met.

## COMMIT

The operations side of the web service again. Each response carries a status code, from 100 to 599, where 4xx is a client error and 5xx a server error ({{lesson 20-03}}). <!-- lint-allow: number reason=status code ranges, not counts --> An alert should fire when there are too many server errors, so you count them: a code `c` with `c ≥ 500`, where `≥` is read "at least" and typed `\ge`. From `demos/LoopNeedsShape.lean`:

```lean
def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp [countErrors]
```

The claim says the loop computes the same number as a **fold**: `List.foldl f init xs`, read "fold `f` over `xs` from `init`, left to right", starts from `init` and feeds each element to `f` together with the result so far. The same kind of claim for the chapter's hook, `sumArr` from {{lesson 20-01}}, is in `demos/SumArrFold.lean`, and there `simp`, allowed to unfold `sumArr`, closes it:

```lean
theorem sumArr_fold (a : Array Nat) : sumArr a = a.toList.foldl (· + ·) 0 := by
  simp [sumArr]
```

```commit
id: a
kind: choice
prompt: `simp [countErrors]` meets the claim about `countErrors`, the same kind of claim `simp [sumArr]` proved for the hook. What happens?
choice: x | It closes the goal, as it did for sumArr. | misc=simp-sees-through-loops
choice: z | It fails at once: simp cannot unfold a definition written with do. | misc=simp-cannot-unfold-do
choice: w | Nothing could prove it: a loop whose body branches is not a fold, so the claim is false. | misc=branching-loop-not-fold
choice: y | It stops with an unsolved goal that still contains forIn. | correct
choice: v | It stops, and nothing in plain Lean could finish: claims about loops need a separate logic of programs. | misc=loop-needs-special-logic
feedback: x | `simp` has no special knowledge of loops. It rewrites with library lemmas whose left side matches the goal, and the lemma that turned the hook's loop into a fold asks for a loop body of one exact shape. This body has an `if` where that shape has a `pure`.
feedback: y | Right. `simp` unfolds `countErrors` into its `forIn`, and then no lemma about `forIn` matches. REASON reads the goal it leaves and adds the one fact it needs.
feedback: z | `simp [countErrors]` unfolds the definition like any other: a `do` block is notation for ordinary terms ({{lesson 20-01}}). What it cannot do is the next step, turning the `forIn` into a fold.
feedback: v | {{lesson 20-01}} showed that the loop is a call of `forIn`, an ordinary function, so ordinary tactics apply to it. `simp` does stop here, but only because one lemma does not match yet; REASON adds the fact it needs.
feedback: w | A fold's step may branch too: the claim's own step is `fun n c => if c ≥ 500 then n + 1 else n`. The claim is true; REASON proves it with one more fact for `simp`.
```

To prove that the loop counts the right thing, you also need a statement of "the right thing". Here it is, a short recursive function written to be read, from `examples/CountErrors.lean`:

```lean
def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs
```

```commit
id: b
kind: number
prompt: A proof that the fold, started from any count `acc`, matches `errorsIn cs` begins with `fun_induction errorsIn cs generalizing acc`. How many goals are open right after that line?
answer: {{fact 20-programs-that-do-things/examples/CountErrors#fi goals_after}}
band: exact | Right: one goal per branch of `errorsIn`. The `if` around the recursive call counts as two branches.
band: low | Too few. `fun_induction` splits the proof; it does not leave one goal with a hypothesis added. | misc=fun-induction-one-goal
band: high | Too many. The cases come from the text of `errorsIn`, not from the elements of any list, so their number is fixed before any list exists. | misc=fun-induction-per-element
band: =2 | If you said two, you counted the constructors of `List`, as `induction cs` would. `fun_induction` follows the function instead, and `errorsIn` has a branch more than `List` has constructors. | misc=fun-induction-per-constructor
band: other | Count the branches in the text of `errorsIn`: the empty list, and the two sides of the `if`. `fun_induction` opens one goal for each. | misc=fun-induction-per-element
```

## LAB

:::lab proof-theater model=20-programs-that-do-things/examples/CountErrors caption="What you're looking at: the whole proof that countErrors computes errorsIn, in three theorems, with Lean's goals before and after each step. Step with Next and Previous, or the arrow keys."
Start at `foldl_errors`. Before you step past `fun_induction`, say how many goals you expect and which of them will mention `h`. Then compare `ih` with the goal in each case: which number does each fold start from?
:::

:::reveal a
"It stops with an unsolved goal that still contains forIn." The goal it leaves is in REASON, under "Step one". The first theorem of the lab file is the same claim with one more fact for `simp`, `← apply_ite`, and it closes.
:::

:::reveal b
{{fact 20-programs-that-do-things/examples/CountErrors#fi goals_after}}, named `case1`, `case2` and `case3`: the empty list, a first code that is a server error, and a first code that is not. The last two carry the test as a hypothesis (in the second it holds, in the third its negation does) and the claim for the rest of the list, for every `acc`. IN YOUR EDITOR shows the state.
:::

## REASON

### A fold, from zero

{{name List.foldl}} is the library's left fold. Its `#check` card, from `demos/FoldCards.lean`:

```lean
/--
info: List.foldl.{u, v} {α : Type u} {β : Type v} (f : α → β → α) (init : α) : List β → α
-/
#guard_msgs in
#check List.foldl
```

It takes a step function `f`, a starting value `init` and a list, and returns a value of the starting value's type. Unfolded on a list of three, it is a nest of calls, innermost first: `List.foldl f init [x₁, x₂, x₃]` is `f (f (f init x₁) x₂) x₃`. With `+` as the step, Lean accepts the nest by `rfl`, since both sides compute to the same number:

```lean
example : [3, 4, 5].foldl (· + ·) 0 = ((0 + 3) + 4) + 5 := rfl
```

That is the loop of {{lesson 20-01}} with the names changed. `init` is the loop's state before the first pass, `f` is one pass (the old state and the next element in, the new state out), and the fold's value is the state after the last pass.

:::figure I72 caption="What you're looking at: a fold as passes, each taking the state and the next element to the next state; below, the one equation an induction step uses, where the rest of the list starts from a new accumulator." misread="proofs about loops need special logic"

The lower half of the figure is the equation {{name List.foldl_cons}}, the whole of the fold's definition for a non-empty list:

```lean
/--
info: List.foldl_cons.{u, v} {α : Type u} {β : Type v} {a : α} {l : List α} {f : β → α → β}
  {b : β} : List.foldl f b (a :: l) = List.foldl f (f b a) l
-/
#guard_msgs (whitespace := lax) in
#check List.foldl_cons
```

The rest of the list, `l`, is folded from `f b a`, not from `b`. Keep that in mind for step two.

A proof that a loop computes its specification takes three steps: the loop equals a fold, the fold equals the specification, and the two equations chain.

### Step one: the loop equals a fold

`simp [sumArr]` closed the hook's claim because the library has this lemma, pinned in `demos/SumArrFold.lean`:

```lean
/--
info: Array.forIn_pure_yield_eq_foldl.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3}
  {β : Type u_1} [Monad m] [LawfulMonad m] {xs : Array α} (f : α → β → β) (init : β) :
  (forIn xs init fun a b => pure (ForInStep.yield (f a b))) =
    pure (Array.foldl (fun b a => f a b) init xs)
-/
#guard_msgs (whitespace := lax) in
#check Array.forIn_pure_yield_eq_foldl
```

Read the left side: a `forIn` whose body is `fun a b => pure (ForInStep.yield (f a b))`. Every pass must end in `pure (ForInStep.yield …)` with the new state inside, and then the loop is `Array.foldl` with the same step. The hook's body, `pure (ForInStep.yield (s + x))`, has that shape. For `sumArr`, `m` is `Id`, so `pure v` is `v`. One detail: the loop body takes the element first and the state second (`fun a b`), while a fold's step takes the state first (`fun b a`); the right side swaps them, `fun b a => f a b`. Figure I72's note says the same.

`simp` uses this lemma only when the loop body matches `pure (ForInStep.yield (f a b))` for some step `f`; it rewrites what matches and leaves the rest of the goal as it is.

If you picked "it closes the goal, as it did for sumArr", you expected `simp` to see through every loop. Here is what it left for `countErrors`:

:::read-the-error 20-programs-that-do-things/demos/LoopNeedsShape
- Lean underlines the `by` of `countErrors_eq_foldl`, on line {{fact 20-programs-that-do-things/demos/LoopNeedsShape first_error_line}}: `simp` made progress, so it raised no error itself, but the goal stayed open to the end of the proof.
- The message lists the goal that is left. The left side still contains `forIn`: the loop was unfolded, not turned into a fold. The right side shows `simp`'s other work: the fold over `codes.toList` became `Array.foldl … codes`, the same fold on the array.
- The cause is the body's shape: `if 500 ≤ c then pure (ForInStep.yield (__s + 1)) else pure (ForInStep.yield __s)`, an `if` around two `pure`s (`simp` also wrote `c ≥ 500` as `500 ≤ c`, the same test). The lemma wants one `pure` around one `yield`.
- The fix moves the `if` inside: `simp [countErrors, ← apply_ite]`, in `demos/LoopShapeFixed.lean`.
:::

If you picked "simp cannot unfold a definition written with do", look at that goal again: `countErrors` is gone and its `forIn` is there, so the unfolding happened. The library lemma {{name apply_ite}} says that applying a function to an `if` is the same as applying it in each branch:

```lean
/--
info: apply_ite.{u_1, u_2} {α : Sort u_1} {β : Sort u_2} (f : α → β) (P : Prop) [Decidable P]
  (x y : α) : f (if P then x else y) = if P then f x else f y
-/
#guard_msgs (whitespace := lax) in
#check apply_ite
```

Written `← apply_ite`, it is used from right to left (`←` is read "from right to left" and typed `\l`, as in {{lesson 07-02}}): an `if` whose two branches apply the same function becomes that function applied to an `if`. The same symbol in a `do` block means "run and take the result" ({{lesson 20-04}}); in a `rw` or `simp` list it means "use this equation from right to left". The body's branches both apply `pure`, and inside it both apply `ForInStep.yield`, so the rewrite applies twice:

:::figure I2051 caption="What you're looking at: the loop body as a tree, before and after simp only [← apply_ite]. The if moves inside, below one pure and one yield." misread="apply_ite changes what the loop computes"

`demos/ApplyIteShape.lean` runs `simp only [countErrors, ← apply_ite]` alone, so you can see the body it leaves:

:::state 20-programs-that-do-things/demos/ApplyIteShape@s1 after

One `pure` around one `yield`, with the `if` inside: the shape the loop lemma wants. Plain `simp` finishes from there, and `demos/LoopShapeFixed.lean` does both at once: the claim of COMMIT, proved by `simp [countErrors, ← apply_ite]`.

:::deeper a route that needs no shape
When no rewrite brings the body into the lemma's shape (a body that may stop early, for one), go to the list and induct. `Array.forIn_toList`, in `demos/FoldCards.lean`, turns the loop over the array into the same loop over its list:

```lean
/--
info: Array.forIn_toList.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3}
  {β : Type u_1} [Monad m] {xs : Array α} {b : β} {f : α → β → m (ForInStep β)} :
  forIn xs.toList b f = forIn xs b f
-/
#guard_msgs (whitespace := lax) in
#check Array.forIn_toList
```

`rw [← Array.forIn_toList]` and then `induction` on the list, with the library equations `List.forIn_nil` and `List.forIn_cons` for the empty list and for a list with a first element, proves a claim about any `forIn`, whatever the body hands back. `demos/ForInByInduction.lean` proves the server-error count this way, with a `by_cases` on the test in the step. It is longer; step one is the short road when the body has the shape.
:::

### Step two: the fold equals the specification

`errorsIn` is the specification: it says what to count, case by case, and nobody needs it to run fast. The claim to prove is about the fold, and it is stated for every starting count `acc`, not only for 0.

<!-- lint-allow: number reason=0 and 0 + 1 are starting values of a fold, not counts -->
Why not only for 0? By `List.foldl_cons`, the fold over `c :: cs` from 0 is the fold over `cs` from `0 + 1` when `c` is a server error. A claim fixed at 0 gives a hypothesis about the fold from 0, and the goal needs the fold from `0 + 1`. `demos/FoldAtZero.lean` tries it; here is its server-error case, before and after `List.foldl_cons`:

:::state 20-programs-that-do-things/demos/FoldAtZero@z3 both

<!-- lint-allow: number reason=0 and 0 + 1 are starting values of a fold, not counts -->
`ih` folds from 0; the goal folds from `0 + 1`. To `omega` these are two unrelated numbers, and it fails on the next line. This is the trap of {{lesson 08-04}}: the hypothesis was about one fixed accumulator. The cure is the same: state the claim for every `acc`, and write `generalizing acc` so that `ih` keeps its `∀ acc`.

Now the proof, from `examples/CountErrors.lean`:

```lean
theorem foldl_errors (cs : List Nat) (acc : Nat) :
    cs.foldl (fun n c => if c ≥ 500 then n + 1 else n) acc = acc + errorsIn cs := by
  fun_induction errorsIn cs generalizing acc -- @at fi
  case case1 =>
    rfl -- @at c1
  case case2 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_left h, ih] -- @at c2
    omega -- @at c2b
  case case3 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih] -- @at c3
```

If you said two in commit b, you counted the constructors of `List`, as `induction cs` would. `fun_induction errorsIn cs` follows `errorsIn` instead: one case per branch of its definition, and the `if` around the recursive call makes two branches ({{lesson 08-05}}). Each recursive case gets the test as a hypothesis `h` and the claim for the rest as `ih`. With `induction cs` you would get two cases and split the `if` yourself; `fun_induction` does the split for you, in the same places as `errorsIn`.

In `case2`, `h : c ≥ 500`. `List.foldl_cons` peels off the first code, and {{name ite_eq_left}} with `h` picks the step's first branch. Its card, from `demos/FoldCards.lean`:

```lean
/--
info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} : (if c then t else e) = t
-/
#guard_msgs in
#check ite_eq_left
```

Given a proof `hc` of the test, an `if` equals its first branch. In the card, `h` names the implicit `Decidable` instance; our `h : c ≥ 500` fills the explicit `hc`. Then `ih`, used at the new start `acc + 1`, replaces the fold of the rest:

:::state 20-programs-that-do-things/examples/CountErrors@c2 both

What is left is a regrouping of three numbers, and `omega` closes it. `case3` is the same with {{name ite_eq_right}}: the count stays `acc`, and `ih` closes the goal.

### Step three: chain the two equations

```lean
theorem countErrors_eq_errorsIn (codes : Array Nat) :
    countErrors codes = errorsIn codes.toList := by
  rw [countErrors_eq_foldl, foldl_errors] -- @at ch
  omega -- @at ch2
```

The first rewrite turns the loop into the fold, the second the fold into `0 + errorsIn codes.toList`, and `omega` drops the `0 +`. On the batch `#[200, 503, 404, 500, 301]` both sides are {{fact 20-programs-that-do-things/examples/CountErrors#run eval}}; the theorem says they agree on every batch.

### Two loops, one method

The same three steps, once on the service and once on a classical sum:

:::two-handed code name="the server-error count"
Step one is `countErrors_eq_foldl` (`simp` with `← apply_ite`, because the body is an `if`). Step two is `foldl_errors` (`fun_induction` on the specification, with `acc` generalized, because a server error moves the start of the rest). Step three is `countErrors_eq_errorsIn`, two rewrites and `omega`.
:::

:::two-handed math name="the sum of odd numbers"
1 + 3 + 5 + … + (2n − 1) = n². `List.range n` is the list `[0, 1, …, n - 1]`, so this loop adds `2 * i + 1` for each `i` below `n`; `oddSum 4` is {{fact 20-programs-that-do-things/examples/OddNumbers#four eval}}. From `examples/OddNumbers.lean`:

```lean
def oddSum (n : Nat) : Nat := Id.run do
  let mut s := 0
  for i in List.range n do
    s := s + (2 * i + 1)
  return s
```

Step one is `simp [oddSum]`: the body ends in `pure (ForInStep.yield …)`. Step two, `foldl_odd`, says the fold from 0 is `n * n`, by induction on `n`, not on a list. `List.range (k + 1)` is `List.range k ++ [k]`: the new number joins at the end, the old part is folded first, from 0, so the induction hypothesis, about the fold from 0, fits as it stands, and nothing needs generalizing (the fold "the proof of `foldl_odd`" has it). Step three is `rw [oddSum_eq_foldl, foldl_odd]`.
:::

:::deeper the proof of `foldl_odd`
From `examples/OddNumbers.lean`:

```lean
theorem foldl_odd (n : Nat) : (List.range n).foldl (fun s i => s + (2 * i + 1)) 0 = n * n := by
  induction n with -- @at m2
  | zero => rfl -- @at m3
  | succ k ih =>
    rw [List.range_succ, List.foldl_append, ih, List.foldl_cons, List.foldl_nil] -- @at m4
    grind -- @at m5
```

{{name List.range_succ}} puts the new number at the end, {{name List.foldl_append}} folds the old part first, from 0, and `ih` replaces that fold by `k * k`. After the rewrites the goal is {{goals 20-programs-that-do-things/examples/OddNumbers@m4}}, and `grind` closes it.
:::

The server-error count and the sum of odd numbers differ in one place: where the new element joins. In the server-error count it is at the front, so the rest starts from a new accumulator and the claim must hold for every `acc`. In the sum of odd numbers it is at the end, after an induction on `n`, and 0 is enough.

:::paper
<!-- lint-allow: number reason=0 and acc + 1 are starting values of a fold, not counts -->
Claim: for every list `cs` and every count `acc`, folding the counting step over `cs` from `acc` gives `acc` plus the number of server errors in `cs`. By induction on `cs`, for all `acc` at once. Empty list: the fold returns `acc`, and `acc + 0 = acc`. List `c :: cs` with `c` a server error: the fold over it from `acc` is the fold over `cs` from `acc + 1`, which by the hypothesis, used at `acc + 1`, is `acc + 1 + errorsIn cs`, that is, `acc + (errorsIn cs + 1)`. Otherwise: the fold continues from `acc`, and the hypothesis gives `acc + errorsIn cs`. Taking `acc = 0`, and step one, the loop returns the number of server errors.
:::

:::not-proved
`countErrors_eq_errorsIn` says the loop agrees with `errorsIn`. Whether `errorsIn` counts what an alert should count is your judgement: written with `c > 500`, the same three steps would prove a matching claim that misses a plain 500, and as written it also counts codes of 600 and above, which are not status codes at all. The counters are `Nat`, which never overflows; a 64-bit counter in deployed code can (chapter 23). That the compiled loop behaves like `forIn` in the logic is trusted to the compiler. Axioms of the server-error count: {{fact 20-programs-that-do-things/examples/CountErrors axioms}}; of the sum of odd numbers: {{fact 20-programs-that-do-things/examples/OddNumbers axioms}}.
:::

Chapter 22 adds loop invariants, for programs written in a language of commands with assignments. This lesson had one too, written as an equation: the fold lemma says that, from every starting state `acc`, the passes over the rest of the list end at `acc` plus the count of the rest. Because the loop is an ordinary function, ordinary induction on the list proved it.

:::from-code
`List.foldl` is `reduce` in JavaScript and `functools.reduce` in Python, with the starting value given. A `for` loop that only updates an accumulator is a reduce in disguise; this lesson makes the disguise a theorem. A loop that may `return` early or `throw` does not end every pass in `pure (ForInStep.yield …)`, so the loop-to-fold lemma does not apply to it; start from the route through `List.forIn_cons` in the fold titled "a route that needs no shape", which asks for no particular shape.
:::

:::from-math
`List.foldl` is a composition of maps: for a step `f`, the fold over `[x₁, …, xₙ]` from `a` applies the maps a ↦ f(a, xᵢ) in list order, `f(…f(f(a, x₁), x₂)…, xₙ)`. Generalizing `acc` strengthens the induction hypothesis to every starting point, as on paper: to show that the fold from `a` is `a` plus the number of errors in `cs`, assume it for the tail and for every `a`, since the tail starts from `a + 1`. The sum of odd numbers is the usual n² by induction, with the loop as the definition of the sum.
:::

## IN YOUR EDITOR

Open `chapters/20-programs-that-do-things/examples/CountErrors.lean` and put the cursor at the end of line {{fact 20-programs-that-do-things/examples/CountErrors#fi line}}, the `fun_induction errorsIn cs generalizing acc` line. The Infoview shows the three cases:

:::state 20-programs-that-do-things/examples/CountErrors@fi after

Find `∀ (acc : Nat)` in the `ih1✝` of `case2` and `case3`: that is what `generalizing acc` bought. `demos/FoldNoGeneralize.lean` is the same file with `generalizing acc` deleted. Open it: the `∀` is gone, `ih` is about the fold from `acc` itself, and Lean underlines `omega` in `case2`, on line {{fact 20-programs-that-do-things/demos/FoldNoGeneralize first_error_line}}. Its check prints that error, and a warning about the `simp only` line directly above it:

{{output 20-programs-that-do-things/demos/FoldNoGeneralize}}

The warning points into the `simp only` list: in this case `ih` matches nothing in the goal, because the goal folds from `acc + 1` and `ih` from `acc`.

From the repository root, check this lesson's exercises:

```sh
./prove check 20-05
```

Each starts in starter state, with a `sorry` where your proof goes. The code Core, for example:

:::expected 20-programs-that-do-things/exercises/05-ex2-count-client-errors/CountClientErrors

## PRACTICE

**Warm-up** (`20-05-ex1`, about 5 minutes): the hook's `sumArr` is the sum of the sizes; step one is supplied, and you write the fold lemma for `+` and the chain.

**Core, code** (`20-05-ex2`, about 8 minutes): a dashboard adds up the bytes sent on client errors. Only the final statement is given: you state the loop-equals-fold lemma and the fold lemma yourself, then chain them. The loop body is an `if`.

**Core, math** (`20-05-ex2m`, about 8 minutes): Gauss's formula for the triangular numbers, doubled, by the method of the sum of odd numbers.

Do either Core variant; both count.

**Read the proof state** (`20-05-st`, off the clock): a teammate's fold lemma, by `induction` on the list, stops at `omega`. Read the states, say where and why, then prove it.

The chapter's **Mixed** item (`20-mx`, off the clock) also lives here: the slowest response in a batch of latencies, and what makes a report deserve the name "maximum".

**AI** (`20-ai1`, off the clock): an assistant proved a true theorem about a function `logstat` never calls. Judge its claim, then prove the missing link with this lesson's three steps.

:::exercises

## EXPLAIN IT

Open `chapters/20-programs-that-do-things/NOTES.md` (run `./prove notes 20` first if it does not exist yet) and answer the three prompts under 20-05, about the Core exercise you did (`20-05-ex2` or `20-05-ex2m`).

Compare your answers with "20-05 check your explanation" in `chapters/20-programs-that-do-things/HINTS.md`.

## CARDS

```card
id: 20-05-a
q: Name the three steps that prove a for loop correct.
a: Show the loop equals a fold (simp, when each pass ends in pure (yield …)); prove the fold meets the spec by induction with the accumulator generalized; chain the two with rw.
```

```card
id: 20-05-b
q: How many cases does fun_induction errorsIn cs give, and why?
a: One per branch of errorsIn: the empty list, the test true, the test false; each recursive branch gets the claim for the tail and the test as a hypothesis.
```
