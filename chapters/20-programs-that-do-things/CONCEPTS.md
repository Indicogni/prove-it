<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 20 · Programs that do things

A recap of each lesson in plain words, for coming back to. It is not the lesson: the lessons have the predictions, the step-by-step proof states and the exercises. Each section names the idea from first principles, adds a note for readers who program and one for readers who write proofs, works one example that is not an exercise, shows the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and points to primary sources.


## The chapter on one card

A program in Lean is written twice over: once as code that runs, once as a value of the logic that proofs look at. The two agree on every result, but they do not look alike. A loop that runs as a loop is, to a proof, a function called once per element; a variable that "changes" is a new value under the same name; `==` is a function an instance computes, not the equality a lemma talks about; an array updated "in place" is a new list with one element replaced. Each lesson takes one everyday shape of code and answers two questions: what does the logic see, and how does a proof use it?

| You write | The logic sees | A proof uses it by | Lesson |
|---|---|---|---|
| `let mut s := 0`, then `s := s + x` | a new value under the same name, handed to the next step; nothing is overwritten | nothing: there is no state to track | 20-01 |
| `for x in xs do …` | a call of `forIn` with the collection, the starting state and the body, a function from one element and the state to a `ForInStep` | turning it into `List.foldl` (`simp`), when every pass ends in `pure (ForInStep.yield …)` | 20-01, 20-05 |
| an early `return`, a `throw` | `ForInStep.done`, and the bind of `Except` stopping at an error | splitting on the cases | 20-01 |
| `a == b` | `BEq.beq a b`, a `Bool` that some instance computes | a lemma that asks for `[LawfulBEq α]`; `deriving DecidableEq` supplies it, `deriving BEq` does not | 20-02 |
| `Array`, `set`, `push`, `modify` | a list in a structure, and list updates | the library's size and lookup lemmas, found with the 11-03 ladder | 20-03 |
| an update in place or a copy | the same new array either way | nothing: no proof depends on memory | 20-03 |
| `Std.HashMap` with your own key | an `insert` and a `getD` with lemmas that ask for `EquivBEq` and `LawfulHashable` | `deriving DecidableEq, Hashable` on the key | 20-03 |
| `main : IO Unit`, `←` | a description of actions, ending in opaque constants a proof cannot unfold | proving the pure core; stating the wiring of `main` by `rfl`; nothing about the terminal | 20-04 |
| "this loop is right" | an equation between two functions | loop = fold (`simp`, with `← apply_ite` for an `if`), fold = specification (induction, `generalizing acc`), chain (`rw`) | 20-05 |

![Figure I72: a for loop over a list is a fold. Each pass maps the state and the next element to the next state; the induction step folds the rest of the list from a new accumulator.](figures/I72-a-for-loop-as-a-fold.svg)

The thread through the chapter: a proof about a program is a proof about an ordinary function, with the tools of chapters 08 to 11. No special logic of programs appears until chapter 22. What the theorems cannot reach is named each time: the memory behaviour of 20-03, the terminal of 20-04, and, in every lesson, whether the specification you proved against says what you meant.

## 20-01 · `mut` and `for` are notation

**The idea.** Lean's logic has no variables that change, so `let mut`, `for` and `x := e` are notation. A `for` loop is a call of the library function `forIn` with three arguments: the collection, the starting state, and the loop body, a function from one element and the current state to a `ForInStep`. `ForInStep.yield s` means "go on with the state `s`"; `ForInStep.done s` means "stop, and `s` is the final state". The **loop's state** is the `let mut` names declared before the loop that the body reassigns, plus a slot for a pending return. Each `x := e` is **rebinding**: a new value under the same name, handed to the next pass. A function built before the rebinding keeps the old value. An early `return` becomes `ForInStep.done`, with the answer recorded in the state; a `throw` in `Except` stops the loop because the bind of `Except` stops at an error. `Id` is `fun type => type`: a loop in `Id.run do` has no effects at all.

**A worked example: Horner's rule.** `examples/HornerLoop.lean` evaluates a polynomial from its coefficients, the highest power first:

```lean
def evalPoly (coeffs : List Nat) (x : Nat) : Nat := Id.run do
  let mut acc := 0
  for c in coeffs do
    acc := acc * x + c
  return acc
```

The loop's state is `acc`. On `[1, 2, 3]` at 10 the passes hand on `0 * 10 + 1`, then `1 * 10 + 2`, then `12 * 10 + 3`, and the last state is the answer, the value of x² + 2x + 3 at 10. As mathematics: acc₀ = 0 and accₖ₊₁ = accₖ · x + cₖ, a sequence whose terms never change.

**For programmers.** The loop is a `reduce` with the starting value given, and the reassigned `let mut` names together are its accumulator. A function captures a value, never a variable (`demos/MutIsRebinding.lean`). The compiled program may still reuse memory (lesson 20-03); the logic does not see it.

**For mathematicians.** A loop is a sequence defined by recursion, s₀ = init and sₖ₊₁ = f(xₖ, sₖ), and its value is the last term. `ForInStep.done` ends the sequence early.

**The real mistakes.**

*Reading a body name after the loop.* `demos/LoopBodyScope.lean` names the new total `t` with `let` inside the body and returns `t` after the loop:

```text
chapters/20-programs-that-do-things/demos/LoopBodyScope.lean:17:9: error: Unknown identifier `t`
```

The body is a function, and `t` ends with it. Return `s`, which flows out as the loop's state.

*Reassigning inside a `fun`.* A `:=` inside the function passed to `List.forM` is refused with "Variable `s` cannot be mutated", although `s` was declared with `let mut`: the `:=` is in a new `do` that declares no `s` (`demos/CannotMutate.lean`). Write a `for` loop instead.

*Expecting the loop to finish after a `return`.* `return` inside a loop ends the whole function: in `demos/LoopExits.lean` the body gives `ForInStep.done` at the first match.

**More from the lesson: what the state holds.** `demos/LoopStateParts.lean` prints two loops. In `summarizeSizes` two names are declared with `let mut`, but the body reassigns only `bytes` (the bug: requests are never counted), so the state is `bytes` alone and `requests` keeps its starting value. In `indexOver`, which counts positions and returns early, the state is a pair: the pending return, then the count.

**Read more.** The Lean reference manual, [Functors, Monads and `do`-Notation](https://lean-lang.org/doc/reference/4.36.0/Functors___-Monads-and--do--Notation/).

## 20-02 · `==` versus `=` in proofs: `BEq`, `LawfulBEq`, `DecidableEq`

**The idea.** `a == b`, read "test-equals", is `BEq.beq a b`: a function from two values to a `Bool`, supplied by an instance of the class `BEq`. `deriving BEq` writes it field by field; an `instance BEq` written by hand may compute anything. `a = b`, read "equals", is a statement, a `Prop`, that you prove. Lemmas that move between the two, such as `List.mem_of_elem_eq_true`, `List.contains_iff_mem` and `beq_iff_eq`, ask for `[LawfulBEq α]`: the promise that `==` is reflexive (`ReflBEq`) and that `(a == b) = true → a = b`. `LawfulBEq` is a `Prop`, so an instance is a proof. `deriving BEq` gives the function and no proof. `deriving DecidableEq` gives `==` through `instBEqOfDecidableEq`, whose `beq` is `decide (a = b)`, and the library's `instLawfulBEq` proves the promise for it. Deriving both keeps the derived `==` (`instBEqUserId`): instance search tries higher priorities first, and the library's generic instance has a priority below the default. Rule for code you prove things about: derive `DecidableEq` and not `BEq`, or prove `LawfulBEq` for the `BEq` you keep (`demos/ProveTheLaw.lean` does it for a derived `==`); `deriving DecidableEq` is the cheapest way to get the proof, not the only one.

Some `==` are meant to differ from `=`: jobs compared by id, hours compared on a clock, versions compared without the patch number, and `Float`, whose `==` follows IEEE 754 (NaN is not `==` to itself; `0.0 == -0.0`). For those `==`, no `LawfulBEq` instance can exist, and `job_not_lawful`, `hour_not_lawful` prove it by feeding `eq_of_beq` two values that are `==` and not equal. The refutation is about the instance, not the type: a `==` from `deriving DecidableEq` on the same `Job` or `Hour` would be lawful. State facts in the relation the code uses: `List.contains_iff_exists_mem_beq` needs only `[BEq α]`.

**For programmers.** Rust's `Eq` is a marker trait the compiler does not check, and Java's `equals` contract is documentation. `LawfulBEq` cannot be implemented without a proof.

**For mathematicians.** `==` is a relation; `LawfulBEq` says it is the identity relation. Congruence modulo 12 is an equivalence relation that is not; to make its classes into values, take a quotient (lesson 41-00).

**Worked example** (`demos/DecidableEqLaws.lean`): one deriving clause, and the allow-list lemma applies.

```lean
structure UserId where
  n : Nat
  deriving DecidableEq, Repr
```

```lean
theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h
```

**The real mistakes.** `deriving BEq` and a lemma that needs the promise (`demos/DerivedBEqOnly.lean`):

```text
error: failed to synthesize instance of type class
  LawfulBEq UserId
```

Adding `DecidableEq` next to `BEq`: `==` stays the derived instance, and `#synth LawfulBEq UserId` still fails (`demos/DerivingBoth.lean`). And `simp` on a goal that needs `t == t` for a derived `==`: it stops with `(t == t) = true` in the goal (`demos/ReflNotPromised.lean`). Reasoning about `Float` with equality lemmas is the third: `#synth LawfulBEq Float` fails (`demos/FloatInstances.lean`), and rightly so.

**Read more.** The Lean reference manual on [Boolean equality tests and decidability](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/Basic-Classes/) (`BEq`, `ReflBEq`, `LawfulBEq`, `DecidableEq`) and on [deriving instances](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/Deriving-Instances/).

## 20-03 · Arrays, hash maps and the cost model

**The idea.** An array has two faces. In Lean's logic it is a structure around a list (`chapters/09-recursion-and-specs/demos/ArrayIsAList.lean`), and its updates are list updates: `Array.set` replaces one element of the list (`demos/ArraySetModel.lean`), `push` adds one at the end, `modify` applies a function at one index (`demos/CostModelCards.lean`). In the compiled program it is one block of memory, elements side by side. The runtime keeps a reference count for each value, the number of places that still hold it. An update that receives the only reference writes into the block; an update of a shared array copies the block first, then writes (figure I71). The logic sees a new array either way, so no proof depends on which happened.

**Copies you cause.** Keeping an old version (yesterday's histogram, an undo history) makes the next update of that version copy the whole array: in `demos/SharedCopy.lean`, `keepOld 4` prints a trace and `bumpTwice 4` does not.

**Hash maps with your own key.** `Std.HashMap α β` needs `BEq α` and `Hashable α` to run. Its lemmas need more: `EquivBEq α` (`==` is reflexive, symmetric and transitive) and `LawfulHashable α` (keys that are `==` have the same hash). `deriving BEq, Hashable` gives neither promise; `deriving DecidableEq, Hashable` gives both, through `LawfulBEq` (lesson 20-02).

**Worked example** (`examples/ClientCounts.lean`, not an exercise). A request counter keyed by `ClientId`:

```lean
theorem bump_count (m : Std.HashMap ClientId Nat) (c : ClientId) :
    (bump m c).getD c 0 = m.getD c 0 + 1 := by
  simp only [bump] -- @at c1
  simp only [Std.HashMap.getD_insert_self] -- @at c2
```

The first line unfolds `bump`; the second uses the lemma "a lookup right after storing under the same key gives the stored value".

**The real mistake.** The same proof with `deriving BEq, Hashable` (`demos/HashMapDerivedBEq.lean`). `simp [bump]` unfolds `bump`, cannot use the lemma, and stops without a loud failure:

```text
error: unsolved goals
m : Std.HashMap ClientId Nat
c : ClientId
⊢ (m.insert c (m.getD c 0 + 1)).getD c 0 = m.getD c 0 + 1
```

Read the lemma's `#check` card: its square brackets name the two classes that are missing.

**Finding size facts.** `exact?` cannot see through your own definitions: on `(bumpBucket hist i).size = hist.size` it fails until `unfold bumpBucket` shows `Array.modify`, and then it names `Array.size_modify`. The companion for `push` is `Array.size_push` (`examples/BucketSizes.lean`).

**For programmers.** It is the `equals`/`hashCode` contract of Java, written as instances with proofs instead of a comment.

**For mathematicians.** `EquivBEq` makes `==` an equivalence relation; `LawfulHashable` makes the hash constant on its classes.

**More from the lesson.** `Array.push` is `{ toList := a.toList.concat v }`, and `Array.toList_modify` says `(xs.modify i f).toList = xs.toList.modify i f` (`demos/CostModelCards.lean`). `instLawfulHashableOfLawfulBEq` turns `LawfulBEq α` into `LawfulHashable α` for any `Hashable` instance: if `a == b` means `a = b`, then `hash a = hash b`. For a lookup at another key, `Std.HashMap.getD_insert` says `(m.insert k v).getD a fallback = if (k == a) = true then v else m.getD a fallback`, and a hypothesis that the keys differ decides the `if`. On speed: `#eval` usually runs your definitions in an interpreter, while `lake build` compiles them to native code, so measure a built program. Attributes such as `@[specialize]` change the compiled code, never a proof.

**Read more:** the Lean reference manual on [arrays](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/), [lists](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Linked-Lists/) and [reference counting](https://lean-lang.org/doc/reference/4.36.0/Run-Time-Code/Reference-Counting/); Sebastian Ullrich and Leonardo de Moura, "Counting Immutable Beans: Reference Counting Optimized for Purely Functional Programming" (IFL 2019).

## 20-04 · IO and executables

**The idea.** A value of type `IO α` is a description of an action: run it, and it may read input or write output, then gives back a value of type `α`. Writing the description down runs nothing. A compiled program starts at `main : IO Unit`, and the runtime performs the actions `main` describes. Inside `do`, `let x ← action` runs the action at that point and names its result; `let x := action` names the action itself. A program built this way splits into a pure core (functions on ordinary values) and a thin shell (reading, printing). Theorems reach the core for every input, and they can state how `main` is wired (`main = runWith report`, by `rfl`). They cannot state what reaches the terminal: `IO.println` unfolds to `IO.print`, which asks the opaque constant `IO.getStdout` for its stream, and an opaque constant has no definition a proof can unfold. It is not an axiom either, so no axiom list mentions it.

**A worked example.** A merge job combines the summaries of two pieces of one log. In `demos/LogStatRuns.lean`, a copy of `logstat`'s pure part, cut the LAB's log after its first line:

```lean
#eval (summarizeLines #["GET / 200 512"]).merge (summarizeLines #["GET /api 503 0", "GET /x 404 120"]) -- @at shards
```

The merged summary equals the summary of the three lines together, and `summarize_append` says the same for every log and every cut, by induction on the first piece: the empty piece merges with `Summary.zero`, and the step regroups three merges with `merge_assoc`. In algebra's words, `summarize` is a monoid homomorphism from lists under `++` to summaries under `merge`.

**For programmers.** This is the layout often called "functional core, imperative shell", with the boundary visible in the types: every action that reads or prints has a type `IO α`, and the core's functions take and return ordinary values. A theorem about the core covers what its unit tests cover, for every input instead of a few.

**For mathematicians.** Treat `IO.getStdout` as a symbol with no defining equation: terms can be built around it, but nothing about what it prints can be proved. The core is a model you reason about; the link from the model to the terminal is trusted, not proved.

**Real mistakes.**

- *Naming the action instead of its result.* `let lines := stdin.lines`, then `report lines` (`demos/MissingArrow.lean`). The fix is `←`:

```text
error: Application type mismatch: The argument
  lines
has type
  IO (Array String)
but is expected to have type
  Array String
in the application
  report lines
```

- *Reading a theorem about the core as a theorem about the program.* `summarize_append` covers every two lists of entries, not which lines `parseLine` keeps: a line with two spaces in a row is dropped without a word, and `String.toNat?` reads `1_2_0` as a number (`demos/LogStatRuns.lean`).
- *Reusing a lemma across structures.* `merge_assoc` in `LogStat` is about `LogStat.Summary`; a summary with one more field needs its own, stated and proved for that structure.

**More from the lesson: the two facts about `++`.** The proof of `summarize_append` moves the append inside the list with these two library facts, from `demos/IoCards.lean`:

```lean
/-- info: List.nil_append.{u} {α : Type u} (as : List α) : [] ++ as = as -/
#guard_msgs in
#check List.nil_append
```

```lean
/--
info: List.cons_append.{u} {α : Type u} {a : α} {as bs : List α} : a :: as ++ bs = a :: (as ++ bs)
-/
#guard_msgs in
#check List.cons_append
```

The first handles the empty case, the second the step: an append after a first element is that element in front of the append of the rest.

**Read more.** The Lean reference manual, [IO](https://lean-lang.org/doc/reference/4.36.0/IO/), on side effects as opaque constants of the logic and on the logical model of `IO`.

## 20-05 · Proving loops by equivalence

**The idea.** A `for` loop over an array is a call of `forIn` ({{lesson 20-01}}), and when every pass ends in `pure (ForInStep.yield …)` it equals a left fold: `List.foldl f init xs` starts from `init` and feeds each element, left to right, to the step `f` together with the result so far. That gives three steps for any such loop. First, the loop equals the fold: `simp [f]` does it with the library lemma `Array.forIn_pure_yield_eq_foldl`, once the body has the lemma's shape; an `if` around two `pure`s does not, and `← apply_ite` moves the `if` inside. Second, the fold equals the specification, a short recursive function written to be read: by induction on the list, with the accumulator generalized, because `List.foldl_cons` folds the rest of the list from a new starting value. `fun_induction spec cs generalizing acc` gives one case per branch of the specification, the test as a hypothesis in each branch of an `if`. Third, chain the two equations with `rw`. The loop is an ordinary function, and the proofs are the inductions of chapter 08.

**A worked example.** The sum of the first `n` odd numbers, `oddSum n`, is a loop over `List.range n` (`examples/OddNumbers.lean`). `simp [oddSum]` turns it into a fold. The fold lemma inducts on `n`, not on a list: `List.range_succ` writes `List.range (k + 1)` as `List.range k ++ [k]`, and `List.foldl_append` folds the old part first, from 0, so the hypothesis about the fold from 0 fits with no generalizing. The rewrites leave an equation of polynomials in `k`, which `grind` closes. Where the new element joins decides whether you generalize: at the front, as in a list induction, the rest starts from a new accumulator; at the end, it does not.

**For programmers.** The fold lemma for every `acc` is the loop invariant, written as an equation: whatever has been counted so far, the rest of the loop adds exactly the specification of the rest.

**For mathematicians.** `List.foldl f a [x₁, …, xₙ]` composes the maps a ↦ f(a, xᵢ) in list order. Generalizing `acc` strengthens the induction hypothesis, because the rest is folded from a new start.

**Real mistakes.**

*Expecting `simp` to see through every loop.* For a body that is an `if` around two `pure`s, `simp [countErrors]` unfolds the definition and stops (`demos/LoopNeedsShape.lean`):

```text
error: unsolved goals
codes : Array Nat
⊢ (forIn codes 0 fun c __s => if 500 ≤ c then pure (ForInStep.yield (__s + 1)) else pure (ForInStep.yield __s)).run =
    Array.foldl (fun n c => if 500 ≤ c then n + 1 else n) 0 codes
```

Add `← apply_ite` (`demos/LoopShapeFixed.lean`).

*Stating the fold lemma from 0 only.* The hypothesis is about the fold from 0, the goal about the fold from `0 + 1`, and `omega` treats them as unrelated numbers (`demos/FoldAtZero.lean`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

State it for every `acc` and write `generalizing acc`.

*Trusting the specification because the proof went through.* A specification with `c > 500` gives a proof of a claim that misses a plain 500, and `errorsIn` as written counts codes of 600 and above too.

**Read more.** The Lean reference manual, [`do`-notation](https://lean-lang.org/doc/reference/4.36.0/Functors___-Monads-and--do--Notation/Syntax/), on local mutable state and on the translation of `for` loops into `ForIn.forIn`.
