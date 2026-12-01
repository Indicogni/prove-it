---
id: 10-03
title: "`grind`"
minutes: 38
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [grind]
constructs: [attr-grind]
requires: []
lens: both
lab: proof-theater
lab_model: 10-automation/examples/ClampBackoff
figures: [I66, I66b]
recall: [08-05-b, 10-02-a, 07-02-b]
skills: [evidence, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 08-05}} on splitting a goal along the branches of a function, one from {{lesson 10-02}} on what a decider can and cannot see, and one from {{lesson 07-02}} on rewriting with an equation. This lesson leans on all three: `grind` splits branches, it fails in readable ways, and at its centre is an idea about equations.

## COMMIT

{{lesson 10-02}} drew the territory of {{tactic omega}} and {{tactic decide}}. Here is a goal at its edge. The function `f` is any function from natural numbers to natural numbers; you know nothing else about it.

```commit
id: a
kind: choice
prompt: From `h1 : a = b` and `h2 : f b = c`, where `f : Nat → Nat` is any function, prove `f a = c`. Of `omega`, `decide`, `simp_all` and `grind`, which close it?
choice: x | `omega`, because it is a statement about natural numbers. | misc=omega-sees-functions
choice: y | `decide` and `omega`: every value involved is a natural number. | misc=M45
choice: z | `simp_all` and `grind`, and neither `omega` nor `decide`. | correct
choice: w | None of the four: nothing is known about `f`, so `f a` cannot be linked to `f b`. | misc=congruence-needs-f
feedback: x | `omega` reads `+`, `≤`, numerals and the hypotheses that use them. A term it cannot read, such as `f a`, becomes an unknown number of its own, an atom. `f a` and `f b` are two atoms with no link between them, even when `a = b`.
feedback: y | `decide` needs a closed question: no free variables, so that it can compute the answer. Here `a`, `b`, `c` and `f` are free variables, and {{lesson 10-02}} showed `decide` refusing such a goal before it computes anything.
feedback: z | Right. `simp_all` ({{lesson 10-01}}) rewrites `a` into `b` everywhere and then uses `h2`. `grind` gets there another way, which REASON opens. `omega` sees two unrelated atoms, and `decide` refuses the free variables.
feedback: w | Equal inputs give equal outputs for every function, whatever it computes: that is what `=` means. No fact about `f` is needed, and two of the four tactics use exactly that rule.
```

The chapter's retry policy has a clamp, `clampBackoffMs`, which keeps a raw delay between a minimum and a maximum. Here is its definition, from `examples/ClampBackoff.lean`; you will meet it again in the lab:

```lean src=chapters/10-automation/examples/ClampBackoff.lean
def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
  if rawMs < minMs then
    minMs
  else if maxMs < rawMs then
    maxMs
  else
    rawMs
```

A bare `grind`, told nothing about the clamp, is asked for its upper bound, `clampBackoffMs rawMs minMs maxMs ≤ maxMs`, given `hValid : minMs ≤ maxMs`. It fails, and its report ends with this block (`demos/GrindBlackBox.lean`):

```lean src=chapters/10-automation/demos/GrindBlackBox.lean
  [cutsat] Assignment satisfying linear constraints
    [assign] rawMs := 2
    [assign] minMs := 0
    [assign] maxMs := 0
    [assign] clampBackoffMs rawMs minMs maxMs := 1
```

```commit
id: b
kind: choice
prompt: What do these values show?
choice: x | A real input that breaks the bound: at these values the clamp returns more than `maxMs`. | misc=failure-means-false
choice: y | Values from a picture in which the clamp is an unknown function that may return anything. | correct
choice: z | `grind` ran out of rounds before it reached the clamp's branches, so the values are a guess. | misc=grind-out-of-rounds
choice: w | `grind` left out the hypothesis `minMs ≤ maxMs`, so these values are allowed to break it. | misc=grind-ignores-hypotheses
feedback: x | Compute the real clamp at these inputs before you believe it. A failure says only that this tactic, with what it was given, found no proof. In {{lesson 10-02}}, `decide` failed on `¬ Prime 91` until you wrote `unfold Prime`: the claim was true all along.
feedback: y | Right. A definition is a name until something unfolds it. The reveal computes the real clamp at these inputs.
feedback: z | A report says when `grind` hit a limit, in a block of its own, and this one has no such block. The values satisfy every linear fact `grind` had; the trouble is a fact it never had.
feedback: w | `grind` puts every hypothesis on its board, and these values respect it: `minMs` and `maxMs` are both 0. What `grind` lacked was the definition. `grind`, `simp` and `omega` treat your definitions as opaque unless told.
```

## LAB

:::lab proof-theater model=10-automation/examples/ClampBackoff caption="What you're looking at: the clamp's bounds proved twice, by fun_cases with omega in each case, and by one grind call. Step with Next and Previous (or the arrow keys)."
Step through `clampBackoffMs_in_bounds` first. How many goals does `fun_cases` leave, and which fact about the inputs does each goal add? Then step through `clampBackoffMs_in_bounds_grind`, which has a single step. Before you read on, write down what `grind` had to be told in order to do the same work.
:::

:::reveal a
`simp_all` and `grind`, and neither `omega` nor `decide`. Here is what `./prove check` prints for `demos/OmegaCongruence.lean`, which gives the goal to `omega`:

{{output 10-automation/demos/OmegaCongruence}}

Read the `where` lines. `omega` named `b` and `c` as unknowns, and named `f a` as a third unknown, `g`. Nothing links `g` to `f b`: to `omega`, `f a` is any number at all. `decide` fails before it starts, because the goal has variables in it (`demos/DecideFreeVars.lean`, {{lesson 10-02}}).

The two that close it are in `demos/GrindCongruence.lean`:

```lean
theorem by_grind (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  grind

theorem by_simp_all (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  simp_all
```

{{tactic simp_all}} ({{lesson 10-01}}) rewrites `a` to `b` everywhere and then uses `h2`. `grind` does something different, and REASON is about what.
:::

:::reveal b
They come from a picture in which the clamp is unknown: `grind` was not told its definition. Compute the real clamp at those inputs: `2` is not below `0`, and `2` is above `0`, so the clamp returns `maxMs`, which is `0`, not `1`. The values break the claim only in `grind`'s picture, where `clampBackoffMs` is an unknown function that may return anything. In the lab, the call `grind [clampBackoffMs]` names the definition, and the same bound goes through. (`[cutsat]` is the name of `grind`'s engine for linear arithmetic.)
:::

## REASON

If you picked "`omega`: it is a statement about natural numbers", you expected `omega` to know that a function gives equal outputs for equal inputs. It does not. To `omega`, `f a` and `f b` are two unrelated atoms. The step you need is not arithmetic; it is about equality itself.

### The whiteboard

`grind`'s docstring, the documentation comment in Lean's source, describes it with a picture: "Picture a virtual whiteboard". The [reference manual's chapter on `grind`](https://lean-lang.org/doc/reference/4.36.0/The--grind--tactic/) says more. Every fact `grind` learns goes on the board. Terms known to be equal go into one group, which this course calls a **bucket**. Several engines read the board and add to it. Four of them matter here. And `grind` works by contradiction: it adds the negation of the goal to the board and hunts for a clash.

:::familiar math
The buckets are the equivalence classes of the smallest congruence relation that contains the hypotheses: the smallest equivalence relation on the terms that includes every given equation and relates `f s` to `f t` whenever it relates `s` to `t`.
:::

**Congruence closure** is the rule "equal inputs give equal outputs", applied until nothing changes. Take the commit's goal. The facts `a = b` and `f b = c` put `a` and `b` in one bucket, and `f b` and `c` in another. The term `f a` starts alone. Now `f a` and `f b` apply the same function to arguments in the same bucket, so they must be equal, and `f a` joins the bucket of `f b`. The goal `f a = c` asks whether `f a` and `c` are in one bucket. They are, and `grind` has the negated goal `f a ≠ c` on the board, so that is a clash: the goal is closed. No lemma was involved.

:::familiar math
This is the substitution rule for equality: from `a = b`, conclude `f a = f b`. In {{lesson 07-02}} you applied it by hand, with `congrArg`. Congruence closure applies it to every pair of terms on the board, as often as it can, without being asked.
:::

:::figure I66 caption="What you're looking at: the whiteboard in three frames. The facts and the negated goal fill the buckets, equal inputs pull f a into the bucket of f b, and the clash with the negated goal closes it." misread="`grind` tries every lemma"

The rule reaches through layers. In `demos/GrindCongruence.lean`, `grind` also proves `g (f a) = g (f b)` from `a = b`: first `f a` and `f b` share a bucket, then so do `g (f a)` and `g (f b)`.

:::fold Write something before opening: why can't omega do this, even though f a = c is an equation between numbers?
Because `omega` reasons about linear arithmetic over the atoms it is given, and it never looks inside an atom. `f a` and `f b` are different atoms. To link them it would need the rule about functions, and that rule is not arithmetic. `grind` has a separate engine for it.
:::

**E-matching** is how `grind` uses a fact with a "for all" in it, such as `hf : ∀ n, f (n + 1) = f n + 2`. It cannot write every instance on the board; there are infinitely many. So it takes parts of the fact, such as `f (n + 1)`, as **patterns** with a hole for `n`, and fires the fact on every term on the board that matches one of them, writing the instance it gets. Matching works up to the buckets and up to numerals: `f 1` matches with `n := 0`, because `1` equals `0 + 1`, and `f 3` matches with `n := 2`. Each instance puts new terms on the board, and they can match in turn, a cascade:

:::figure I66b caption="What you're looking at: e-matching on three steps of two. Round one fires two patterns on f 3 and f 0, round two on new terms; three instances clash with the negated goal, so the goal closes." misread="e-matching stops when it has the instances the goal needs"

`grind` runs the cascade in rounds, and stops when the goal closes or when it reaches a bound on the rounds (the reference manual lists its limits). Without a bound, `hf` could write new terms forever, as the two `double` lemmas of {{lesson 10-01}} kept rewriting.

**The arithmetic solver** handles linear facts over `Nat` and `Int`, the territory of `omega`. It also multiplies out polynomial expressions, which `omega` does not: `grind` proves `(x + y) * (x + y) = x * x + 2 * x * y + y * y`, and `omega` fails on it with the products as atoms (`demos/GrindPolynomial.lean`). **Case splits** handle `if … then … else` and "or": `grind` tries each branch in turn.

### Same shape, two worlds

The backoff clamp and three steps of two each need the engines together: a definition or a rule to unfold, then arithmetic.

:::two-handed code name="the backoff clamp"
The clamp from the lab, and its bounds proved by cases:

```lean
theorem clampBackoffMs_in_bounds (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  fun_cases clampBackoffMs rawMs minMs maxMs -- @at c1
  · omega -- @at c2
  · omega -- @at c3
  · omega -- @at c4
```

{{tactic fun_cases}} ({{lesson 08-05}}) makes one goal per branch of the definition, and each goal holds that branch's condition as a hypothesis. In each goal the bounds are linear facts, and `omega` closes them. The same statement in one call:

```lean
theorem clampBackoffMs_in_bounds_grind (rawMs minMs maxMs : Nat) (hValid : minMs ≤ maxMs) :
    minMs ≤ clampBackoffMs rawMs minMs maxMs ∧ clampBackoffMs rawMs minMs maxMs ≤ maxMs := by
  grind [clampBackoffMs] -- @at g1
```

Naming `clampBackoffMs` puts its defining equation in play. E-matching fires it on the clamp term, the case split takes the two `if`s apart, and the arithmetic solver closes each branch. That is the hand proof's three cases, done on the board.
:::

:::two-handed math name="three steps of two"
A sequence `f` goes up by two at every step: `hf : ∀ n, f (n + 1) = f n + 2`. Then three steps from the start add six. Specialise the rule three times and hand the result to `omega`, and it fails. The pinned report, in `demos/ProgressionAtoms.lean`, ends with its list of unknowns:

```lean src=chapters/10-automation/demos/ProgressionAtoms.lean
where
 a := ↑(f 0)
 b := ↑(f 1)
 c := ↑(f 2)
 d := ↑(f 3)
-/
#guard_msgs in
example (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  have h1 := hf 0
  have h2 := hf 1
  have h3 := hf 2
  omega
```

`hf 0` says `f (0 + 1) = f 0 + 2`, not `f 1 = f 0 + 2`. `omega` does not compute inside the argument of `f`, so `f (0 + 1)` and `f 1` are different atoms to it, and the three equations never meet the goal.

`grind` proves the statement from the rule alone:

```lean
theorem three_steps (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  grind
```

`demos/GrindInstances.lean` turns on a trace option, which makes a tactic print what it does, here each instance that e-matching writes, and pins the list:

```lean src=chapters/10-automation/demos/GrindInstances.lean
trace: [grind.ematch.instance] hf: f (0 + 1) = f 0 + 2
[grind.ematch.instance] hf: f (3 + 1) = f 3 + 2
[grind.ematch.instance] hf: f (2 + 1) = f 2 + 2
[grind.ematch.instance] hf: f (4 + 1) = f 4 + 2
[grind.ematch.instance] hf: f (1 + 1) = f 1 + 2
```

The first instance in the trace is at `0`, and `f 0` does not have the form `f (n + 1)`. The reason: `grind` picks more than one pattern from `hf`, including the right side's `f n`, so any application of `f` fires the rule (figure I66b).

The instances come in two rounds. The first fires on the goal's own terms: `f 3` matches `f (n + 1)` with `n := 2` and `f n` with `n := 3`, and `f 0` matches `f n` with `n := 0`. That writes the instances at `2`, `3` and `0`, which bring `f 2`, `f 4` and `f 1` onto the board. The second round fires on those and writes the instances at `1` and `4`. Now `f 3 = f 2 + 2`, `f 2 = f 1 + 2` and `f 1 = f 0 + 2` are on the board, and the arithmetic engine finds the clash with the negated goal. The run ends there because the goal closed, not because of the limit on rounds. The instances at `3` and `4` do not help: `grind` writes every match it finds.
:::

:::fold Write something before opening: in three steps of two, omega's report lists f 0, f 1, f 2 and f 3, but no f (0 + 1). Where did that atom go?
`omega` used each `h` to eliminate its `f (k + 1)` atom, so those atoms never reach the report. What is left is the goal's `f 3` and `f 0`, and the right sides `f 1` and `f 2` of the hypotheses, and no equation links them to `f 3`.
:::

:::deeper Which patterns did grind choose for hf?
`demos/GrindRounds.lean` (read-only: it uses a `grind` option this course does not teach) allows a single round, so `grind` stops after the first. Its report lists the patterns `grind` chose for `hf`:

```lean src=chapters/10-automation/demos/GrindRounds.lean
  [ematch] E-matching patterns
    [thm] hf: [f (@HAdd.hAdd `[Nat] `[Nat] `[Nat] `[instHAdd] #0 `[1])]
    [thm] hf: [f #0]
    [thm] hf: [f (#0 + 1)]
```

Besides `f (n + 1)`, one pattern is `f #0`: any application of `f`. On `f 3` it fires with `n := 3`, which writes `f (3 + 1) = f 3 + 2`. The report also says why it stopped:

```lean src=chapters/10-automation/demos/GrindRounds.lean
  [limits] Thresholds reached
    [limit] maximum number of E-matching rounds has been reached, threshold: `(ematch := 1)`
```
:::

The same repair by hand: {{tactic simp}} rewrites `0 + 1` to `1` inside the three hypotheses, and then `omega` sees the same atoms in the hypotheses and in the goal. Here are the hypotheses before and after `simp at h1 h2 h3`:

:::state 10-automation/demos/ProgressionAtoms@p1 both

### Telling `grind` what it may use

`grind` does not unfold your definitions on its own, and it does not search the library for a lemma you need. It uses the facts in the goal and its hypotheses, its built-in engines, and a set of lemmas, much as `simp` has a simp set ({{lesson 10-01}}): the library's lemmas tagged `@[grind]`, plus those you name or tag. So `grind` does not "try every lemma": only lemmas in its set take part, each when a term on the board matches one of its patterns. There are three ways to let `grind` use your definition `f`:

1. Name it in the call: `grind [f]`. This is what the lab did with `grind [clampBackoffMs]`.
2. Tag the definition with the attribute `@[grind]`, read "tagged grind". From then on, every later `grind` call may use it.
3. Prove a lemma about `f` once and tag the lemma, or name it in the call. Then `grind` can use what the lemma says about `f`; it still does not unfold `f`.

`demos/GrindAnnotated.lean` uses the second way, and then a bare `grind` proves the bounds:

```lean
@[grind] def clampBackoffMs (rawMs minMs maxMs : Nat) : Nat :=
```

`grind only [f]` is to `grind` what `simp only` is to `simp`: besides the facts in the goal and its built-in engines, it uses exactly the lemmas you list. A tag says "use this whenever its pattern appears on the board". The attributes you may see sprinkled through other Lean code, `@[grind]` and its variants, are this kind of hint, and now you can read them.

### Reading a `grind` failure

When `grind` fails, it prints what it has on the board. Two pinned reports show you how to read one.

`grind` works by contradiction, as the whiteboard showed. So the first block, the asserted facts, holds your hypotheses and the negation of the goal. In `demos/GrindBlackBox.lean`, the goal `clampBackoffMs rawMs minMs maxMs ≤ maxMs` became its negation over `Nat`:

```lean src=chapters/10-automation/demos/GrindBlackBox.lean
  [facts] Asserted facts
    [prop] minMs ≤ maxMs
    [prop] maxMs + 1 ≤ clampBackoffMs rawMs minMs maxMs
```

The last block, the assignment, lists values that satisfy every linear fact on the board. You read it in one of two ways.

- **A black box.** The assignment gives a function call, `clampBackoffMs rawMs minMs maxMs := 1`, a value the real function would not return at those inputs (reveal b computed it). Tell `grind` the definition.
- **A real counterexample.** `demos/GrindMissingHyp.lean` names the definition but drops the hypothesis `minMs ≤ maxMs`. The equivalence classes are the buckets: the clamp has joined `minMs`, so `grind` is in the branch where `rawMs < minMs`. The e-matching block shows the pattern it watched, the clamp applied to three holes, `#2 #1 #0`; the lemma is the defining equation Lean made from the definition.

```lean src=chapters/10-automation/demos/GrindMissingHyp.lean
  [eqc] Equivalence classes
    [eqc] {minMs, clampBackoffMs rawMs minMs maxMs}
```

```lean src=chapters/10-automation/demos/GrindMissingHyp.lean
  [ematch] E-matching patterns
    [thm] clampBackoffMs.eq_1: [clampBackoffMs #2 #1 #0]
```

Its assignment:

```lean src=chapters/10-automation/demos/GrindMissingHyp.lean
  [cutsat] Assignment satisfying linear constraints
    [assign] rawMs := 0
    [assign] minMs := 1
    [assign] maxMs := 0
    [assign] clampBackoffMs rawMs minMs maxMs := 1
```

Compute it: `0` is below `1`, so the clamp returns `minMs`, which is `1`, and `1` is above `maxMs`. These inputs are real. Nobody asked for a minimum above the maximum, so the statement was missing its hypothesis, the input nobody tested, as with the clamp of {{lesson 00-02}}. Fix the statement.

The annotated error of this lesson is the shorter one, the `omega` failure from the first commit:

:::read-the-error 10-automation/demos/OmegaCongruence
- Lean underlines the `omega` line, line {{fact 10-automation/demos/OmegaCongruence first_error_line}} of the file.
- "a possible counterexample may satisfy the constraints" lists inequalities over letters, and the `where` lines say what each letter stands for. `g := ↑(f a)` is an atom; the arrow `↑` is read "cast", from `Nat` into `Int`, where `omega` works.
- The cause: `e - g ≥ 1` says that `c` is above `f a`, one way for the goal to fail, and nothing in the list forbids it. The fact `f b = c` cannot help, because `omega` does no reasoning about functions: `f a` and `f b` are unrelated atoms to it, and the "counterexample" exists only in its picture.
- The fix: a tool with congruence closure, `grind`, or `simp_all`, which rewrites `a` into `b`.
:::

:::paper
Assume `minMs ≤ maxMs`. By the definition of the clamp there are three cases. If `rawMs < minMs`, the clamp is `minMs`, and `minMs ≤ minMs ≤ maxMs`. If not, and `maxMs < rawMs`, the clamp is `maxMs`, and `minMs ≤ maxMs ≤ maxMs`. Otherwise `minMs ≤ rawMs ≤ maxMs`, and the clamp is `rawMs`. In every case the clamp lies between `minMs` and `maxMs`.
:::

:::not-proved
`clampBackoffMs_in_bounds_grind` says that for every input, the clamp stays between `minMs` and `maxMs` when `minMs ≤ maxMs`. `grind` built a proof term that the kernel checked, and the example file depends on {{fact 10-automation/examples/ClampBackoff axioms}}. The proof by cases and `omega` depends on the same axioms (pinned below). The theorem does not establish that callers pass `minMs ≤ maxMs`, that the deployed retry loop calls this function, or anything about time.
:::

`demos/AutomationAxioms.lean` pins the axiom list of each proof, printed with the file's namespace in front. The axioms come from library lemmas that `omega` and `grind` use in the proofs they build, not from the clamp ({{lesson 03-03}} introduced `#print axioms`).

```lean
/-- info: 'AutomationAxioms.in_bounds_by_cases' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms in_bounds_by_cases

/-- info: 'AutomationAxioms.in_bounds_by_grind' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms in_bounds_by_grind
```

:::from-code
`grind` is built like the SMT solvers inside program verifiers: an e-graph (the buckets) shared by theory solvers for equality, arithmetic and case splits. The buckets are a union-find structure, plus a table of function applications, so merging `a` with `b` triggers the merge of `f a` with `f b`. One difference matters for trust. Such a solver answers "unsat", and the verifier usually trusts its code; `grind` builds a proof term, and Lean's kernel checks it. `@[grind]` adds an entry to the index of patterns that e-matching watches, a hint about when a fact is worth instantiating.
:::

:::from-math
Congruence closure decides whether a finite set of equations and disequations between terms without variables, built from uninterpreted function symbols, is consistent; with case splits on top, that decides the quantifier-free theory of equality. Sources: Nelson and Oppen, "Fast decision procedures based on congruence closure" (JACM 27(2), 1980), and Downey, Sethi and Tarjan, "Variations on the common subexpression problem" (JACM 27(4), 1980). E-matching, which instantiates universally quantified facts by pattern, is a heuristic and is not complete; with quantifiers, first-order validity is undecidable (Church, Turing), so no procedure settles every such goal. `CONCEPTS.md` (10-03) has the references.
:::

## IN YOUR EDITOR

Open `chapters/10-automation/examples/ClampBackoff.lean` and put the cursor at the end of the `fun_cases` line. The Infoview shows the three cases, each with its branch condition as an unnamed hypothesis (the dagger `✝` marks a name you cannot type):

:::state 10-automation/examples/ClampBackoff@c1 after

Now delete `[clampBackoffMs]` from the `grind` call at the end of the file, and read the report in the Infoview: find the assignment block, and decide whether its values are real or a black box. Then put the name back.

For the math lens, open `chapters/10-automation/demos/ProgressionAtoms.lean` and put the cursor at the end of the line `simp at h1 h2 h3`. Compare the three hypotheses with the goal: which atoms do they now share? Then delete that line and read `omega`'s report on the line below: which atoms does it list?

Run this lesson's checks from the repository root:

```sh
./prove check 10-03
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 10-automation/examples/ClampBackoff

## PRACTICE

**Warm-up** (`10-03-ex1`, about 5 minutes): the clamp's lower bound with `grind`, told what it needs. In your browser: {{live 10-automation/exercises/03-ex1-tell-grind-the-definition/ClampLower}}

**Core, code** (`10-03-ex2`, about 8 minutes): the next delay of the retry schedule is never shorter than the previous one, while the previous one is within the maximum. In your browser: {{live 10-automation/exercises/03-ex2-the-next-delay/NextBackoff}}

<!-- lint-allow: number reason=minutes of practice, not a count of goals or steps -->
**Core, math** (`10-03-ex2m`, about 8 minutes): two steps of the progression from anywhere, and `k` steps from the start. In your browser: {{live 10-automation/exercises/03-ex2m-steps-of-a-progression/Progression}}

Do either Core variant; both count. Off the clock: **read the proof state** (`10-03-st`, about 6 minutes), the values in two more `grind` reports.

:::exercises

## EXPLAIN IT

Open `chapters/10-automation/NOTES.md` (run `./prove notes 10` first if it does not exist yet) and answer the three prompts under "10-03" ("What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it", "What this proof does not establish") about the Core exercise you did (`10-03-ex2` or `10-03-ex2m`). Under "What this proof does not establish", say what `grind` was told, and what it was not.

Compare your answers with "10-03 check your explanation" in `chapters/10-automation/HINTS.md`.

## CARDS

```card
id: 10-03-a
q: `grind` fails on `clampBackoffMs rawMs minMs maxMs ≤ maxMs` and its report assigns `clampBackoffMs rawMs minMs maxMs := 1` with `maxMs := 0` (`demos/GrindBlackBox.lean`). An assistant summarises: "grind found a real input where the clamp exceeds the maximum." Is the summary accurate?
a: No. grind was not told the definition, so the function was an unknown to it; the values break only grind's picture. Name the definition (`grind [clampBackoffMs]`) and it proves the bound.
```

```card
id: 10-03-b
q: Name three ways to let `grind` use your definition `f`.
a: Name it in the call (`grind [f]`), tag the definition `@[grind]`, or prove a lemma about `f` once and tag that lemma (or name it in the call).
```
