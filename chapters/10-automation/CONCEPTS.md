<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 10 · Automation, honestly

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states step by step and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Every tool in this chapter is a procedure, not a mathematician. Each one has a **territory**, the shape of goal it was built for, and a rule you can say in one sentence. Outside its territory a tool does not "try harder"; it stops, and its message says why. Figure I26 in 10-02 draws the territories as a rough map: they overlap, and their borders are not exact.

![Figure I26: each decision procedure has a typical territory, the territories overlap, and their borders are rough.](figures/I26-map-of-decision-procedures.svg)

| Tool | Its rule in one sentence | Typical territory | When it stops without a proof | What to do next |
|---|---|---|---|---|
| `simp` (10-01, 10-05) | rewrite left to right with every lemma in the simp set until none matches | goals that equations from the library, or from your brackets, reduce | no progress; a residue it cannot shorten; `False`; a loop that hits the recursion limit | name the lemma or definition; finish the residue with a decider; on `False`, fix the statement |
| `decide` (10-02) | find a `Decidable` instance and evaluate its `Bool` | closed claims (no free variables) whose instance evaluates within Lean's limits, such as a bounded `∀` over a fixed list | a free variable; no instance, because a name hides the shape; the recursion limit; or it proves the claim false | close the statement, unfold the name, or name a witness yourself |
| `omega` (10-02) | linear arithmetic over `Nat` and `Int`; anything else is an atom | sums, multiples by numerals, `/` and `%` by numerals, truncated subtraction | it prints the constraints it could not rule out, with the term each letter stands for, or says it found no usable constraints (also for a false claim) | read the atoms: a product, a function call or a missing hypothesis; then test inputs |
| `grind` (10-03) | put facts on a shared board, merge equal terms, fire lemmas by pattern, do arithmetic and case splits | equalities, congruence, definitions you name, linear arithmetic, products multiplied out | it prints the facts it had and an assignment of values | check the values against the real definitions: a black box or a real counterexample |
| `try?` (10-04) | run a list of the tools above and print each call that closed the goal | whatever the tools on its list close | it fails and prints no list | test small inputs; the claim may be false |

The last column is the habit the chapter trains, and 10-05 adds the one after it: when a tool closes the goal, write the fact each automated line used.

## 10-01 · `simp` is `rw` in a loop with a stopping rule

**The idea.** `simp` is `rw` in a loop with a stopping rule. A **simp lemma** is a proved equation, or an iff, that `simp` uses left to right only. `simp` takes every lemma in its **simp set**, finds any part of the goal that matches a lemma's left side, writes the right side instead, and looks again. When no lemma matches anywhere, the goal is in **normal form** for that set: if it is `True`, `simp` closes it; otherwise the rest, the **residue**, stays as the new goal. After rewriting, every form of `simp` also uses a few built-in closing rules that are not in your list, such as `eq_self` (`a = a` is `True`). That check sees two sides as equal once numeral arithmetic such as `0 + 1` is computed; it does not unfold `n + 0` or your own definitions (`demos/SimpNumerals.lean`: `simp only []` closes `n + (0 + 1) = n + 1` and makes no progress on `n + 0 = n` or `g 2 = 3`). A bare `simp` also computes `2 + 3` inside a goal, decides a comparison of numerals such as `2 < 5`, and takes the branch of an `if True` or `if False` (`demos/SimpDecidesIf.lean`). Commutativity is not in the default set (`demos/SimpNoProgress.lean`), but `simp` can use it when you list it: it recognises a lemma whose sides are the same terms in another order and rewrites with it only when the result comes earlier in a fixed order, so `simp [Nat.add_comm]` stops (`demos/SimpCommOrdered.lean`).

The simp set decides everything. A bare `simp` uses every lemma tagged `@[simp]` that your file can see. `simp [l]` adds `l`; a definition of your own in the brackets lets `simp` unfold it. `simp only [l]` uses `l` and nothing else. `simp?` prints the `simp only` call that repeats a `simp`; you shrink it to the smallest proof you can read that names what it uses. `simp at h` rewrites a hypothesis; `simp_all` rewrites every hypothesis and the goal with each other. `simp` does not search: where no lemma matches, it makes no progress.

**For readers who program.** It is a rewrite pass run to a fixed point. Tagging an equation in both directions gives two rules that undo each other, and the pass never ends.

**For readers who write proofs.** `simp` computes normal forms in a term-rewriting system. Termination and confluence are the author's job; Lean checks neither when you tag a lemma. Knuth and Bendix (below) is the classic reference.

**Worked example.** `totalWait [d] = d`: a bare `simp` makes no progress, because `totalWait` is your own definition; `simp [totalWait]` unfolds it and closes the goal (`demos/SimpUnfoldsListed.lean`).

**Real mistakes.** First, two tagged lemmas that undo each other. Each is true, and `simp` still fails:

```lean
/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example (a b : Nat) : double (a + b) = double a + double b := by
  simp
```

The comment is Lean's message, pinned by `#guard_msgs` (`demos/SimpLoop.lean`). Tag one direction only, with the more complicated side on the left (`demos/SimpOneWay.lean`).

Second, a `simp only` list that misses a lemma. The goal that is left names the piece no lemma touched; here `[].length` after `simp only [List.length_append]` (`demos/SimpOnlyMissing.lean`). Adding `List.length_nil` leaves `… + 0`, which needs `Nat.add_zero` as well (`demos/SimpOnlyAddZero.lean`).

Third, expecting `simp` to find a proof. On `a ∣ a * b`, which `Nat.dvd_mul_right` proves by name, no lemma matches, and `simp` reports no progress (`demos/SimpNoProgress.lean`).

**Read more.** The Lean reference manual, [The Simplifier](https://lean-lang.org/doc/reference/4.36.0/The-Simplifier/), including its section on terminal and non-terminal uses of `simp`; the docstring of `simp` in Lean's source, `Init/Tactics.lean`; Donald Knuth and Peter Bendix, "Simple word problems in universal algebras" (1970), for termination and confluence of rewriting systems.

## 10-02 · Deciders: `decide`, `Decidable`, `omega`

**The idea.** A decider for a class of questions stops on every question of the class with a correct yes or no. Lean's tools approximate that: on a goal in its territory a tool proves the goal, says the goal is false, or stops for a reason that is not about truth (a free variable, a definition that hides the shape, a limit). Only the second outcome is a "no".

`decide` works on closed statements: no free variables (a variable bound by `∀` or `∃` inside the statement is fine). Instance search finds a `Decidable` instance by the goal's shape, without unfolding your definitions; evaluation then runs every definition it meets. An instance holds a `Bool`, the computed answer, and `reflects_decide`, evidence that the `Bool` tells the truth. Closed is not enough: `∀ n : Nat, n + 0 = n` has no instance (`demos/DecideUnbounded.lean`), while a `∀` over a bounded range does. A program's `if p` reads the same `Bool`, so an `if` on an arbitrary proposition does not compile without classical logic; with `open Classical` it compiles as `noncomputable`, and nothing can run it (`demos/IfClassical.lean`).

`omega` handles linear arithmetic over `Nat` and `Int`, with variables. Everything else, such as `x * y`, `f x` or `xs.length`, is an atom, an unknown number. Its documentation says it is not yet a full decision procedure: it usually proves a true claim of this kind, not always (`chapters/11-stuck/demos/RemainderSplit.lean` pins one it does not prove in one step).

**For readers who program.** A `Decidable` instance is a function that returns a `Bool` with a proof that the `Bool` is right; `if p` needs one to branch on. A limit works like a timeout: the run was cut short, no test failed.

**For readers who write proofs.** Presburger (1929) showed that integer arithmetic with addition, and no multiplication of variables, is decidable; with multiplication it is not, by the work of Gödel and Church. `omega` follows Pugh's Omega test without its "dark" and "grey shadows". Outside the fragment, the move is often yours: name a divisor, or multiply out a product.

**Worked example.** A number whose last digit is 3 is odd. `omega` proves it (`demos/OmegaTerritory.lean`, `odd_of_last_digit_three`): the remainders are by fixed numbers, and the variable `n` is no obstacle. The same file pins `decide` refusing the claim because of `n`.

**Real mistakes.** First, `decide` on a goal with a variable. The message names the goal it refused:

```text
error: Expected type must not contain free variables
```

Make the statement closed (a bounded `∀` over a fixed list), or use a tool that handles variables.

Second, `decide` on a name that hides the shape, here `¬ Prime 91`:

```text
error: failed to synthesize
  Decidable ¬Prime 91
```

Unfold the definition first. Even then, evaluation can hit the recursion limit (`demos/DecideLimit.lean`, at 173 and 221); name a divisor instead.

Third, reading an `omega` failure as a verdict. On `x ≤ y → x * x ≤ y * y` its report lists constraints over letters, two of them the product atoms, and no values (`demos/OmegaProduct.lean`); the claim is true and outside the territory. On the false `x - 1 + 1 = x` it reports no usable constraints and suggests unfolding definitions, although there are none (`demos/OmegaHook.lean`): the report describes its facts before it splits the "or" that the negated equation becomes, and `x = 0` sits inside a branch (`demos/OmegaHookTrace.lean`). Test `x = 0`.

**Read more.** The Lean reference manual on [`decide`](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/#decide) and [`omega`](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/#omega); William Pugh, "The Omega test: a fast and practical integer programming algorithm for dependence analysis" (1991); *Theorem Proving in Lean 4*, the chapter on type classes, for how instances are found.

## 10-03 · `grind`

**The idea.** `grind` works like a whiteboard shared by several engines (its docstring's picture). Every fact it learns goes on the board, and terms known to be equal go into one bucket: a class of the smallest congruence relation that contains the hypotheses. **Congruence closure** applies the rule "equal inputs give equal outputs" until nothing changes: if `a` and `b` share a bucket, so do `f a` and `f b`. **E-matching** uses a fact with a "for all", such as `∀ n, f (n + 1) = f n + 2`, by treating a part of it as a pattern and writing an instance on the board for every matching term, up to the buckets and up to numerals (`f 3` matches `f (n + 1)` with `n := 2`). Each instance brings new terms that can match again, so `grind` works in bounded rounds (`demos/GrindRounds.lean`). An **arithmetic** engine handles linear facts and also multiplies out polynomials (`demos/GrindPolynomial.lean`), and **case splits** take `if` and "or" apart. `grind` proves a goal by contradiction: it adds the negation of the goal and hunts for a clash.

`grind` treats your definitions as unknown functions unless told: name `f` (`grind [f]`) or tag it `@[grind]`; a tagged or named lemma about `f` lets it use what the lemma says. Besides the facts and its built-in engines, plain `grind` uses the library's `@[grind]` lemmas; `grind only [f]` uses exactly the lemmas you list.

**For readers who program.** Buckets work like a union-find structure kept consistent with function calls. A definition `grind` was not told is an opaque function, like an external call in a static analyser.

**For readers who write proofs.** Congruence closure is the substitution rule for equality, `a = b` gives `f a = f b`, applied to every pair of terms without being asked. The values in a `grind` failure satisfy what it knew; they refute the statement only when it knew every definition the statement depends on.

**A worked example.** From `a = b` and `f b = c`, conclude `f a = c` for any `f : Nat → Nat`. `grind` closes it with no lemma (`demos/GrindCongruence.lean`): `a`, `b` share a bucket, so `f a` joins `f b`, which shares a bucket with `c`. `omega` cannot: `f a` and `f b` are unrelated atoms to it, and its report (`demos/OmegaCongruence.lean`) names `f a` as a letter of its own:

```text
 g := ↑(f a)
```

**Real mistakes.**

- *Reading a `grind` assignment as a bug report.* In `demos/GrindBlackBox.lean`, `grind` was not told `clampBackoffMs`, and its assignment gives the clamp a value the real clamp would not return at those inputs. Name the definition.
- *Fixing the tactic when the statement is wrong.* In `demos/GrindMissingHyp.lean`, `grind` knew the definition, and its values, a minimum of `1` above a maximum of `0`, are real inputs that break the statement. The fix is the hypothesis `minMs ≤ maxMs`, not a different tactic.
- *Expecting `omega` to compute inside a function's argument.* After `have h1 := hf 0`, the hypothesis mentions `f (0 + 1)` and the goal `f 1`, two atoms to `omega` (`demos/ProgressionAtoms.lean`). Its report lists only `f 0`, `f 1`, `f 2` and `f 3`: `omega` used each `h` to eliminate its `f (k + 1)` atom, and what is left has no equation linking `f 3` to the rest. `simp at h1` normalises the argument, or `grind` does both steps.

**Read more.**

- The Lean reference manual, [the `grind` tactic](https://lean-lang.org/doc/reference/4.36.0/The--grind--tactic/), and its section on [error messages](https://lean-lang.org/doc/reference/4.36.0/The--grind--tactic/Error-Messages/).
- Greg Nelson and Derek C. Oppen, "Fast decision procedures based on congruence closure", *Journal of the ACM* 27(2), 1980, https://doi.org/10.1145/322186.322198.
- Leonardo de Moura and Nikolaj Bjørner, "Efficient E-matching for SMT solvers", CADE-21, 2007, https://doi.org/10.1007/978-3-540-73595-3_13.

## 10-04 · `try?` and the suggestion workflow

**The idea.** `try?` runs a list of automation tactics on the goal and prints every call that closed it. It also keeps one of those proofs, so a theorem whose proof is `try?` alone is finished (`demos/TryCloses.lean`). Nothing on the list is a guess, and the order of the list is not a ranking. The question is which of these proofs you want in your file.

The workflow has four stations (figure I67). **Ask**: put `try?` where the proof goes. **Read**: for each call, does your course's checker accept it (no option, modifier or lemma the course has not introduced); what does it name; can you say why it works? **Shrink**: keep the smallest call that still closes the goal and names what the proof needs, and delete `try?`. **Explain**: one sentence saying why the goal holds. `simp?` (lesson 10-01) is the same workflow for `simp` alone.

**For readers who program.** `try?` is an editor's quick-fix list: each entry makes the red underline go away, and you accept one only after reading its diff. The checker refusing `+arith` is your project's lint rule refusing a fix the editor offered.

**For readers who write proofs.** A suggestion certifies that the goal is true, not why. The shrunk call should point at the reason, here the definition's three branches, and the sentence you write is the proof a reader can follow.

**A worked example.** For the clamp's upper bound, `try?` prints a list of calls (`demos/TrySuggestions.lean`). One adds anchors such as `#5cb9`, names `grind` invents to refer to a term, which no reader can check; one is a `grind =>` script; one uses the modifier `=`. The checker accepts all of them, so the reading is yours. The one to keep is `grind only [clampBackoffMs]`: it names the definition and nothing else. Shrinking means the smallest proof you can read that names what it uses. A `grind only [names]` call in which the course has taught every word is an acceptable shrink; prefer two lines, such as `simp only [List.length_append]` then `omega`, when the proof has two steps of different kinds and a reader should see each.

Two combinators come with it. `try t` runs `t` and carries on even when `t` fails, so it can hide a mistake: in `demos/TryHidesFailure.lean` a `simp only` line that names the wrong lemma fails silently, and the error appears on the next line instead. `first | a | b` runs the first alternative that succeeds; when all fail, it reports only the last failure.

**Real mistakes.**

- Pasting the first suggestion. For the lengths goal it is `simp +arith`, and the checker refuses the `+arith` option because the course has not introduced it.
- Reading the error of a `first` block as the whole story. `first | omega | decide` on `x - 1 + 1 = x` shows only decide's refusal:

```text
error: Expected type must not contain free variables
```

  omega's report is dropped. Run `omega` alone, or put it last, to read it.

- Hiding a failure with `try`. omega's report one line later lists `(xs ++ ys).length` as an atom; the real mistake is the `simp only` line above it:

```text
c := ↑(xs ++ ys).length
```

- Searching harder when `try?` finds nothing. On `x - 1 + 1 = x` it prints no list because the claim is false at `x = 0` (lesson 10-02). Test small inputs first.

**Read more.** The Lean reference manual's [tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); *Theorem Proving in Lean 4*, the chapter on tactics, for `try`, `first` and `all_goals`.

## 10-05 · When automation hides the idea

**The idea.** `simp` rewrites with every lemma in its simp set, left to right, and stops when no lemma matches any part of the goal. It does not always finish. It ends in one of five ways (figure I65): the goal is closed; a smaller goal is left, the **residue**, for the next tactic; the residue is `False`; nothing matched and `simp` reports that it made no progress; or the simp set never reaches a normal form and Lean's recursion limit stops it. Each simp lemma is a proved equation, so every rewrite keeps the goal true exactly when it was true before. A residue of `False` therefore means that the goal as written is false, unless the hypotheses clash. The everyday pattern is **normalise, then decide**: `simp only [..]` with named lemmas rewrites the goal into the territory of a decider such as `omega`, and the decider answers. `simpa using h` simplifies the goal and the hypothesis `h` with the same simp set, then closes the goal with the simplified `h`.

![Figure I65: one goal before and after simp, and the five ways simp ends.](figures/I65-before-and-after-simp.svg)

**For readers who program.** A non-terminal `simp` is a dependency on the library's simp set: a new simp lemma in the next version can change the residue and break the line after it. Naming the lemmas with `simp only` pins that dependency.

**For readers who write proofs.** `simp` is a rewriting system, not a search. Mathlib has tactics for polynomial identities, such as `ring`; core Lean has no `ring`. `grind` (10-03) also multiplies out polynomials (`demos/GrindPolynomial.lean`), but on the Essentials path you multiply out by hand: here `Nat.mul_add` and `Nat.add_mul` do it, and `omega` adds up. No such tactic prints the idea behind a formula.

**Worked example** (`demos/SimpaBothSides.lean`). `h : (log ++ [e]).length = n` and the goal `(e :: log).length = n` say the same thing in different words. `exact h` is refused. `simp at h` turns `h` into `log.length + 1 = n`, `simp` turns the goal into the same statement, and `exact h` closes it. `simpa using h` does all three in one line. `examples/SumTo.lean` finishes chapter 08's `sumTo` the same way: `simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢`, then `omega`.

**The real mistakes.**

- Expecting `simp` to close a goal it can only shorten. On `(xs ++ ys).length = ys.length + xs.length` it stops with the two lengths in different orders, and `omega` finishes (`demos/SimpResidue.lean`).
- Trying more tactics on a `False` residue. On `n = n + 1`, `simp` leaves `False` with no hypothesis to use (`generated/out/10-automation/demos/SimpToFalse.txt`):

```text
error: unsolved goals
n : Nat
⊢ False
```

  The statement is false for every `n`; fix the statement.
- Multiplying out the goal and not the hypothesis. `omega` then sees the goal's `k * k` and the hypothesis's `k * (k + 1)` as unrelated atoms and fails; its report never mentions `k * (k + 1)` (`generated/out/10-automation/demos/SumToAtoms.txt`):

```text
where
 a := ↑(sumTo k)
 b := ↑k * ↑k
 c := ↑k
```

  Rewrite both, with `at ih ⊢`.
- Taking a green check for an explanation (M47). After every automated close, write the fact each automated line used.

**Read more.** The tactic reference of the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), on `simp`, `simpa` and `omega`.
