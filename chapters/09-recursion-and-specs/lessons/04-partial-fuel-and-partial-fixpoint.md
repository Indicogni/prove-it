---
id: 09-04
title: "`partial`, fuel and `partial_fixpoint`"
minutes: 42
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [partial, partial_fixpoint]
requires: []
lens: both
lab: proof-theater
lab_model: 09-recursion-and-specs/examples/FuelSound
figures: [I63, I909]
recall: [09-03-b, 08-06-a, 02-06-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `decide` gets stuck on a function defined with a measure ({{lesson 09-03}}), what `cases` does with a proof built by rules ({{lesson 08-06}}), and what a `do` block over `Option` returns when one step gives `none` ({{lesson 02-06}}). This lesson needs all three: a function Lean will not open, `cases` on an equation between two results, and an `Option` that stands for "no answer".

## COMMIT

In {{lesson 09-03}} the Collatz walk was refused: no measure is known. One step of the walk halves an even number and sends an odd `n` to `3 * n + 1`:

```lean
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1
```

Lean has one more way to accept a recursive definition. Mark it `partial`, and Lean asks for no measure at all. From `demos/PartialOpaque.lean`:

```lean
partial def collatzSteps (n : Nat) : Nat :=
  if n ≤ 1 then 0 else 1 + collatzSteps (collatzNext n)

/-- info: 111 -/
#guard_msgs in
#eval collatzSteps 27
```

The program runs, and its answer for `27` is pinned in the file.

```commit
id: a
kind: choice
prompt: Lean accepts `collatzSteps` because it is marked `partial`, and `#eval` runs it. From `1` the walk takes no steps at all. Can you prove `collatzSteps 1 = 0`?
choice: x | Yes, by `rfl`: Lean computes `collatzSteps 1`, as `#eval` did. | misc=M42
choice: y | Yes: `unfold collatzSteps` opens the body, and the `if` gives `0`. | misc=M42
choice: z | No: inside proofs `collatzSteps` is a name whose body Lean never shows. | correct
choice: w | No: `partial` adds an axiom to the file, and that axiom blocks proofs. | misc=partial-adds-axiom
feedback: x | `#eval` runs the compiled program. `rfl` asks a different question: does Lean's logic see both sides as the same term? For a `partial` function the logic has no body to compute with. REASON shows `rfl` refused.
feedback: y | `unfold` replaces a name by its body, and it needs an equation to do that. A `partial` definition comes with none. The reveal shows `unfold` failing.
feedback: z | Right. `#print` shows what the definition became: an opaque constant, a name with a type and nothing a proof can open. The compiled code still runs the body.
feedback: w | `#print axioms collatzSteps` lists no axiom at all. `partial` declares no axiom; it holds a fact back, the equation.
```

A second idea runs the walk with a budget: count the steps, but give up after a fixed number of them and return `none`. A function with a budget like this is in `demos/FuelBlind.lean`.

```commit
id: b
kind: choice
prompt: With a budget of `100` steps, the budgeted count returns `none` for `27`. What does that tell you about the walk from `27`?
choice: x | It never reaches `1`: a walk that long has entered a loop. | misc=M66
choice: y | Either the walk is long, or it never ends. | correct
choice: z | `27` is not a valid input for the count. | misc=none-means-invalid
feedback: x | `none` is also what the function returns when the budget runs out, and a long walk is not a loop. The reveal raises the budget, and the same call answers.
feedback: y | Right: `none` does not say which. One value stands for two different failures, and only one of them is a fact about `27`.
feedback: z | Every natural number is a valid input. The function returned `none` because the budget ran out, which says something about the budget and nothing about `27`.
```

## LAB

The lab's file, `examples/FuelSound.lean`, fixes the budgeted count of commit b: its result says which kind of "no answer" it gave. It needs three definitions. `Outcome` is the result type: an answer, or "the budget ran out".

```lean src=chapters/09-recursion-and-specs/examples/FuelSound.lean
/-- What a fuel-bounded count can report: an answer, or that the budget ran out. -/
inductive Outcome where
  | done (steps : Nat)
  | outOfFuel
  deriving Repr, DecidableEq
```

`collatzFuel fuel n` counts the steps from `n`, spends one unit of `fuel` per step, and says `Outcome.outOfFuel` when the fuel is gone.

```lean src=chapters/09-recursion-and-specs/examples/FuelSound.lean
/-- The step count from `n` to 1 within `fuel` steps, saying when the budget ran out. -/
def collatzFuel : Nat → Nat → Outcome
  | 0, _ => Outcome.outOfFuel
  | fuel + 1, n =>
    if n ≤ 1 then Outcome.done 0
    else match collatzFuel fuel (collatzNext n) with
      | Outcome.done k => Outcome.done (k + 1)
      | Outcome.outOfFuel => Outcome.outOfFuel
```

`Reaches n k` says by two rules what a real step count is: at a number at most `1`, stop with `0` steps; otherwise take one step and count one more.

```lean src=chapters/09-recursion-and-specs/examples/FuelSound.lean
inductive Reaches : Nat → Nat → Prop
  | stop (n : Nat) : n ≤ 1 → Reaches n 0
  | step (n k : Nat) : ¬n ≤ 1 → Reaches (collatzNext n) k → Reaches n (k + 1)
```

:::lab proof-theater model=09-recursion-and-specs/examples/FuelSound caption="What you're looking at: a proof that the budgeted Collatz count is sound, with Lean's goals at each step. split at h is split aimed at the hypothesis h. Step with Next and Previous (or the arrow keys)."
The theorem `collatzFuel_sound` says that an answer `Outcome.done k` is a real step count. `split at h` is `split` aimed at the hypothesis `h` instead of the goal: one case per branch of the first `if` or `match` in `h`. Step to the first `split at h` and stop. Before you step past it: how many goals will it leave, and what will `h` say in each? Then do the same at the second `split at h`. Which cases close without any work?
:::

:::reveal a
Lean gives you nothing to prove it with, and the reason is in the same demo file. `#print` shows what Lean made of the definition, and `unfold` finds nothing to open:

```lean
/-- info: opaque PartialOpaque.collatzSteps : Nat → Nat -/
#guard_msgs in
#print collatzSteps

/--
error: Tactic `unfold` failed to unfold `collatzSteps` in
  collatzSteps 1 = 0
-/
#guard_msgs in
example : collatzSteps 1 = 0 := by unfold collatzSteps
```

An **opaque** constant is a name with a type and no body that proofs can see. `#eval` still runs the body, because the compiler keeps it; the logic does not. REASON shows why Lean has to work this way.
:::

:::misconception M42 src=chapters/09-recursion-and-specs/demos/PartialOpaque.lean
A `partial` function runs, but you cannot prove what it returns: inside proofs it is an opaque constant. To prove things about a recursive function that may not end, give it fuel or define it with `partial_fixpoint`; both appear in REASON.
:::

:::reveal b
The budgeted count in `demos/FuelBlind.lean` counts down a budget argument, `fuel`, and returns `none` when it reaches `0`. Run it with a larger budget, and the same start answers:

```lean
/-- info: none -/
#guard_msgs in
#eval collatzFuelBlind 100 27

/-- info: some 111 -/
#guard_msgs in
#eval collatzFuelBlind 200 27
```

So the first `none` meant "the budget ran out", not "the walk never ends". The function gives the two failures the same name, and its caller cannot tell them apart.
:::

:::misconception M66 src=chapters/09-recursion-and-specs/demos/FuelBlind.lean
A bounded search that found nothing may have run out of budget. The result type has to say which: an answer, "nothing exists", or "out of fuel".
:::

## REASON

If you picked `rfl` or `unfold` in commit a, you expected `partial` to change how Lean checks termination and nothing else. It changes what Lean knows. This lesson has three ways to run a recursion nobody can prove ends, and each one gives you a different amount to prove with.

### `partial`: it runs, and proves nothing about itself

For a `partial` definition, Lean compiles the body into a program (the *compiled code* that `#eval` runs) and gives the logic only an opaque constant. Why hide the body? Take a function that never returns. From `demos/PartialLoop.lean`:

```lean
/-- A function that never returns. Accepted, because it is `partial`. -/
partial def spin (n : Nat) : Nat := spin n + 1

/-- info: opaque PartialLoop.spin : Nat → Nat -/
#guard_msgs in
#print spin
```

The body says `spin n = spin n + 1`. No natural number is equal to itself plus one, so no function satisfies this equation. If proofs could use it, they could prove anything. `demos/FixpointRule.lean` takes the equation as a hypothesis and proves `False` from it:

```lean
theorem no_spin_equation (h : ∀ n, spin n = spin n + 1) : False := by
  have h0 := h 0
  omega
```

:::fold Write something before opening: for `collatzSteps` the equation is true for every start anyone has tried. Why can Lean not give it to you anyway?
Because Lean cannot tell an equation some function satisfies from one that no function does, and for `collatzSteps` nobody can. Some function satisfies its equation exactly when every walk reaches `1`: if `f` satisfies it, `f` drops by one at every step of a walk, and a natural number cannot drop forever. Handing you the equation would settle the Collatz problem for free. So Lean gives the equation to no `partial` definition.
:::

:::math src=https://doi.org/10.2307/2322189
Whether the walk reaches 1 from every positive start is the 3x + 1 problem, still open. Survey: J. C. Lagarias, "The 3x + 1 problem and its generalizations", *American Mathematical Monthly* 92 (1985), 3–23.
:::

And `partial` declares no axiom; `collatzSteps` depends on no axioms:

```lean
/-- info: 'PartialOpaque.collatzSteps' does not depend on any axioms -/
#guard_msgs in
#print axioms collatzSteps
```

:::deeper
Lean asks one thing of a `partial` definition: its result type must have at least one value, so that the opaque constant can stand for something. A function into `Empty`, a type with no values, is refused (`demos/PartialLoop.lean`):

```lean
/--
error: failed to compile 'partial' definition `PartialLoop.stuck`, could not prove that the type
  Nat → Empty
is nonempty.

This process uses multiple strategies:
- It looks for a parameter that matches the return type.
- It tries synthesizing 'Inhabited' and 'Nonempty' instances for the return type, while making every parameter into a local 'Inhabited' instance.
- It tries unfolding the return type.

If the return type is defined using the 'structure' or 'inductive' command, you can try adding a 'deriving Nonempty' clause to it.
-/
#guard_msgs in
partial def stuck (n : Nat) : Empty := stuck n
```

From a value of `Empty` you could prove `False`, so this check is what keeps `partial` safe. When Lean knows the result type only to be nonempty, for example a structure with `deriving Nonempty`, the opaque constant takes its stand-in value from `Classical.choice`, and its axiom list shows it (`demos/AxiomSources.lean`):

```lean
/-- info: 'AxiomSources.waitReading' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms waitReading
```
:::

Here is what `rfl` says to the theorem of commit a, `demos/PartialRfl.lean`:

```lean
theorem collatzSteps_one : collatzSteps 1 = 0 := rfl
```

:::read-the-error 09-recursion-and-specs/demos/PartialRfl
- Lean underlines `rfl`, on line {{fact 09-recursion-and-specs/demos/PartialRfl first_error_line}}. A second message, on the theorem's name, says the same in other words: the left-hand side `collatzSteps 1` "is not definitionally equal to" the right-hand side `0`.
- "has type `?m = ?m`" is what `rfl` offers, a proof that something equals itself; "is expected to have type `collatzSteps 1 = 0`" is the goal.
- The real cause is the word `partial`. `rfl` failed on `gcdSub` in {{lesson 09-03}} too, but `gcdSub` had an equation for `rw`; `collatzSteps` has none (the reveal of commit a).
- The fix is in the definition, not in the proof: a measure with `termination_by` if you have one, or the two ways below if you do not.
:::

### Fuel: a budget that makes the recursion structural

**Fuel** is an extra argument that counts down by one at every call; at `0` the function stops and reports that it is **out of fuel**. Each call is on a smaller fuel, so the recursion is structural ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane), and everything structural recursion gives you comes back: `decide` and `rfl` compute it, and induction on the fuel proves things about it.

The fuel-blind version in commit b gave two failures one name; the lab's `collatzFuel` gives each its own, through `Outcome`. With a budget of `10`, the walk from `6` gives {{fact 09-recursion-and-specs/examples/FuelSound#run10 eval}}; with `5`, it gives {{fact 09-recursion-and-specs/examples/FuelSound#run5 eval}}. `collatzFuel` has two answers. A search over a finite space has a third, *exhausted*: it looked everywhere and found nothing; the code example below has it.

What can you trust? **Soundness** ({{lesson 09-02}}): an answer the function returns is right. `collatzFuel_sound` proves it for `Outcome.done k`, and `searchUpTo_sound` for `Search.found m`, each against a description written apart from the code.

:::two-handed math name="the Collatz budget"
The theorem checks an answer against the two rules of `Reaches`, shown before the lab. It follows the fuel down: induction on `fuel`, generalizing `n` and `k`, because the recursive call changes both.

```lean
theorem collatzFuel_sound (fuel n k : Nat) (h : collatzFuel fuel n = Outcome.done k) :
    Reaches n k := by
  induction fuel generalizing n k -- @at s1
  next => cases h -- @at s2
  next fuel ih =>
    rw [collatzFuel] at h -- @at s3
    split at h -- @at s4
    · cases h -- @at s5
      exact Reaches.stop n (by assumption) -- @at s6
    · split at h -- @at s7
      · cases h -- @at s8
        exact Reaches.step n _ (by assumption) (ih _ _ (by assumption)) -- @at s9
      · cases h -- @at s10
```

With no fuel the count says `Outcome.outOfFuel`, so `h` is impossible. With fuel, the first `split at h` leaves {{fact 09-recursion-and-specs/examples/FuelSound#s4 goals_after}} cases, and the second splits the `else` case into {{fact 09-recursion-and-specs/examples/FuelSound#s7 goals_after}}. Where the recursive call ran out, `h` says `Outcome.outOfFuel = Outcome.done k`, which is impossible; in each of the other cases `cases h` fixes `k`.
:::

:::two-handed code name="the bounded search"
`searchUpTo p bound fuel n` checks `n`, `n + 1`, … up to `bound` for a number with the property `p`. It can answer three ways, so its result type has three constructors, from `examples/BoundedSearch.lean`:

```lean
/-- What a bounded search can report. -/
inductive Search where
  | found (n : Nat)
  | exhausted
  | outOfFuel
  deriving Repr, DecidableEq
```

```lean
def searchUpTo (p : Nat → Bool) (bound : Nat) : Nat → Nat → Search
  | 0, _ => Search.outOfFuel
  | fuel + 1, n =>
    if bound < n then Search.exhausted
    else if p n then Search.found n
    else searchUpTo p bound fuel (n + 1)
```

`examples/BoundedSearch.lean` looks for a number up to `30` whose square ends in the digit 7. With fuel `10` it answers {{fact 09-recursion-and-specs/examples/BoundedSearch#short7 eval}}; with `40`, {{fact 09-recursion-and-specs/examples/BoundedSearch#long7 eval}}. A version with an `Option` result says {{fact 09-recursion-and-specs/examples/BoundedSearch#blindShort7 eval}} with fuel `10` and {{fact 09-recursion-and-specs/examples/BoundedSearch#blindLong7 eval}} with `40`: the two different answers look the same. Soundness has the same shape as the Collatz budget:

```lean
theorem searchUpTo_sound (p : Nat → Bool) (bound fuel n m : Nat)
    (h : searchUpTo p bound fuel n = Search.found m) : p m = true := by
  induction fuel generalizing n -- @at b1
  next => cases h -- @at b2
  next fuel ih =>
    rw [searchUpTo] at h -- @at b3
    split at h -- @at b4
    · cases h -- @at b5
    · split at h -- @at b6
      · cases h -- @at b7
        assumption -- @at b8
      · exact ih (n + 1) h -- @at b9
```
:::

:::figure I63 caption="What you're looking at: the bounded search on the numbers from n to the bound, once per answer it can give. Shaded cells were checked; past the fuel cut, nothing is known." misread="no answer found means none exists"

Two moves carry both proofs. The first is `split at h`, from the lab; each case also gets the branch's condition as a new hypothesis. The state after the first one in `collatzFuel_sound`:

:::state 09-recursion-and-specs/examples/FuelSound@s4 after

Then `cases h` on an equation between two outcomes asks, as in {{lesson 08-06}}, how such an equation could hold. `Outcome.done 0 = Outcome.done k` forces `k` to be `0`. `Outcome.outOfFuel = Outcome.done k` can never hold, so that case closes with no work.

:::paper
Suppose the budgeted count from `n` with fuel `f` answers `done k`; we show the walk from `n` reaches a number at most `1` in `k` steps, by induction on `f`, for all `n` and `k`. With fuel `0` the count answers "out of fuel", so this case cannot happen. With fuel `f + 1`, if `n ≤ 1`, the answer is `done 0`, so `k = 0`, and the walk stops at once. Otherwise the count ran with fuel `f` from the next number. If that run answered `done j`, then `k = j + 1`; by the induction hypothesis the walk from the next number reaches a number at most `1` in `j` steps, so the walk from `n` takes `j + 1`. If that run ran out of fuel, so did this one, and this case cannot happen either.
:::

### `partial_fixpoint`: equations for answers that may never come

The third way keeps the function without a budget and gets the equation back. Read the definition as an equation, `f = body(f)`: `f` is whatever function makes both sides agree. To find one, start from the guess "`none` everywhere" and improve it by plugging it into the body, round after round; each round fills in the answers that one more unfolding reaches. A **fixed point** is a guess that the body gives back unchanged, a solution of the equation, and the **least fixed point** is where the improving guesses settle.

"Better" needs an order on answers. On `Option Nat`, `none` stands for "no answer yet" and sits below every `some`; `some a` is comparable only with itself. The body is **monotone** when a better guess for `f` never makes its output worse: a call can fill in an answer, never change one. Lean checks that each recursive call sits in a monotone position.

:::figure I909 caption="What you're looking at: top, the order on answers, none below every some and no two somes comparable. Below, three functions that satisfy findFrom's equation when the test is always false; partial_fixpoint picks the least." misread="the equation determines the function"

`demos/FixpointEquations.lean` writes the Collatz count twice. The first spelling is refused:

```lean
/--
error: Could not prove 'FixpointEquations.collatzMap' to be monotone in its recursive calls:
  Cannot eliminate recursive call `collatzMap (collatzNext n)` enclosed in
    Option.map (fun x => x + 1) (collatzMap (collatzNext n))
-/
#guard_msgs in
def collatzMap (n : Nat) : Option Nat :=
  if n ≤ 1 then some 0
  else (collatzMap (collatzNext n)).map (· + 1)
partial_fixpoint
```

The same function in a `do` block ({{lesson 02-06}}) is accepted, with its equation. `.map` is monotone too: the refusal is a limit of Lean's automatic check, which has rules for some shapes, such as a `do` step that binds a result or a branch of an `if`, and none for `Option.map`. Rule of thumb: write a recursive call as `let x ← f …` inside `do`.

```lean
/-- The step count from `n` to 1, or `none` if the walk never reaches 1. -/
def collatzOpt (n : Nat) : Option Nat :=
  if n ≤ 1 then some 0
  else do
    let k ← collatzOpt (collatzNext n)
    return k + 1
partial_fixpoint

/--
info: collatzOpt.eq_1 : ∀ (n : Nat),
  collatzOpt n =
    if n ≤ 1 then some 0
    else do
      let k ← collatzOpt (collatzNext n)
      pure (k + 1)
-/
#guard_msgs in
#check @collatzOpt.eq_1
```

The search with no budget at all is `examples/FindFirst.lean`:

```lean
def findFrom (p : Nat → Bool) (n : Nat) : Option Nat :=
  if p n then some n else findFrom p (n + 1)
partial_fixpoint
```

Like `gcdSub`, `findFrom` does not compute inside proofs, but `rw [findFrom]` steps through it one call at a time (`findFrom_bigSquare` in the same file).

:::lean src=chapters/09-recursion-and-specs/demos/FixpointRule.lean
`#print findFrom` shows an irreducible definition built with `Lean.Order.fix`, and the demo pins `rfl` refused on `findFrom bigSquare 2 = some 4`.
:::

With the equation comes a second gift, a rule for proving a property of every answer. **Partial correctness** means: if an answer comes back, it is right. Here is the rule's card, from `demos/FixpointRule.lean`:

```lean src=chapters/09-recursion-and-specs/demos/FixpointRule.lean
/--
info: findFrom.partial_correctness : ∀ (p : Nat → Bool) (motive : Nat → Nat → Prop),
  (∀ (findFrom : Nat → Option Nat),
      (∀ (n r : Nat), findFrom n = some r → motive n r) →
        ∀ (n r : Nat), (if p n = true then some n else findFrom (n + 1)) = some r → motive n r) →
    ∀ (n r : Nat), findFrom p n = some r → motive n r
-/
#guard_msgs (whitespace := lax) in
#check @findFrom.partial_correctness
```

Read it in parts. `motive n r` is the property you want for input `n` and answer `r`. The last line is the payoff: whenever `findFrom p n = some r`, the property holds. The middle is what you must prove for it. Inside, `findFrom` is a bound name, a stand-in for any function, not the real `findFrom`: suppose this stand-in has the property for all its answers; then one unfolding of the body, with the stand-in in place of the recursive call, has the property too. You prove one step, and the rule does the rest.

```lean
theorem findFrom_sound (p : Nat → Bool) (n m : Nat) (h : findFrom p n = some m) :
    p m = true := by
  apply findFrom.partial_correctness p (fun _ r => p r = true) _ n m h -- @at p1
  intro f ih k r hk -- @at p2
  split at hk -- @at p3
  · cases hk -- @at p4
    assumption -- @at p5
  · exact ih (k + 1) r hk -- @at p6
```

The `apply` line fills the rule in. The motive `fun _ r => p r = true` reads "for input `n` and answer `r`, `p r = true`"; the input is not needed, so it is `_`. The next `_` is the step the rule asks for: a hole that Lean leaves as a goal. `n m h` fill in the last line. What is left after `apply` is exactly that step:

:::state 09-recursion-and-specs/examples/FindFirst@p1 after

`intro f ih k r hk` names its parts. `f` is the stand-in, which the goal still calls `findFrom` until `intro` renames it. `ih` says every answer of `f` has the property. `k` is the input of this unfolding and `r` its answer. `hk` says that one unfolding of the body, with `f` for the recursive call, returned `some r`. `split at hk` takes its `if` apart: either `p k` was true and `r` is `k`, or the answer came from `f`, and `ih` covers it.

Axiom lists differ between the two files of this lesson, because of the definition style. `partial_fixpoint` builds its function with `Lean.Order.fix`, and `demos/AxiomSources.lean` pins what that depends on:

```lean
/-- info: 'Lean.Order.fix' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Order.fix
```

So every `partial_fixpoint` definition, and every proof that mentions one, depends on all three: the fixpoint file's list is {{fact 09-recursion-and-specs/examples/FindFirst axioms}}. The fuel file's theorem depends on no axioms; its `#print axioms` line pins that. These are Lean's standard axioms, and harmless. Tactics such as `omega` and some library definitions also add `propext` and `Quot.sound`, and some library code, `String.toNat?` for example, adds `Classical.choice`. An axiom list matters when it shows `sorryAx`, the mark of an unfinished proof, or an axiom you declared yourself.

:::deeper
What does `none` mean for `findFrom`? Not "out of fuel": there is no fuel. For `findFrom`, whose body never returns `none`, a `none` stands for "the recursion never finishes", and the same file proves it for a search that never finds anything:

```lean
theorem findFrom_never (n : Nat) : findFrom (fun _ => false) n = none := by
  cases hr : findFrom (fun _ => false) n with -- @at n1
  | none => rfl
  | some r =>
    have hp := findFrom_sound (fun _ => false) n r hr -- @at n2
    cases hp -- @at n3
```

`cases hr : e` splits on the value of the expression `e`, one case per constructor, and keeps the equation `hr : e = …` for that case. In the `some r` case, `findFrom_sound` says `r` passes a test that nothing passes. The compiled program for that search calls itself on `n + 1` forever, and nothing about `partial_fixpoint` proves that any call finishes.

Why is `partial_correctness` needed at all, when the equation is a theorem? With a test that is always false, the equation `findFrom.eq_1` says only that the answer from `n` equals the answer from `n + 1`. The function that is `none` everywhere satisfies that, and so does the function that is `some 5` everywhere; `demos/FixpointRule.lean` checks both. So the equation alone cannot prove `findFrom_never`. `partial_fixpoint` picks the least solution, the one with the fewest answers (figure I909), and `partial_correctness` is what tells your proofs so.
:::

### The five ways, side by side

All five run under `#eval`; they differ in what a proof gets, the prove lane of figure I908 in {{lesson 09-03}}.

| Definition | Lean asks for | `rfl`, `decide`, `rw` | What you can prove |
|---|---|---|---|
| structural | nothing | both | facts about every result |
| measure, `termination_by` | a decrease proof | `rfl` no by default; `rw` yes | facts about every result |
| `partial` | a value of the result type | neither | nothing about its results |
| fuel | nothing (structural) | both | facts about its answers; "out of fuel" proves nothing |
| `partial_fixpoint` | monotone calls (here, an `Option` result) | `rfl` no; `rw` yes | facts about answers that come back |

:::not-proved
`collatzFuel_sound` says that a `done k` answer is a real step count, by the rules of `Reaches`: `k` steps to a number at most `1`. An `outOfFuel` answer proves nothing, and `findFrom_sound` says nothing about `none`. No theorem here says that the walk from every start reaches `1`, that a given budget is enough, or that any search finishes; the Collatz problem is still open. `Reaches` is trusted as the meaning of "step count". The fuel file's theorem depends on no axioms, as its `#print axioms` line pins; the fixpoint file depends on {{fact 09-recursion-and-specs/examples/FindFirst axioms}}. The kernel is the trusted base.
:::

:::from-code
Fuel is a timeout that the type admits. Production code has the same choice: a call with a deadline returns "done", "failed" or "timed out", and a retry loop needs the third to decide whether to retry. A model checker with a depth bound reports "no violation up to depth d", never "safe", unless it exhausted the state space; that is figure I63, and chapter 26 builds one.
:::

:::from-math
`partial_fixpoint` takes the least fixed point of the body, in the order where `none` (undefined) sits below every `some`. That is the standard meaning of a recursive program that may not terminate, from Kleene's first recursion theorem and Scott's domain theory. `partial_correctness` is fixpoint induction, also called Scott induction, for properties of the `some` answers. In a chain-complete partial order (the flat order on `Option` is one), a monotone map has a least fixed point; that theorem is why Lean checks monotonicity. Lean's reference manual describes the construction in its chapter on recursive definitions (https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/). Whether every Collatz walk reaches `1` remains open (Lagarias 1985, cited in {{lesson 09-03}}).
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/FuelSound.lean` and put the cursor at the end of the second `split at h` line (line {{fact 09-recursion-and-specs/examples/FuelSound#s7 line}}). Before you look, say how many goals it leaves and what the new hypothesis says about the recursive call in each. Then compare:

:::state 09-recursion-and-specs/examples/FuelSound@s7 after

Now break the `example` at the end of the file on purpose: change the budget in `collatzFuel_sound 10 6 8 (by decide)` from `10` to `5`, read what `decide` says, and change it back.

:::fold Write something before opening: what will `decide` say with a budget of `5`?
`demos/FuelTooSmall.lean` pins it:

```lean src=chapters/09-recursion-and-specs/demos/FuelTooSmall.lean
/--
error: Tactic `decide` proved that the proposition
  collatzFuel 5 6 = Outcome.done 8
is false
-/
#guard_msgs in
example : collatzFuel 5 6 = Outcome.done 8 := by decide
```

`collatzFuel` is structural, so `decide` runs it: with five steps of budget the count says `Outcome.outOfFuel`, not `Outcome.done 8`. The soundness theorem never sees a false answer; its hypothesis is what fails.
:::

Then run this lesson's checks from the repository root:

```sh
./prove check 09-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 09-recursion-and-specs/examples/FuelSound

## PRACTICE

The Warm-up finishes the `stop` case of the soundness proof and asks two budgets what they say about the walk from `12`. The Core gives you a complete model and a change. In the code variant, a new promise about the bounded search: a found number is never past the bound. In the math variant, a new walk, halving down to `1`, whose rules state their conditions in a different form. The read-the-state item has you read what each `split at h` leaves, then prove a small fact with the same moves.

- Warm-up `09-04-ex1` in the browser: {{live 09-recursion-and-specs/exercises/04-ex1-what-the-budget-says/BudgetFacts}}
- Core `09-04-ex2` in the browser: {{live 09-recursion-and-specs/exercises/04-ex2-the-search-stays-in-bounds/SearchBound}}
- Core `09-04-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/04-ex2m-halving-down-to-one/HalveSound}}

Do either Core variant; both count.

The AI item `09-ai1` (off the clock) is an assistant's proof about a `partial` function. Judge it with what this lesson taught.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-04, about the Core exercise you did (`09-04-ex2` or `09-04-ex2m`).

Compare your answers with "09-04 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-04-a
q: `demos/PartialOpaque.lean` pins Lean's message for `unfold collatzSteps` on the goal `collatzSteps 1 = 0`: "Tactic `unfold` failed to unfold `collatzSteps`". An assistant summarises: "Lean cannot unfold partial definitions because they might not terminate, so you need termination_by." Is the summary accurate?
a: Right about why, wrong about the fix. A function that might not terminate can have an equation that no function satisfies, such as `spin n = spin n + 1`, and proofs that could use it would prove `False`; so the body is hidden. But `termination_by` is only one fix, and only when you have a measure. For the Collatz walk nobody has one, and fuel or `partial_fixpoint` are the fixes that remain.
```

```card
id: 09-04-b
q: Why must a fuel function's result say `outOfFuel` instead of returning `none`?
a: Because `none` would mean both "there is no answer" and "the budget ran out", and only the first is a fact about the input. With `outOfFuel` the caller knows to raise the budget, and soundness about the other answers stays meaningful (figure I63).
```
