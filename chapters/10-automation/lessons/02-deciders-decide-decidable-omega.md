---
id: 10-02
title: Deciders: `decide`, `Decidable`, `omega`
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [DecidableEq, DecidablePred, Nat.decEq]
requires: []
lens: both
lab: tactic-predictor
lab_model: 10-automation/examples/Territory
figures: [I26, I1001]
recall: [03-01-a, 08-04-b, 10-01-a]
skills: [evidence, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why a proposition is not a `Bool` ({{lesson 03-01}}), what an `omega` report does and does not tell you ({{lesson 08-04}}), and what a simp set is ({{lesson 10-01}}). The first one carries this lesson. A `Bool` is an answer a program computed. A proposition is a statement, and a proof of it is evidence. Today you see the bridge between the two, and the two tactics that walk across it.

## COMMIT

The chapter opened with two theorems: `x - 1 + 1 = x` for a natural number `x`, once without a hypothesis and once with `h : 0 < x`. The same tactic, `omega`, failed on the first and proved the second.

```commit
id: a
kind: choice
prompt: In the chapter's opening, `omega` fails on `x - 1 + 1 = x` for a natural number `x`, and succeeds once `h : 0 < x` is added. What did the hypothesis change?
choice: y | Nothing about truth: `omega` knew the claim holds and needed a hint to find the proof. | misc=M46
choice: z | `omega` cannot handle subtraction on natural numbers; with `h` it can avoid it. | misc=omega-no-subtraction
choice: x | It ruled out `x = 0`, the one input where the claim is false. | correct
feedback: x | Right. At `x = 0` the left side is `0 - 1 + 1`, which is `1`, not `0`. The claim without `h` is false, and no tactic can prove a false claim.
feedback: y | `omega` does not hunt for a proof the way you would, and it has no sense of what "should" hold. It adds the opposite of the goal to the facts it can read and checks whether some values satisfy them all. Without `h`, the value `x = 0` does, because the claim is false there.
feedback: z | `omega` handles truncated subtraction: it splits into the case where the subtraction stops at 0 and the case where it does not. It failed because the claim is false in one of those cases, at `x = 0`. The hypothesis removed that case.
```

```commit
id: b
kind: choice
prompt: Which of these does Lean accept as written?
choice: x | `def f (p : Prop) : Nat := if p then 1 else 0`, for any proposition `p`. | misc=M48
choice: y | `theorem t : ∀ n : Nat, n + 0 = n := by decide` | misc=M45
choice: w | `def asBool (p : Prop) : Bool := p`, since a proposition is a `Bool` that may be true or false. | misc=M3
choice: z | `theorem t (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by omega` | correct
feedback: x | A program can branch only on a question it can answer. `if p` asks Lean for a way to compute whether `p` holds, and for a proposition `p` it knows nothing about there is none. A proposition is not a `Bool` ({{lesson 03-01}}).
feedback: y | The statement has no free variable: the `∀` binds `n`. But `decide` evaluates a statement the way `#eval` evaluates an expression, and checking every natural number is not a computation that ends. Lean finds no way to compute the answer, and `decide` refuses before it starts.
feedback: z | Right. `n % 2` is a remainder by a fixed number, which is inside `omega`'s territory, and `omega` works with variables.
feedback: w | A proposition is a statement, and a `Bool` is an answer a program computed ({{lesson 03-01}}). Lean refuses to use one as the other: `p` has type `Prop`, not `Bool`.
```

## LAB

:::lab tactic-predictor model=10-automation/examples/Territory caption="What you're looking at: small goals, each with a few candidate tactics (the last goal has a different set); Lean ran every candidate on its goal, and the lab shows which closed it, which failed and which left a goal."
For each goal, predict which candidates close it before you look. Every goal has at least one closer, and some have more than one. The goals include both commits: the opening claim with `0 < x`, the claim at `x = 0`, and the remainder of `n` by 2. Note the goals where your first choice failed, and read why.
:::

:::reveal a
It ruled out `x = 0`. Natural-number subtraction stops at 0 ({{lesson 01-02}} or {{lesson 01-00}}): `0 - 1` is `0`. Evaluate the left side at 0 and at 1 (`demos/SubAtZero.lean`): `0 - 1 + 1` gives {{fact 10-automation/demos/SubAtZero#zero eval}}, and `1 - 1 + 1` gives {{fact 10-automation/demos/SubAtZero#one eval}}. At 0 the claim says the first of these equals 0, which is false. At 1 it holds, and for every larger `x` the subtraction does not stop early. So the claim fails at exactly one input, and `h : 0 < x` removes that input.
:::

:::misconception M46 src=chapters/10-automation/demos/OmegaProduct.lean
"`omega` knows arithmetic" is the belief this lesson replaces. `omega` is a procedure for one kind of arithmetic: sums of variables times fixed numbers, over `Nat` and `Int`. It knows nothing about the meaning of a claim. A true claim outside that kind, such as `x ≤ y → x * x ≤ y * y`, fails, and REASON reads that failure line by line.
:::

:::reveal b
Only the `omega` version. The `decide` version stops at once, although its statement has no free variable (`demos/DecideUnbounded.lean`):

```lean
/--
error: failed to synthesize
  Decidable (∀ (n : Nat), n + 0 = n)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ∀ n : Nat, n + 0 = n := by
  decide
```

The `if` on an arbitrary proposition does not compile either (`demos/IfOnProp.lean`):

{{output 10-automation/demos/IfOnProp}}

Both messages are about the same missing thing: a way to compute whether the statement holds. REASON opens it. And a proposition cannot stand where a `Bool` is expected (`demos/PropIsNotBool.lean`):

{{output 10-automation/demos/PropIsNotBool}}
:::

:::misconception M45 src=chapters/10-automation/demos/DecideLimit.lean
"`decide` proves any true statement about finite things" is the belief commit b tested. REASON shows three ways it fails, under "Where `decide` stops".
:::

:::misconception M48 src=chapters/10-automation/demos/IfOnProp.lean
"`if p then … else …` works for any proposition" is false. `if` needs `Decidable p`, a way to compute the answer. For a proposition about numbers or lists that Lean can check, the library supplies one; for an arbitrary `p : Prop`, without classical logic, nothing does. The math lens after "`if` needs the same instance" shows what classical logic changes.
:::

## REASON

If you picked "`omega` knew the claim holds and needed a hint", you treated `omega` as a mathematician who knows arithmetic. It is a procedure, and so is `decide`. Today you open both.

### What a decider is

A **decision procedure**, or **decider**, for a class of questions is a procedure that, on every question of the class, stops with a correct yes or no. The class is its **territory**: the goals on which it is sure to stop with a correct yes or no.

Lean's tools approximate that idea: `decide` is limited by instance search and by how much it may compute, and `omega`'s documentation calls it not yet a full decision procedure. On a goal you give it, a tool does one of three things. It proves the goal; it says the goal is false; or it stops for a reason that is not about truth, such as a variable it cannot handle, a definition it cannot see through, or a limit on computation. Inside its territory only the first two happen; the third means the goal was outside it, or the tool lacked something it needs.

The third outcome matters most: a failure is not a "no" unless the tool says "no".

:::figure I26 caption="What you're looking at: the typical territory of each tool, with goals from this lesson plotted on it; territories overlap, and simp runs through them as a road of rewrites." misread="the boundaries are exact"

The borders are rough: `7 ∣ 91` (read "7 divides 91") sits in all three territories.

### `decide`, opened

`decide` works on **closed** statements: statements with no free variables. A free variable is one the statement does not bind itself, such as `n` in `n % 2 = 0`; a variable bound by `∀` or `∃` inside the statement is fine. It looks for a `Decidable` instance for the goal. Here is what one is on this version of Lean (`demos/PrintDecidable.lean`):

```lean
/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable
```

An instance of `Decidable p` holds two fields. `decide` is a `Bool`: the answer, computed. `reflects_decide` is evidence that the `Bool` tells the truth about `p`: read `b.Reflects p` as "`b` is `true` exactly when `p` holds".

:::figure I1001 caption="What you're looking at: one Decidable instance as a card with two slots, the computed Bool and the evidence; programs read the Bool, the decide tactic turns the evidence into a proof." misread="a `Decidable` instance is only a `Bool`"

For `3 ∣ 12` Lean finds an instance in the library, and `#synth` names it; `#eval` runs its `Bool`:

```lean
/-- info: Nat.decidable_dvd 3 12 -/
#guard_msgs in
#synth Decidable (3 ∣ 12)

/-- info: true -/
#guard_msgs in
#eval decide (3 ∣ 12)
```

The tactic {{tactic decide}} does this in one step. It finds the instance, evaluates the `Bool`, and, when the answer is `true`, hands the evidence to the kernel as the proof. When the answer is `false`, it says so: asked to prove that 91 is prime (`demos/DecideFalse.lean`), it reports

{{output 10-automation/demos/DecideFalse}}

That is a refutation, not an empty search.

The library names kinds of instance, such as `DecidableEq`, which `deriving DecidableEq` writes for your structure ({{lesson 02-05}}). The deeper block below has their cards.

:::deeper Library names used here
{{name DecidableEq}} says equality on a type can be decided. {{name DecidablePred}} says a predicate can be decided at every input, and {{name Nat.decEq}} is the instance for `n = m` on natural numbers. The cards are pinned in `demos/DeciderCards.lean`. Read `Sort (max 1 u)` as "a type"; universe levels come later in the course.

```lean
/-- info: DecidableEq.{u} (α : Sort u) : Sort (max 1 u) -/
#guard_msgs in
#check DecidableEq
```

```lean
/-- info: DecidablePred.{u} {α : Sort u} (r : α → Prop) : Sort (max 1 u) -/
#guard_msgs in
#check DecidablePred

/-- info: Nat.decEq (n m : Nat) : Decidable (n = m) -/
#guard_msgs in
#check Nat.decEq
```
:::

Closed is not enough: `decide` refuses the closed `∀ n : Nat, n + 0 = n` (reveal b), because no program checks every natural number, so Lean finds no instance. A `∀` over a bounded range has one: in {{lesson 03-01}}, `demos/DecideBounded.lean` proved a claim about every `n < 3` by `decide`.

### Where `decide` stops

**A variable.** `n % 2 = 0 ∨ n % 2 = 1` has a free variable `n`, so it is not closed (`demos/DecideFreeVars.lean`):

{{output 10-automation/demos/DecideFreeVars}}

Its Hint names `+revert`, which this course does not use.

:::fold Write something before opening: what would +revert change, and would decide then succeed?
It turns the free `n` into a `∀ n` in front of the goal, which makes the goal closed, and then the search fails as above: there is no instance for a claim about every natural number (`demos/DecideRevert.lean`). What makes a claim with a variable decidable is a bounded range, as with "every entry of this fixed list" in the retry list below.
:::

**A name that hides the shape.** The course defines primes from bounded checks:

```lean
/-- `p` is prime: at least 2, and no `m` with `2 ≤ m < p` divides `p`. -/
def Prime (p : Nat) : Prop := 2 ≤ p ∧ ∀ m < p, 2 ≤ m → ¬ m ∣ p
```

Every check is computable, but `decide` on `¬ Prime 91` reports a failed search (`demos/DecideHidesDef.lean`):

{{output 10-automation/demos/DecideHidesDef}}

`decide` takes two steps. **Instance search** looks at the goal's shape without unfolding your definitions: `Prime 91` is a name, not a conjunction, so it finds nothing. **Evaluation**, once an instance is found, runs every definition it meets: in the retry list below, `decide` evaluates `shouldRetry` and `retryable` unasked. So the fix is for the search: after {{tactic unfold}} `Prime`, the goal shows its checks, and their instances are found.

**A limit.** Evaluation has a budget. To decide `∀ m < p, …`, the library's instance checks the candidates `m` one at a time, so the work grows with `p`. With `Prime` unfolded, `decide` proves that 151 is prime, and for 173 it stops (`demos/DecideLimit.lean`):

```lean
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : Prime 173 := by
  unfold Prime
  decide
```

Course files keep the default limit. 173 is prime: this is the third outcome, not a "no".

:::fold Write something before opening: decide answers for 151 and stops for 173. Is decide's territory a range of sizes?
Not a size as such. The limit is on how deep the evaluation goes, and that depends on how the definition is written: this `Prime` checks every `m` below `p`. A definition that checks fewer candidates evaluates in fewer steps. The truth of the claim plays no part: 151 and 173 are both prime. And a divisor found early does not help: the same file stops at 221, although 13 divides 221, so the depth of this evaluation grows with `p`.
:::

### Two hands: answers and ideas

`decide` answers, but its proof carries no idea a reader can reuse. When it stops, you supply one.

:::two-handed math name="is 91 prime?"
`decide` checks every candidate below 91 and answers "not prime". It does not say which divisor it found.

```lean
theorem not_prime_91 : ¬ Prime 91 := by
  unfold Prime -- @at n1
  decide -- @at n2
```

For 221 `decide` stops at the limit (`demos/DecideLimit.lean`). A proof that names the divisor 13 needs no search. It argues by contradiction: `¬ P` means `P → False` ({{lesson 05-03}}), so `intro h` assumes `h : Prime 221` and leaves the goal `False`. `h.2`, the "no divisor" half, applied to `13` says `13 < 221 → 2 ≤ 13 → ¬ 13 ∣ 221`; the three `decide` calls supply the two checks and `13 ∣ 221`:

```lean
theorem not_prime_221 : ¬ Prime 221 := by
  intro h -- @at n3
  exact h.2 13 (by decide) (by decide) (by decide) -- @at n4
```
:::

:::two-handed code name="the retry list"
A client's retry policy is a list of HTTP statuses, and `shouldRetry` asks whether a status is on it:

```lean
/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat
  deriving DecidableEq

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

/-- Retry a request exactly when its status is on the list. -/
def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false
```

`#eval shouldRetry ⟨503⟩` gives {{fact 10-automation/examples/RetryList#e503 eval}}. `decide` proves closed facts, including one about every entry:

```lean
/-- A question about every entry of the list. The list is fixed, so no variable is free. -/
theorem too_many_or_server : ∀ s ∈ retryable, s.code = 429 ∨ 500 ≤ s.code := by
  decide
```
:::

In "is 91 prime?", `unfold Prime` lays out the checks that `decide` evaluates:

:::state 10-automation/examples/NotPrime@n1 after

The 221 proof can also be read in two steps, `not_prime_221_steps` in `examples/NotPrime.lean`: `have hno := h.2 13 (by decide) (by decide)`, then `exact hno (by decide)`. After the `have` line the state is:

:::state 10-automation/examples/NotPrime@q2 after

:::fold Write something before opening: what does hno say, and why does exact hno (by decide) close the goal False?
`hno` is `h.2` with its first three inputs given: the number 13 and the two order checks. What is left is `¬ 13 ∣ 221`, that is `13 ∣ 221 → False`. `exact hno (by decide)` hands it its last input, a proof that 13 divides 221, and the result is the `False` the goal asks for.
:::

In "the retry list", delete `deriving DecidableEq` and the `if` stops compiling (`demos/MemberNeedsDecEq.lean`):

{{output 10-automation/demos/MemberNeedsDecEq}}

To decide `s ∈ retryable`, Lean compares `s` with each entry, so membership is decidable only when equality of statuses is.

### `if` needs the same instance

That error is the code side of reveal b. Lean turns `if p then a else b` into a program that computes the `Bool` of `p`, the first slot of the card in I1001, then picks a branch. A `Prop` has no `Bool` of its own; an instance supplies one.

:::misconception M3 src=chapters/10-automation/demos/PrintDecidable.lean
"A proposition is a boolean" was a choice in commit b. A `Decidable p` instance pairs the statement `p` with a `Bool` and the evidence linking them; only then can a program branch on `p`.
:::

:::from-math
On paper, a definition by cases works for any statement `P`: the indicator of `P` is 1 if `P` holds and 0 otherwise. Lean's `if` asks for a computable answer by default. `open Classical` ({{lesson 05-06}}) supplies a `Decidable P` instance for every `P`, and `noncomputable` then accepts the definition, but nothing can run it (`demos/IfClassical.lean`):

```lean
open Classical in
/-- 1 when `p` holds, 0 when it does not, for any proposition `p`. -/
noncomputable def indicator (p : Prop) : Nat := if p then 1 else 0

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'indicator', which is 'noncomputable'
-/
#guard_msgs in
#eval indicator True
```

`decide` fails on `indicator True = 1` as well: the classical instance has no `Bool` that evaluates. The definition exists for proofs, not for programs.
:::

### `omega`, opened

{{tactic omega}} is a procedure for linear arithmetic over `Nat` and `Int`, with variables. Its documentation (the [reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/#omega)) lists what it reads: `=`, `<`, `≤` and `k ∣ x` with `k` a fixed number, their negations, `/` and `%` by fixed numbers, truncated subtraction, `min` and `max`. It usually proves a true claim built from these, not always: `chapters/11-stuck/demos/RemainderSplit.lean` pins one it does not prove in one step.

:::lean src=chapters/10-automation/demos/OmegaTerritory.lean
`omega` proves every claim in this file, including the one `decide` refused:

```lean
/-- The claim `decide` refused in `DecideFreeVars.lean`. -/
theorem mod_two_cases (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  omega
```
:::

How does it work? It adds the opposite of the goal to the hypotheses, turns each fact it can read into a linear constraint over the integers (a natural number becomes an integer that is at least 0), and eliminates variables one at a time. If the constraints contradict each other, the goal cannot be false, and that contradiction becomes the proof. Here is the idea on `x ≤ y + 1` from `h : x ≤ y`, which `omega` proves (`demos/OmegaTerritory.lean`, `le_add_one_of_le`):

| Fact | As a constraint over the integers |
|---|---|
| `h : x ≤ y` | `y - x ≥ 0` |
| the opposite of the goal, `x > y + 1`; over the integers that is `x ≥ y + 2` | `x - y - 2 ≥ 0` |
| the two added together | `-2 ≥ 0`: impossible, so the goal holds |
| a product such as `x * y`, if one appears | a new letter, at least 0, with no link to `x` or `y` |

If no contradiction turns up, `omega` reports "could not prove the goal". Often it prints the constraints it could not rule out and the term each letter stands for, but no values; sometimes only that it found no usable constraints. It never says "false". (`grind`'s report, in {{lesson 10-03}}, ends instead with a value for each unknown.)

Anything else in a goal is an **atom**: a subterm `omega` treats as an unknown number, with nothing known about it. `f x`, `xs.length` and `x * y` are atoms. That is enough for `f x < f x + 1`, which holds whatever `f x` is. It is not enough for the claim in `demos/OmegaProduct.lean`:

```lean
theorem square_le_square (x y : Nat) (h : x ≤ y) : x * x ≤ y * y := by
  omega
```

:::read-the-error 10-automation/demos/OmegaProduct
- Lean underlines the `omega` line, line {{fact 10-automation/demos/OmegaProduct first_error_line}} of the file. `omega` moves `Nat` facts into `Int`: every letter stands for a cast `↑` (read "cast") of a natural number, and each line ending `≥ 0` says one is not negative.
- "a possible counterexample may satisfy the constraints": some values of the letters might satisfy every constraint `omega` could read, with the opposite of the goal; it prints no values. The `where` lines name the letters: `a` and `b` are `y` and `x`; `c` and `d` are the products `x * x` and `y * y`, two atoms.
- Read the constraints with the letters: `a - b ≥ 0` is the hypothesis `x ≤ y`, and `c - d ≥ 1` is the opposite of the goal. Nothing links `c` to `b`, or `d` to `a`, so `c` larger than `d` breaks nothing `omega` can see.
- The real cause: the claim is outside the territory, not false. The fix is an idea `omega` cannot find, a fact about multiplying inequalities, named by hand; {{lesson 11-03}} shows how to find such a lemma.
:::

A failure has three readings: the claim is false, it is outside the territory, or the tool lacks what it needs. When the report does not say which, test inputs. Side by side, with this lesson's examples:

| Outcome | `decide` | `omega` |
|---|---|---|
| proves the goal | `¬ Prime 91`, after `unfold Prime` | `x - 1 + 1 = x`, given `0 < x` |
| says the goal is false | "proved that the proposition … is false" (`Prime 91`) | never; it prints constraints that some values might satisfy |
| stops for another reason | a variable; a definition that hides the shape; the recursion limit | an atom it knows nothing about; "no usable constraints", which it also prints for a false claim (the hook) |

### The hook, resolved

The hook's report is the one with no letters in it:

:::read-the-error 10-automation/demos/OmegaHook
- Lean underlines the `omega` line of `sub_add_one`, line {{fact 10-automation/demos/OmegaHook first_error_line}}; the theorem with `h : 0 < x` passes.
- "No usable constraints found": no constraint, no input, and no claim that the goal is false.
- "You may need to unfold definitions" sends you the wrong way here: the goal mentions no definition of yours.
- The real cause: the claim is false at `x = 0` (reveal a). The fix is the hypothesis `0 < x`. Testing the suspicious input found it; the report did not.
:::

:::deeper Why does the report of a false claim say "no usable constraints"?
`demos/OmegaHookTrace.lean` (read-only: it turns on a trace option this course does not teach) pins every step `omega` takes on the hook. Its first lines:

```lean src=chapters/10-automation/demos/OmegaHookTrace.lean
trace: [omega] analyzing 2 hypotheses:
    [Nat, ¬x - 1 + 1 = x]
[omega] adding fact: Nat
[omega] adding fact: ¬x - 1 + 1 = x
[omega] pushing negation: x - 1 + 1 = x
[omega] adding fact: x - 1 + 1 < x ∨ x - 1 + 1 > x
[omega] Extracted linear arithmetic problem:
    Atoms: []
    trivial
```

The opposite of the goal is `x - 1 + 1 ≠ x`. `omega` turns a `≠` into an "or", `<` or `>`, and sets the "or" aside to split on later. Before that split it has no constraint at all: no atoms, nothing to rule out. Then it tries each side of the "or", and inside those branches it splits again on whether `x - 1` stops at 0. The branch with `x < 1`, that is `x = 0`, is the one it cannot close. But the failure report describes the facts `omega` had before its first split, and here that list is empty. On any goal that is an equation, the opposite is a `≠`, which becomes an "or" like this one; on such a goal, "no usable constraints" can hide a real counterexample, inside a branch the report never prints.
:::

When a decider stops without a "no", read the report, then evaluate the input that worries you.

:::paper
Claim: 221 is not prime. Suppose it were. Then no number `m` with `2 ≤ m < 221` divides 221. Take `m = 13`: 2 ≤ 13 and 13 < 221, so 13 does not divide 221. But 221 = 13 · 17, so 13 divides 221. That is a contradiction, so 221 is not prime.
:::

:::not-proved
`not_prime_91` and `not_prime_221` are kernel-checked, with the axiom list {{fact 10-automation/examples/NotPrime axioms}}. A `decide` proof is the evidence inside the instance, which the kernel checks by evaluating the `Bool` again; `native_decide` ({{lesson 23-05}}) would trust compiled code instead. Nothing here covers another number, or shows that the course's `Prime` matches your textbook's; that is your reading of the definition. For the retry list, `decide` checked facts about this list; which statuses deserve a retry is the policy's choice.
:::

:::from-code
A `Decidable p` instance is like a function that returns a `bool` together with a contract proof that the `bool` is right. `deriving DecidableEq` is the compiler writing an equality test for your structure, with that proof attached. An `if` in Lean can branch only where such a contract exists.
:::

:::from-math
In the logician's sense a class of sentences is decidable when one algorithm settles every member. Presburger (1929) showed that the arithmetic of the integers with addition, and no multiplication between variables, is decidable. With multiplication it is not: that follows from the work of Gödel (1931) and Church (1936). `omega` follows Pugh's Omega test (1991). <!-- lint-allow: number reason=a publication year, not a count --> It works on goals whose variables are all universally quantified, and its documentation says it leaves out part of Pugh's algorithm (the "dark" and "grey shadows"), which is why it calls itself not yet a full decision procedure. Mathlib's `norm_num` ({{lesson 31-03}}) settles prime claims such as the ones `decide` stops on here: the math package's `live/PrimeByNormNum.lean` proves that 221 is not prime and that 173 is prime, each with one `norm_num`, for Mathlib's own `Nat.Prime`. Optional and ungraded: {{live 10-automation/live/PrimeByNormNum}}
:::

## IN YOUR EDITOR

Open `chapters/10-automation/examples/RetryList.lean` and put the cursor on the line `#eval shouldRetry ⟨503⟩`. The Infoview shows {{fact 10-automation/examples/RetryList#e503 eval}}. Now delete `deriving DecidableEq` from `Status` and watch the `if` in `shouldRetry` turn red, with the message from `demos/MemberNeedsDecEq.lean`. Undo the deletion.

Then open `chapters/10-automation/examples/NotPrime.lean` and put the cursor at the end of the line `intro h` in `not_prime_221`. The Infoview shows:

:::state 10-automation/examples/NotPrime@n3 after

Run the lesson's check from the repository root:

```sh
./prove check 10-02
```

The example file on its own:

:::expected 10-automation/examples/RetryList

## PRACTICE

**Warm-up** (`10-02-ex1`, decide or omega, about 5 minutes): one tactic for each of four claims; sort them by territory first. In your browser: {{live 10-automation/exercises/02-ex1-decide-or-omega/DecideOrOmega}}

**Core, code** (`10-02-ex2`, about 8 minutes): a closed fact about the retry list, then the same fact for a variable status. In your browser: {{live 10-automation/exercises/02-ex2-the-retry-list/RetryCodes}}

**Core, math** (`10-02-ex2m`, about 12 minutes): 187 is not prime, where `decide` stops, and 101 is prime; then a `Nat` difference cast to `Int`, proved with `b ≤ a` and refuted without it. In your browser: {{live 10-automation/exercises/02-ex2m-is-187-prime/PrimeOrNot}}

Off the clock: **read the proof state** (`10-02-st`), four answers about `omega`'s report on the two squares. It is the M46 revisit in practice: say which letters are atoms before you say why `omega` failed.

:::exercises

## EXPLAIN IT

Open `chapters/10-automation/NOTES.md` (run `./prove notes 10` first if it does not exist yet) and answer the three prompts under "10-02" ("What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it", "What this proof does not establish") about the Core exercise you did (`10-02-ex2` or `10-02-ex2m`).

Compare your answers with "10-02 check your explanation" in `chapters/10-automation/HINTS.md`.

## CARDS

```card
id: 10-02-a
q: Why does `decide` refuse `n % 2 = 0 ∨ n % 2 = 1` with a variable `n`, while `omega` proves it?
a: `decide` evaluates one closed statement through a `Decidable` instance, so a free variable stops it; `omega` is a procedure for linear arithmetic with variables, and `% 2` is inside its territory.
```

```card
id: 10-02-b
q: What does a `Decidable p` instance carry, on this version of Lean?
a: A `Bool`, `decide p`, and evidence that it tells the truth about `p` (`reflects_decide`). `if p` reads the `Bool`; the `decide` tactic turns the evidence into a proof.
```
