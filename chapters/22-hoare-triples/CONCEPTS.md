<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 22 · Loops, contracts and Hoare triples

A recap of each lesson in plain words, for coming back to. It is not the lesson: each section names the idea, works one example that is not an exercise, shows the real mistakes with Lean's real messages, and points to primary sources.

## The chapter on one card

A program in this chapter is data: a value of the type `Cmd σ`, a tree built from five statements (`skip`, `assign`, `seq`, `ite`, `loop`) over a record of variables `σ`. Its meaning is a Lean function, `exec`, that runs the tree from a state with a budget and returns the final state, or `none` when the budget runs out. A **Hoare triple** `Triple P c Q` is a contract: every run of `c` that starts in a state meeting `P` and finishes ends in a state meeting `Q`. Runs that never finish are not covered.

To prove a triple, you do not run the program. You compute the **weakest precondition** `wp c Q` backward from `Q`: an assignment substitutes, a branch splits into two cases, a sequence composes. Straight-line code then needs one implication, `P` implies `wp c Q`. At a loop no fixed stack of substitutions works, because the number of passes varies; you supply an **invariant** and prove three things: it holds at the start, each pass of the body keeps it, and at the exit it gives `Q`.

A contract can verify and still say nothing. A precondition no state meets proves every postcondition; a postcondition every state meets rules out no program; a loop that never stops meets every triple. A search needs two promises: **sound** (what it returns is right) and **complete** (it returns something whenever there is something to return). The habit from chapter 12 applies to contracts too: a witness for the precondition, and a wrong program the postcondition rejects.

## 22-01 · A tiny language and what its programs mean

**The idea.** To say anything about a program in Lean, first make the program a Lean value. `Cmd σ` (read "command over sigma") is the type of programs whose **state**, the memory, has type `σ`: a structure with one field per variable. A **statement** is built by one of five constructors: `Cmd.skip` (do nothing), `Cmd.assign f` (replace the state `s` by `f s`, written `fun s => { s with x := e }`), `Cmd.seq c₁ c₂` (one, then the other), `Cmd.ite t c₁ c₂` (if, then, else) and `Cmd.loop t body` (while `t`, run `body`). Three of them hold other statements, so a program is a tree (figure I2201). Defining it runs nothing. Tests and expressions inside the tree are ordinary Lean functions of the state; a test written as a proposition becomes a `Bool` through `decide`.

The **semantics** is a function: `exec fuel c s` runs `c` from `s` and returns `some` final state, or `none`. Each statement keeps one unit and hands the rest to each of its parts, so the budget bounds nesting depth (for a loop, the number of passes), not time or cost (figure I2201b). `none` has one meaning, the budget ran out, and more budget never changes a finished answer (`exec_mono`).

**Deep and shallow.** A language is *deeply embedded* when its programs are a data type you can take apart, *shallowly embedded* when they are plain Lean functions. `Cmd` is deep for statements, which gives induction over programs and a place for proof rules, and shallow for expressions, which gives Lean's arithmetic for free; the price is that a program cannot list the variables an expression reads. One `assign` may set several fields at once, `{ s with i := 0, found := false }`: a parallel assignment, every right-hand side reading the state before it.

**Worked example** (`examples/ChargeRun.lean`). On a payment of 50000 cents, the three statements of `charge` set the fee, cap it and set the total. With a budget of 3 the answer is `none`, though the first statement ran: the cap's assignment sits four levels down, and `exec` never returns a half-finished state. Because `exec` is structural recursion on the budget, `decide` runs a closed program inside a proof:

```lean
example : exec 4 charge big = some { amount := 50000, fee := 500, total := 50500 } := by
  decide
```

**The real mistake: an evaluator with no budget.** Written without fuel, the loop row calls the evaluator on the same loop command, which is not smaller, and Lean refuses the definition (`demos/RunWithoutFuel.lean`). The heart of the message:

```text
Cannot use parameter #2:
  failed to eliminate recursive application
    run (Cmd.loop t c) (run c s)
```

"While true, skip" has no final state, so no total function returns one for every program. The fix is fuel, as in 09-04.

**Two more mistakes.** Fuel is not only for loops, and it does not count statements: the loop-free payment, three statements long, returns `none` on a budget of 3. And a run is a test, not a proof; the doc comment's "never more than 500 cents" is a sentence for people, which Lean never checks (M75).

**For programmers.** `Cmd` is an abstract syntax tree and `exec` a tree-walking interpreter with a depth limit, defined inside the logic: the function you run with `#eval` is the one later lessons prove things about.

**For mathematicians.** `exec` is a big-step semantics with a step index: a family of total functions, one per budget, agreeing wherever they answer.

**Read more.** C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12(10), 1969, gives proof rules for assignment, sequencing and the while loop of a language much like this one. T. Nipkow and G. Klein, *Concrete Semantics* (Springer), chapter 7, defines a big-step semantics for a while language in a proof assistant.
<!-- lint-allow: number reason=a journal volume and a book chapter, not counts -->

## 22-02 · Hoare triples and weakest preconditions

**The idea.** A run is a test: one start state, one budget. A **Hoare triple** `Triple P c Q`, read "the triple P, c, Q", is a promise about every run: a run of `c` that starts in a state meeting the **precondition** P and finishes ends in a state meeting the **postcondition** Q. Runs that never finish are not covered (**partial correctness**). The triple is a structure with one field, `holds`.

Condition A is *weaker* than B when every state meeting B meets A. The **weakest precondition** of `c` for Q is the largest set of safe start states: those from which every finished run ends in Q. The chapter computes it backward with `wp c Q`: an assignment substitutes, a sequence composes from the last statement to the first, a branch splits, and a loop only restates the question (22-03). `wp_sound` shows the computed `wp` is safe; `wp_complete` in `demos/TinyLang.lean`, which needs `exec_mono`, shows it is the largest, so `Triple P c Q ↔ ∀ s, P s → wp c Q s`. `seq_rule` chains two triples through a middle condition R. Because `wp` ignores runs that never finish, it is Dijkstra's weakest *liberal* precondition.

**Worked example** (`examples/ChargeCapped.lean`). The fee cap: no total is more than the amount plus 500 cents. `apply triple_of_wp`, `intro s _`, then `simp only [charge, wp]` leaves one `if`, with every `fee` replaced by `s.amount * 3 / 100` and the cap branch by 500. `split` gives one goal per branch. In the branch without the cap, the hypothesis reads `¬decide (…) = true`; `simp at hfee` turns it into a plain inequality, and `omega` closes both goals.

**The real mistake: a promise that does not hold.** With the bound written as 400 (`demos/FeeBoundWrong.lean`), `omega` fails in both branches and describes the states that break it. In the capped branch:

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 501
  -99 ≤ 100*a - 3*b ≤ 0
where
 a := ↑(s.amount * 3) / 100
 b := ↑s.amount
```

`a` is the uncapped fee, 3 percent of the amount `b` rounded down, and every amount whose fee is capped breaks the bound.

**Two contracts that verify and say nothing.** A precondition no state meets proves every postcondition: `charge_million` promises a total of one million cents for amounts below zero, and builds (`demos/EmptyPrecondition.lean`, M60). The defence is a witness, one state that meets the precondition. A postcondition every state meets passes every program: `total ≥ 0` holds for `charge` and for `chargeNothing`, which sets the total to zero (`demos/WeakPostcondition.lean`, M75). The defence is a kill: a wrong program the postcondition rejects, as `chargeNothing_killed` does with `amount ≤ total` (`examples/ChargeNothingKilled.lean`).

**For programmers.** Preconditions and postconditions are design-by-contract `requires` and `ensures`, proved for every input; `wp` is symbolic execution run backward.

**For mathematicians.** `wp c` is a predicate transformer: preimage for an assignment, case split for a branch, composition in reverse order for a sequence.

**Read more.** C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12(10), 1969. E. W. Dijkstra, "Guarded commands, nondeterminacy and formal derivation of programs", *Communications of the ACM* 18(8), 1975, introduces weakest preconditions. T. Nipkow and G. Klein, *Concrete Semantics* (Springer), chapter 12, on Hoare logic and verification conditions for a while language.
<!-- lint-allow: number reason=journal volumes and a book chapter, not counts -->

## 22-03 · Loop invariants

**The idea.** `wp` cannot be computed for a loop by a fixed stack of substitutions: a loop runs its body a different number of times from different states, so its line of `wp` only restates the question, "every finished run ends in `Q`". Instead you supply an **invariant**, a statement about the state that holds every time the loop is about to test its condition, and `loop_rule` turns it into three obligations. **`start`**, before the loop: the precondition gives the invariant. **`step`**, on each pass: the invariant and the condition give, through `wp` of the body, the invariant again. **`finish`**, at the exit: the invariant and the failed condition give the postcondition. A run of any length is covered, because the proof of `loop_rule` is an induction on the budget, which bounds the number of passes; the invariant is that induction's hypothesis.

The invariant is not the condition. At the exit the condition is false, every time, and the invariant must hold there too. A good invariant must not imply the condition, so that it can survive the last pass, and with the failed condition it must give the postcondition. An invariant that implies the condition holds at no exit: either no run from the precondition stops, or the start or the step fails.

**Worked example** (`demos/RetryInvariant.lean`). A client retries while `tries < limit`, adding one each time. From `tries = 0` it stops with `tries = limit`, and the invariant is `tries ≤ limit`:

```lean
theorem retry_exact :
    Triple (fun s => s.tries = 0) retryLoop (fun s => s.tries = s.limit) := by
  apply loop_rule _ (fun s => s.tries ≤ s.limit) _
  · intro s h
    omega
  · intro s hinv ht
    simp only [wp]
    omega
  · intro s hinv ht
    omega
```

**The real mistake: the condition as the invariant.** With `tries < limit` (`demos/ConditionAsInvariant.lean`), the step asks for `tries + 1 < limit` and `omega` fails:

```text
omega could not prove the goal:
a possible counterexample may satisfy the constraints
  a ≥ 0
where
 a := ↑s.tries
```

Read the report with the state: the goal fails exactly when `tries + 1 = limit`, on the last pass. For any value of `tries`, a limit of `tries + 1` makes that pass happen, which is why the counterexample puts no bound on `tries` beyond `a ≥ 0`. No tactic can save this invariant.

**Two more mistakes.** Running `omega` on the step before `simp only [wp]`: the goal is still a `wp`, which `omega` cannot see into. And dropping the bound from an invariant, such as `i ≤ n` in the odd squares: the exit then gives only `¬(i < n)`, and the finish fails, although no run ever passes `n`. The invariant has to say what the proof needs, not only what is true.

**A loop that never stops.** `spin`, "while true, do nothing", meets `Triple (fun _ => True) spin (fun _ => False)` (`demos/SpinForever.lean`): a triple is **partial correctness**, about the runs that finish, and `spin` has none. **Total correctness** also asks that every run stops, which needs a measure that each pass makes smaller.

**For programmers.** An invariant is the `// invariant:` comment at the top of a loop, checked on every finished run instead of the runs you test.

**For mathematicians.** `loop_rule` is Hoare's while rule, {I ∧ b} c {I} ⟹ {I} while b do c {I ∧ ¬b}, with consequence applied on both sides; choosing `I` is strengthening an induction hypothesis. The loop's weakest liberal precondition is the greatest fixed point of F(X) = (b ∧ wp c X) ∨ (¬b ∧ Q); an invariant is a post-fixed point, and the while rule is fixed-point induction.

**Read more.** R. W. Floyd, "Assigning meanings to programs" (1967), attaches invariants to the loops of a flowchart. C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12(10), 1969, states the while rule. E. W. Dijkstra, "Guarded commands, nondeterminacy and formal derivation of programs", *Communications of the ACM* 18(8), 1975, defines the weakest precondition.
<!-- lint-allow: number reason=publication years and journal volumes, not counts -->

## 22-04 · Sound and complete

**The idea.** A search that may answer "not found" makes two promises. **Sound**: an answer it gives is right; for `bsearch`, if it returns `some idx`, then cell `idx` holds the target. **Complete**: it misses nothing; if the target is in the window, the result is not `none`. Each promise alone admits a lazy search: one that always returns `none` is sound, one that always answers cell 0 is complete. The chapter's opening search, `bsearchFast`, is sound and returns `none` for 8, which is in cell 1 of `stamps`. Its soundness theorem is silent about that run, because its hypothesis is a `some` answer.

**The invariant.** Completeness is stated for any window `lo` to `hi - 1`, not for the whole array, because each recursive call searches a smaller window and the induction hypothesis must talk about it. That general statement is binary search's invariant: if the target is in a cell `j` with `lo ≤ j < hi`, the search of that window returns something. `fun_induction bsearch …` opens four cases, one per branch. The two that recurse must show the target's cell is in the half that is kept, and only there is sortedness used: if the middle cell is too small and the target's cell `j` were at or left of `mid`, sortedness would give `arr[j] ≤ arr[mid] < target`. The case with an empty window has hypotheses that contradict each other.

**The mistake it catches.** Replaying the proof on `bsearchFast`, which keeps `lo` to `mid - 2`, leaves one goal open in the branch where `j` is left of `mid` (`demos/OffByOneCaught.lean`):

```text
hjm : ¬mid ≤ j
⊢ j < mid - 1
```

`j = mid - 1` is a real counterexample: the cell the left half leaves out. On `stamps` it is the cell that holds 8.

**Two more mistakes.** Stating completeness only for the whole array, from 0 to `arr.size`: a theorem only about the whole array says nothing about the smaller windows the recursive calls search, so the recursive cases have no hypothesis to use (lesson 08-04: state the claim for every value the recursion visits). And forgetting that sortedness is an assumption nobody checks at run time: on the log written out of order, `#[8, 3, 40, 15, 21]`, the search for 8 returns `none` although 8 is in cell 0 (`examples/BsearchComplete.lean`). The program is not broken; its precondition is.

**Worked example** (`examples/PartitionPoint.lean`, the partition point): for a predicate that stays true once true, bisection returns the least number in `lo` to `hi - 1` where it holds, or `hi`. Its "hit" half (when the answer is below `hi`, the predicate holds there) needs nothing of the predicate; its "nothing missed" half (every number before the answer fails) needs the order. The file proves the first fact both halves rely on, that the answer lies between `lo` and `hi`, by `fun_induction` and `omega`, with no hypothesis on the predicate.

**For programmers.** Sortedness is a precondition nobody checks at run time. Indices here are unbounded `Nat`; in fixed-width code the midpoint `(lo + hi) / 2` can overflow (chapter 23).

**For mathematicians.** `SortedArr` is monotonicity of index to value; completeness says bisection never discards the half that contains a preimage.

**Read more.** C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12(10), 1969; D. E. Knuth, *The Art of Computer Programming*, volume 3, section 6.2.1 (searching an ordered table). <!-- lint-allow: number reason=a journal volume, issue, year and a book section, not counts -->

## 22-05 · Lean's shipped tools

Experimental: this section describes tools that are experimental on the course's pinned Lean. Nothing else in the course depends on it.

**The idea.** Lean's library ships a program logic, `Std.WP` (`import Std.WP`, `open Std.WP`), for ordinary functions in `Id` written with `do`. Its triples are written `⦃ P ⦄ prog ⦃ Q ⦄` (typed `\{{` and `\}}`) and read "the triple P, prog, Q": the precondition is a proposition and the postcondition a predicate on the returned value. The tactic `vcgen` turns such a triple into **verification conditions**, propositions whose proofs together prove the triple. For a loop you supply the invariant with `vcgen invariants`; its arguments are the part of the list already read, the part still to read and the loop's variable. The conditions it hands back are the obligations of `loop_rule` from 22-03: before the loop, each pass, and at the exit (when the exit condition is the postcondition itself, there is no goal for it). A **contract** puts the promise on a definition: `ensures r => …` after an `Id` result type is proved while the definition is elaborated and yields a theorem `<name>.spec`.

**A worked example.** `pickTimeout` in `demos/ContractCheck.lean` returns the larger of two timeouts and carries `ensures r => r ≥ client ∧ r ≥ server`. Lean proves the clause and records `pickTimeout.spec`. The same clause on a version that returns the smaller timeout is rejected, with one unproved condition for each branch of its `if`. The clause `ensures r => r ≥ 0` on a function that returns 0 is accepted: it rules nothing out.

**Real mistakes.**

- Reading the experimental warning as "not checked". The option `experimental.vcgen` only silences the warning; the kernel checks the theorem either way, and `demos/VcgenLoop.lean` lists the standard axioms for it.
- Trusting a weak postcondition. `totalLatency_weak` proves `r ≥ 0` for the latency total, and so would any function at all. Name a wrong function the postcondition rejects.
- Porting `mvcgen` code by search and replace. Older code states triples in the `Std.Do` notation; `vcgen` refuses those triples on this pin (`demos/MvcgenLegacy.lean`).

One more: a contract on a plain function. `demos/ContractPure.lean` gives `pickTimeout` the type `Nat → Nat → Nat`, and the first error is:

```text
error: failed to synthesize instance of type class
  WP Nat Nat Prop ?m.1
```

A `Nat` is a number, not a program, so there is no weakest precondition to compute. The fix is the result type `Id Nat` and a `do` body.

**For programmers.** `vcgen` does the job of the verification-condition generator inside program verifiers such as Dafny or Why3: you write the invariant, the tool writes the obligations, and a decision procedure (here `grind`) closes them.

**For mathematicians.** A verification condition is a lemma the proof needs, computed from the program's shape as 22-02 computed `wp` by hand. Choosing the invariant is still the creative step.

**Read more.** The [Lean release notes](https://lean-lang.org/doc/reference/latest/releases/) for what changed between releases; C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12(10), 1969; E. W. Dijkstra, "Guarded commands, nondeterminacy and formal derivation of programs", *Communications of the ACM* 18(8), 1975. <!-- lint-allow: number reason=publication years and journal volumes, not counts -->
