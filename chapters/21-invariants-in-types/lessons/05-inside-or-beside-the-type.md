---
id: 21-05
title: Inside or beside the type
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 21-invariants-in-types/examples/PoolCap
figures: [I76, I2104]
recall: [07-03-a, 21-04-a, 21-02-b]
skills: [abstraction, adversarial-inputs]
milestone: 6
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `rw [h] at s` does to `s` when the goal still mentions it ({{lesson 07-03}}); where the invariant in a structure's proof field is checked and what the compiled program keeps of it ({{lesson 21-04}}); and how to check an assistant's summary of a rewrite that failed ({{lesson 21-02}}). The first matters most today: this lesson meets `s✝` again, in a setting where it is harder to avoid.

## COMMIT

The edge service keeps a **connection pool**: a set of open connections to its database, handed to requests and taken back when they finish, because opening a new connection for every request is slow. Its size is fixed in the configuration, so this lesson writes the pool with its capacity in its type:

```lean
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap
```

`inUse` counts the connections handed out, and `fits` is the proof that there are at most `cap` of them, as with the split of {{lesson 21-04}}. `Pool` takes `cap` as an argument, so `Pool 3` and `Pool 8` are different types.

The capacity is not known when Lean checks the file. When the service starts, it reads a number from its configuration, say 8, and calls `startPool` with it (`examples/PoolInside.lean`):

```lean
def startPool (cap : Nat) : Pool cap := ⟨0, by omega⟩
```

Lean checked that body once, for every `cap`. The call returns a value of type `Pool 8`: a type that mentions a number read while the program runs. A type that mentions a value, as `Pool cap` mentions `cap`, is said to **depend** on that value, as in the dependent `if` of {{lesson 21-01}}, whose branch types mention the condition.

```commit
id: a
kind: choice
prompt: You hold `pool : Pool cap` and `h : cap = 3`, and the goal is `pool.inUse ≤ 3`. You run `rw [h] at pool`. What does the context hold afterwards?
choice: x | One `pool : Pool 3`: `rw … at` edits the hypothesis in place. | misc=M29
choice: z | An error: the type of `pool` mentions `cap`, and `rw` refuses to rewrite it. | misc=rw-at-refuses-index
choice: y | Two pools: the old `pool : Pool cap`, which the goal mentions, and a new `pool : Pool 3`. | correct
feedback: x | `rw … at pool` never edits `pool`. It builds a new hypothesis with the rewritten type, and removes the old one only when nothing else mentions it ({{lesson 07-03}}). Here the goal `pool.inUse ≤ 3` mentions the old pool, so it stays.
feedback: z | `rw … at pool` succeeds: rewriting the type of a hypothesis is what `at` does. A rewrite of a type can fail, and REASON shows where, but not here, because the new pool is a separate hypothesis and nothing has to change its type in place.
```

The service also keeps its most recent error messages for the status page, at most `cap` of them:

```lean
structure Recent (cap : Nat) where
  events : List String
  fits : events.length ≤ cap
```

`dropOldest` removes the oldest message. It looks at the list `r.events` with a `match`, and in the branch for a list `_ :: rest` (a first element, then the list `rest`) it must build a new window from `rest`, with its own proof. Nothing in the course so far tells you what a `match` records about the value it took apart, so this one is a prediction: say what you expect.

```commit
id: b
kind: choice
prompt: In the branch `_ :: rest` of `match r.events with`, the proof must show `rest.length ≤ cap`, and `r.fits : r.events.length ≤ cap` is available. Does `omega` close the goal?
choice: y | No: the branch does not record that `r.events` is `_ :: rest`. | correct
choice: x | Yes: the branch records that `r.events` is `_ :: rest`. | misc=M43
choice: z | No: `omega` cannot reason about the lengths of lists. | misc=omega-ignores-lengths
feedback: x | You know that `r.events` is `_ :: rest` in that branch, because you read the `match`. Lean's proof inside the branch sees `rest` as a new variable and is given no equation that links it to `r.events`. Without that link, `r.fits` is a fact about a different list.
feedback: z | `omega` treats a length such as `rest.length` as an unknown natural number, and reasons about it like any other. It fails here for a different reason: no fact links that number to `r.events.length`.
```

## LAB

:::lab tactic-predictor model=21-invariants-in-types/examples/PoolCap caption="What you're looking at: the pool goal of commit a and six first moves; Lean ran each one on that goal, and the lab shows the state or the error it produced."
The goal is `pool.inUse ≤ 3`, with `pool : Pool cap` and `h : cap = 3`. Pick the move you would try first, then try the others. For each, say before you look: does it keep the goal provable, fail with an error, or leave a goal that is harder to finish?
:::

:::reveal a
Two pools. `rw [h] at pool` added a new `pool : Pool 3` and kept the old one, now shown as `pool✝`, because the goal is about it. In the lab, `rw [h] at pool` succeeds and leaves the goal {{goals 21-invariants-in-types/demos/RewriteAtCopies@r1}}. The new `pool` is of no use for that goal: the goal names the old one.
:::

The state after `rw [h] at pool`:

:::state 21-invariants-in-types/demos/RewriteAtCopies@r1 after

:::misconception M29 src=chapters/21-invariants-in-types/demos/RewriteAtCopies.lean
`rw [h] at pool` does not edit `pool`. It adds a new `pool` whose type is rewritten, and it removes the old one only when nothing mentions it. Here the goal mentions it, so the old pool stays as `pool✝`.
:::

The mark `✝` is read "inaccessible" ({{lesson 21-01}}): writing `pool✝` in a proof does not refer to this hypothesis. {{tactic rename_i}} ({{lesson 11-06}}) gives it a name again: `rename_i old` turns `pool✝` into `old`. The cleaner first move is {{tactic subst}} ({{lesson 21-02}}). It replaces `cap` by `3` everywhere at once, the type of `pool` included, so no copy is made:

:::state 21-invariants-in-types/examples/PoolCap@q1 after

The other moves fail. `exact pool.fits` offers a proof of `≤ cap` where `≤ 3` is wanted. `omega` has built-in support for `Subtype` and `Fin` values and adds the bounds they carry, but it never reads the proof field of a structure you define yourself, such as `Split` or `Pool` ({{lesson 21-04}}), so it never learns `pool.fits`. `simp [h]` finds nothing it may rewrite. The plain `rw [h]` fails with an error that REASON reads line by line.

:::reveal b
No. Lean pins the failure in `demos/MatchForgets.lean`. Read the facts `omega` lists under "where": `b` is `r.events.length`, `c` is `rest.length`, and no constraint connects the two. To `omega` they are two unrelated numbers.

```lean
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
  a - c ≤ -1
where
 a := ↑cap
 b := ↑r.events.length
 c := ↑rest.length
-/
#guard_msgs in
def Recent.dropOldest {cap : Nat} (r : Recent cap) : Recent cap :=
  match r.events with
  | [] => r
  | _ :: rest =>
    { events := rest
      fits := by
        have := r.fits -- @at f1
        omega }
```

The constraint `a - c ≤ -1` is the negated goal: `rest.length` above `cap`. Nothing rules it out. The fix matches on `r` itself, so each branch takes the list and its proof apart together, and the proof `h` it receives is about `_ :: rest`:

```lean
def Recent.dropOldest' {cap : Nat} (r : Recent cap) : Recent cap :=
  match r with
  | ⟨[], h⟩ => ⟨[], h⟩
  | ⟨_ :: rest, h⟩ =>
    { events := rest
      fits := by
        simp at h -- @at g1
        omega }
```

`simp at h` turns `h` into a statement about `rest.length + 1`, and `omega` finishes. The two states below show the difference.
:::

In `dropOldest`, after `have := r.fits`, the context has `this` about `r.events` and a goal about `rest`, and nothing connects the two lists:

:::state 21-invariants-in-types/demos/MatchForgets@f1 after

In `dropOldest'`, before `simp at h`, the proof `h` that came out of the pair is already about the list `_ :: rest` (Lean names the first element `head✝`):

:::state 21-invariants-in-types/demos/MatchForgets@g1 before

:::misconception M43 src=chapters/21-invariants-in-types/demos/MatchForgets.lean
Matching on `r.events` does not change what Lean knows about `r` or `r.fits`. When a proof depends on the value you match on, match the value and the proof together, as `dropOldest'` does, or carry the equation along with `match h : r.events with` ({{lesson 21-01}}): in `dropOldestEq`, in the same demo, `rw [h] at this` turns `r.fits` into a fact about `_ :: rest`, and `simp at this` and `omega` finish as before. {{lesson 40-02}} treats matching on values that other values depend on.
:::

## REASON

### One fact, two homes

An **invariant** is a fact that must hold in every state a system can reach, whatever happened before. The pool's invariant is "at most `cap` connections are in use": a pool that broke it would hand out a connection the database does not have. Kept in a type, it becomes stronger: it holds for every value of the type, reachable or not, so the step "each operation keeps it" is done once per operation, where the operation is defined. There are two places to keep it.

**Inside the type.** Every value of `Pool cap` carries the proof `fits`, so any function that receives a pool may rely on it, and any function that returns a pool must supply it (`examples/PoolInside.lean`):

```lean
/-- Hand out one more connection, if there is room: a pool with one more in use, or `none` when
every connection is taken. The new pool needs a proof of its own `fits`; where does it come from? -/
def Pool.acquire {cap : Nat} (p : Pool cap) : Option (Pool cap) :=
  if h : p.inUse < cap then some ⟨p.inUse + 1, h⟩ else none

/-- Take back one connection. The new pool owes a proof that `p.inUse - 1` still fits. -/
def Pool.release {cap : Nat} (p : Pool cap) : Pool cap :=
  ⟨p.inUse - 1, by
    have hp := p.fits -- @at o1
    omega⟩
```

**Beside the type.** The count is a plain `Nat`, the operations are plain functions, and the rule is a theorem about each operation (`examples/PoolBeside.lean`):

```lean
/-- Hand out one more connection, if fewer than `cap` are in use: the new count, or `none` when
every connection is taken. -/
def acquire (cap inUse : Nat) : Option Nat :=
  if inUse < cap then some (inUse + 1) else none

/-- Take back one connection: the new count. -/
def release (inUse : Nat) : Nat := inUse - 1
```

```lean
theorem release_fits (cap inUse : Nat) (h : inUse ≤ cap) : release inUse ≤ cap := by
  unfold release -- @at c1
  omega -- @at c2
```

The literature calls the first style an **intrinsic** invariant (part of the type) and the second an **extrinsic** one (proved about the functions afterwards). This course says "inside the type" and "beside the type". Both versions model the same pool, and they agree on the same calls. For `busy`, a pool of three with two connections in use, `busy.acquire` evaluates to {{fact 21-invariants-in-types/examples/PoolInside#e1 eval}} and `acquire 3 2` to {{fact 21-invariants-in-types/examples/PoolBeside#e1 eval}}. The `_` is where the proof would go: `#eval` prints no proofs. What differs is who owes the proof.

:::figure I76 caption="What you're looking at: the pool's rule kept inside the type, where each operation owes a proof, and beside it, where each caller owes a hypothesis." misread="one style is always better"

### Inside: every operation owes a proof

`Pool.release` cannot return a pool without a proof that the new count fits. Here is the goal it owes, before its first step:

:::state 21-invariants-in-types/examples/PoolInside@o1 before

`have hp := p.fits` brings the old pool's proof into the context, and `omega` does the arithmetic. In `Pool.acquire` the proof comes from the dependent `if` of {{lesson 21-01}}: `h : p.inUse < cap` is exactly the new pool's `fits`.

:::lean src=chapters/21-invariants-in-types/examples/PoolInside.lean
On `Nat`, `a < b` is defined as `a + 1 ≤ b`. So `h : p.inUse < cap` already has the type `p.inUse + 1 ≤ cap` that the new pool's `fits` asks for, and Lean accepts `⟨p.inUse + 1, h⟩` with no extra step.
:::

:::fold Write something before opening: `Pool.acquire` never uses `p.fits`. Why does it not need the old pool's proof?
The new count is `p.inUse + 1`, and its bound comes from the check, not from the old bound: `h : p.inUse < cap` says there is room for one more, which is all the new pool needs. `Pool.release` is the other way round. Its count goes down and no check runs, so the only source of a bound is the old pool's proof.
:::

That is the first cost: every function that builds a pool proves `fits` again, in its own body. A pool with ten operations has ten such proofs. The second cost is commit b: when you take a pool or a window apart, you must take the data and its proof apart together, or the proof stops describing the data.

### Inside: rewriting a value the type mentions

The third cost appears in proofs about pools. The rule first: **`rw [h]` with `h : cap = 3` changes the goal only. If the goal contains a term whose type depends on `cap`, the rewrite would have to change that term's type too, and `rw` refuses. `subst h` changes `cap` everywhere at once, the types of hypotheses included.** Before and after `subst h`, on commit a's goal:

:::state 21-invariants-in-types/examples/PoolCap@q1 both

Where is the term whose type depends on `cap`? The goal `pool.inUse ≤ 3` does not print one, but `pool.inUse` hides it. `Pool.inUse` takes `cap` as an implicit argument ({{lesson 01-04}}), which Lean fills in from the type of `pool` and does not print. With every argument printed (`demos/RewriteIndex.lean`):

```lean
/-- info: @Pool.inUse : {cap : Nat} → Pool cap → Nat -/
#guard_msgs in
#check @Pool.inUse

/--
info: fun cap pool => @LE.le Nat instLENat (@Pool.inUse cap pool) cap : (cap : Nat) → Pool cap → Prop
-/
#guard_msgs in
set_option pp.explicit true in
#check fun (cap : Nat) (pool : Pool cap) => pool.inUse ≤ cap
```

`@LE.le Nat instLENat a b` is `a ≤ b` with every argument shown: `LE.le` is the name behind `≤`, `Nat` the type it compares, and `instLENat` the instance that says how `≤` works on `Nat`. So `pool.inUse ≤ cap` is `@Pool.inUse cap pool ≤ cap`: two `cap`s, one in plain sight and one inside, tied to the type of `pool`.

:::figure I2104 caption="What you're looking at: the goal pool.inUse ≤ cap with its visible cap and the hidden cap that pool's type carries; rw abstracts both and breaks the link, subst replaces cap in the goal and in pool's type together." misread="rw fails because the hypothesis h is wrong"

A second goal shows the message in full: `pool.inUse ≤ cap` itself, with `h : cap = 3` in the context.

:::read-the-error 21-invariants-in-types/demos/RewriteIndex
- Lean underlines `h` inside `rw [h]` on line {{fact 21-invariants-in-types/demos/RewriteIndex first_error_line}}: the rewrite as a whole failed, not an earlier step.
- "motive is not type correct": the motive Lean built is on the line under the message, `fun _a => pool.inUse ≤ _a`, with `_a` as the placeholder. Read `fun _a =>` as "the function that takes `_a` to".
- The lines after "Application type mismatch" say why that function does not typecheck: `pool.inUse` needs a pool of type `Pool _a`, the hidden `cap` of the explicit print, and `pool` has type `Pool cap`. The type of `pool` depends on `cap`, and `rw` cannot change the type of a hypothesis that the goal uses.
- The fix depends on why you wanted the rewrite. This goal is `pool.fits` itself, so `exact pool.fits` closes it with no rewrite at all. For commit a's goal `pool.inUse ≤ 3`, use `subst h`; or work on a copy of the fact, as `inUse_le_three'` in `examples/PoolCap.lean` does: `have hp := pool.fits`, then `omega`, which reads `h` from the context.
:::

:::fold Write something before opening: how does `rw` build its new goal, and why is this one ill-typed?
`rw [h]` finds every `cap` in the goal and replaces each by a placeholder, which turns the goal into a function of the placeholder. Lean calls that function the **motive**: "the goal, with a hole where `cap` was". Applying the motive to `3` gives the new goal, and `h` justifies the swap. That works only if the motive is a well-typed function. The message prints this goal's motive as `fun _a => pool.inUse ≤ _a`. It does not print the hidden argument of `pool.inUse`, but that `cap` became `_a` too, so the motive asks for a pool of type `Pool _a`, while `pool` has type `Pool cap`: the lines after "Application type mismatch". No function of `_a` fits, so the rewrite stops. `subst` does not build a motive over the goal alone: it removes `cap` from the whole context, so `pool` becomes a `Pool 3` in the same step.
:::

You met the same message in {{lesson 21-01}}, in "Rewriting inside a read" (`demos/IndexRewrite.lean`): there the read `backends[(n + backends.size) % backends.size]` carries a proof whose type mentions its index, so rewriting the index breaks the proof. There {{tactic simp}} copes, because it rewrites a term together with the proofs that mention it. `simp [h]` can also rewrite `cap` where it is the condition of an `if`, together with the `Decidable` instance that decides it: the "Possible solutions" line of the message says so, and `acquire_none_of_zero` in `demos/SimpThroughIf.lean` closes that way. It cannot rewrite `cap` inside the type of a term such as `pool`. In commit a's goal that is the only place `cap` occurs, so `simp [h]` finds nothing it may rewrite, as the lab showed (`inUse_le_three` in the same file). The two `rw` failures, here and in {{lesson 21-01}}, are both the bold rule above. If you expected `rw [h]` to work on any goal that mentions `cap`, that is the trap.

:::fold Write something before opening: why does `subst h` succeed where `rw [h]` fails?
`rw` changes the goal only and leaves `pool` as it was, of type `Pool cap`. `subst h` removes the variable `cap` from the whole context: every hypothesis whose type mentions it is rewritten at the same time, so `pool` becomes a `Pool 3` and nothing is left that still says `cap`. It needs `h` to say what a variable *is* ({{lesson 21-02}}): `cap = 3` has the variable `cap` on one side, and `cap` does not occur on the other.
:::

### Beside: every caller owes a hypothesis

Beside the type, nothing in `Nat` says the count fits, so the operations owe nothing: you write, run and test them on their own, with no proofs attached. The cost moves to the caller. `release_fits` holds only for a caller who can supply `h : inUse ≤ cap`. Drop that hypothesis and the statement is false: `release 5` evaluates to {{fact 21-invariants-in-types/examples/PoolBeside#e4 eval}}, which does not fit a pool of three, and `PoolBeside.lean` proves `release_without_room : ¬ (release 5 ≤ 3)`. Nothing stops a caller from computing that.

Try an adversarial input on both versions: release a connection from an empty pool. `release 0` evaluates to {{fact 21-invariants-in-types/examples/PoolBeside#e3 eval}}, because `0 - 1` is `0` on `Nat`, the junk value of {{lesson 12-03}}; `Pool.release` returns an empty pool too (the warm-up checks it). The caller had a bug, it released a connection it never held, and neither version notices. The invariant `inUse ≤ cap` still holds; it is not the invariant that would catch this bug. Choosing which facts to keep, wherever you keep them, is part of the design.

What beside gains: each theorem states the condition it needs, out in the open, and the functions stay plain values you can reuse, test with `#eval`, and run with no proofs. {{lesson 22-01}} works this way: programs stay plain and their contracts are theorems beside them.

### Choosing

Neither home is always better. A rough guide:

| Keep it | When | In the edge service |
|---|---|---|
| inside the type | the invariant is cheap to keep and every user needs it | a port below 65536; a traffic split that adds up to 10000 |
| beside the type | operations break it for a moment, or it depends on context | a counter updated in several steps; a limit that changes while the service runs |
| both | a plain core, and a checked type where data enters | parse the configuration into `Port` once ("parse, don't validate"); plain functions with theorems beside them |

The last row is common in practice: the type at the boundary rules out bad input, and the core stays plain, so proofs about it never have to change a type. {{lesson 25-01}} builds on it: a plain model, a fast implementation, and a theorem that they agree. This lesson's Stretch is a small first case.

:::fold Write something before opening: the window of recent errors keeps "at most `cap` messages" inside its type. Would you move it beside?
Probably not. Every reader of the window needs the bound (the status page has room for `cap` lines), and few operations build a window, so the proofs are few. The price is the one commit b showed: every function that takes a window apart must match the list and its proof together. If the window grew many operations that overfill it for a moment and trim it afterwards, the balance would shift, and a plain list with a theorem about the trimming step would cost less.
:::

:::paper
`release_fits`, as you would write it. Let `inUse ≤ cap`. On the natural numbers `inUse − 1` is `inUse` minus one when `inUse ≥ 1` and `0` when `inUse = 0`. In both cases `inUse − 1 ≤ inUse`, and `inUse ≤ cap` by hypothesis, so `release inUse = inUse − 1 ≤ cap`.
:::

:::not-proved
The pool model counts connections and nothing else. It says nothing about two requests calling `acquire` at the same moment (the model has no concurrency), about a connection that is never released (a leak keeps `inUse` high, and every theorem here still holds), or about the pool library your service runs, which is other code. `release_fits` assumes its caller knows `inUse ≤ cap`. Axioms of the beside version: {{fact 21-invariants-in-types/examples/PoolBeside axioms}}; of the inside version: {{fact 21-invariants-in-types/examples/PoolInside axioms}}.
:::

:::from-code
Inside the type is the newtype or typestate habit: a `NonZeroU32` in Rust, a `ValidatedEmail` class whose constructor checks its input. Beside the type is a documented precondition ("must not be called on an empty pool") plus tests. Lean lets the precondition be a checked theorem in both styles; the choice is where the checking work sits, not whether it happens.
:::

:::from-math
Inside the type is the subobject view: the bounded pools form their own object, and every operation must land in it. Beside the type is the ambient view: work with all counts and prove one closure lemma per operation, as you show that a subset is closed under an operation. On paper, substituting 3 for cap changes every occurrence at once, in the type of `pool` too; that is `subst`. `rw` changes the goal only, so it refuses when a term in the goal has a type that mentions `cap`, as `pool.inUse` does through `pool : Pool cap`. The price of keeping the bound in the type is that `Pool cap` and `Pool 3` stay different types under `h : cap = 3` until `subst` makes them one.
:::

## IN YOUR EDITOR

Open `chapters/21-invariants-in-types/examples/PoolCap.lean` and put the cursor at the end of the `subst h` line, line {{fact 21-invariants-in-types/examples/PoolCap#q1 line}}. The Infoview shows:

:::state 21-invariants-in-types/examples/PoolCap@q1 after

Now replace `subst h` by `rw [h] at pool` and read the context again: the goal names `pool✝`, and `exact pool.fits` on the next line fails, because it offers the new pool's proof for the old pool's goal. Undo the change. Then check this lesson's exercises from the repository root:

```sh
./prove check 21-05
```

To check the worked file on its own, run `./prove check chapters/21-invariants-in-types/examples/PoolCap.lean`. You should see:

:::expected 21-invariants-in-types/examples/PoolCap

## PRACTICE

**Warm-up** (`21-05-ex1`): write `Pool.release` inside the type, so its body must build the proof that the new pool fits.

**Core** (`21-05-ex2`): a pool configured with no connections never hands one out, inside the type and beside it; and dropping the oldest error message makes room for a new one, which needs the list and its proof taken apart together.

**Read the proof state** (`21-05-st`, off the clock): a teammate's proof starts with `rw [h] at pool`. Name the pools in the context, then finish the proof.

**Stretch** (`21-05-ex3`, off the clock): prove that the inside and beside pools agree, and get the beside bound from the inside one. A first taste of refinement ({{lesson 25-01}}).

:::exercises

## EXPLAIN IT

Open `chapters/21-invariants-in-types/NOTES.md` (run `./prove notes 21` first if it does not exist yet) and answer the three prompts under 21-05, about the Core exercise `21-05-ex2`.

Compare your answers with "21-05 check your explanation" in `chapters/21-invariants-in-types/HINTS.md`.

## YOUR THEOREM

This is milestone 6 of your own theorem. In {{lesson 12-06}} you audited your claim: a witness, its junk values, its axioms. Now look at the data your claim is about, and find one invariant in it: a list that is never empty, a number that stays below a limit, shares that add up to a total. Open your folder in `my-proofs/` (run `./prove my-proofs init` if you have none) and write the invariant twice.

1. **Inside a type.** A subtype or a structure with a proof field, and a smart constructor that returns `Option` and checks the invariant, as `Split.ofCanary?` does in {{lesson 21-04}}. Write one operation on it; that operation must build the proof.
2. **Beside the type.** The same data as plain values, the same operation as a plain function, and a theorem that the operation keeps the invariant, with the invariant as a hypothesis.
3. **Check both.** From the repository root:

```sh
./prove check my-proofs/MyProofs.lean
./prove axioms my-proofs/MyProofs.lean
```

In `my-proofs/MILESTONES.md`, under milestone 6, write down which operations needed a new proof inside the type, which callers needed a new hypothesis beside it, and which version you will keep for the rest of the course, with one sentence on why. That sentence goes into the capstone's `DECISIONS.md` as a modelling choice (milestone 8, `capstones/your-theorem/`). Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 21-05-a
q: The same invariant can live inside a type or beside it. Who owes the proof in each case?
a: Inside, every operation that builds a value must prove the invariant for it. Beside, every caller that uses a theorem must supply the invariant as a hypothesis.
```

```card
id: 21-05-b
q: With `pool : Pool cap` and `h : cap = 3`, `rw [h]` reports "motive is not type correct" (`demos/RewriteIndex.lean`). An assistant summarises: "rewriting is broken for structures; avoid `rw`." Is the summary accurate?
a: No. `rw` would have to change the type of `pool` as well, and it rewrites the goal only. `subst h` changes both. `rw` works as usual unless the goal contains a term whose type depends on `cap`.
```
