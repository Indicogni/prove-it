---
id: 06-06
title: Negating quantified statements
minutes: 34
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Classical.not_forall, not_exists]
requires: []
lens: both
lab: proof-theater
lab_model: 06-quantifiers/examples/PushNegation
figures: [I149, I150]
recall: [06-05-a, 05-06-a, 05-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 06-05}} on the order of quantifiers, which "assume the opposite" move needs a classical axiom ({{lesson 05-06}}), and what `¬p` means ({{lesson 05-03}}). The third carries this lesson. `¬p`, read "not p" and typed `\not`, is `p → False`: a proof of it is a function that turns any proof of `p` into a proof of `False`.

## COMMIT

To refute a statement is to prove its negation. A negation in front of a quantifier is hard to read: `¬ ∀ n, …` and `¬ ∃ n, …` say what is not the case. This lesson moves the `¬` inward until it sits next to the property itself, where a statement says what *is* the case. Predict how.

```commit
id: a
kind: choice
prompt: The hook's statement A is `∀ n : Nat, ∃ m, m > n`. Which statement says the same as `¬ ∀ n : Nat, ∃ m, m > n`, with the `¬` moved all the way in, next to `m > n`?
choice: x | `∀ n, ∃ m, ¬ m > n` | misc=negate-body-only
choice: y | `∃ n, ∀ m, ¬ m > n` | correct
choice: z | `∃ n, ∃ m, ¬ m > n` | misc=flip-first-only
feedback: x | This negates the body and keeps both quantifiers. Test it: for every `n`, take `m := n`; no number is above itself, so it is true. A is true as well, and a statement and its negation are never both true. So this cannot be A's negation.
feedback: y | Right. Both quantifiers flipped as the `¬` moved past them. It reads "some `n` has no number above it", which is false on `Nat`, as the negation of a true statement must be.
feedback: z | The outer `∀` flipped, the inner `∃` did not. Test it: `n := 0` and `m := 0` make it true, and A is true too, so it cannot be A's negation. The `¬` changes every quantifier it passes, not only the first.
```

```commit
id: b
kind: choice
prompt: Two directions link "not every `x` has `P`" and "some `x` lacks `P`". Which direction needs a classical axiom in Lean?
choice: x | From `∃ x, ¬ P x` to `¬ ∀ x, P x`. | misc=counterexample-needs-classical
choice: y | From `¬ ∀ x, P x` to `∃ x, ¬ P x`. | correct
choice: z | Neither: Lean treats the two statements as the same definition. | misc=not-forall-constructive
feedback: x | This is refuting a `∀` by a counterexample. Assume the `∀` (`intro`), open the box, use the `∀` at the number inside, and the box's proof refutes the result. Every step is from {{lesson 05-03}} to {{lesson 06-03}}; nothing classical is needed.
feedback: y | Right. To prove an `∃`, a proof must name an `x`. "Not every `x` has `P`" says that some `x` fails, but not which one, so the proof has to assume the answer exists, like excluded middle in {{lesson 05-06}}.
feedback: z | They are different statements: one is a function into `False`, the other is a box holding a witness. Lean proves each from the other, and the reveal prints what each direction costs.
```

## LAB

:::lab proof-theater model=06-quantifiers/examples/PushNegation caption="What you're looking at: the negation of the hook's statement B with ¬ moved all the way in, proved, then used to refute B a second way."
Step through `every_bound_fails`, then `no_largest_from_push`. Before each step, predict the goal. After `intro m`, what must you build, and which number would you put in it? In the second theorem, after `rintro`, which number does the next line hand to `every_bound_fails`, and why that one?
:::

:::reveal a
`∃ n, ∀ m, ¬ m > n`. The `¬` moves one quantifier at a time, and each quantifier it passes flips:

1. `¬ ∀ n, ∃ m, m > n`: the start.
2. `∃ n, ¬ ∃ m, m > n`: past the `∀`, which became `∃` (the law {{name Classical.not_forall}}).
3. `∃ n, ∀ m, ¬ m > n`: past the `∃`, which became `∀` (the law {{name not_exists}}).

Figure I150 in REASON draws the same three lines. Read the result aloud: "some natural number has no number above it". That is false, as the negation of the true statement A must be.
:::

:::reveal b
From `¬ ∀ x, P x` to `∃ x, ¬ P x`. `demos/NegationAxioms.lean` proves both directions and pins what `#print axioms` reports for each:

```lean
/-- One counterexample refutes "for all". -/
theorem not_forall_of_exists_not {α : Type} {P : α → Prop} (h : ∃ x, ¬ P x) : ¬ ∀ x, P x := by
  intro hall
  obtain ⟨x, hx⟩ := h
  exact hx (hall x)
```

```lean
/-- info: 'NegationAxioms.not_forall_of_exists_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_forall_of_exists_not
```

```lean
/-- "Not for all" gives a counterexample, through the library's classical lemma. -/
theorem exists_not_of_not_forall {α : Type} {P : α → Prop} (h : ¬ ∀ x, P x) : ∃ x, ¬ P x :=
  Classical.not_forall.mp h
```

```lean
/-- info: 'NegationAxioms.exists_not_of_not_forall' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms exists_not_of_not_forall
```

The counterexample direction is three lines you already know. The other direction calls a library law, and `Classical.choice` appears in its list.
:::

## REASON

### Refuting is proving a negation

If you picked "negate only the body", you kept the quantifiers and changed the property. Commit a's feedback tested that answer: it came out true, alongside A. A negation has to be false wherever the statement is true, so the quantifiers must change too.

Start from what a negation is. `¬ P` is `P → False` ({{lesson 05-03}}). So there are two ways to refute a quantified statement, one per quantifier:

- To prove `¬ ∀ x, P x`, assume the `∀` with `intro h` and reach `False`. Usually you apply `h` to one value where `P` fails ({{lesson 06-01}}): one **counterexample**, a value that breaks a "for all".
- To prove `¬ ∃ x, P x`, assume the box and open it with `rintro ⟨x, hx⟩` ({{lesson 06-03}}), then reach `False` from a fixed but unknown `x` with `hx : P x`.

Both work on the statement as written. Moving the `¬` inward rewrites the statement into a form that says positively what to find or what to check.

The first way is the counterexample card of the proof-patterns map from {{lesson 03-04}}, drawn dotted there because it waited for this chapter:

:::figure I149 caption="What you're looking at: the proof-patterns map from 03-04, drawn as it stood then; the dotted counterexample card, labelled 06, is this lesson's move and is usable now. Induction still waits for chapter 08." misread="contradiction and contrapositive are the same move"

### Why each quantifier flips

Take two everyday claims. "Every request in the log finished in time" is false exactly when some request did not finish in time. "Some user is an admin" is false exactly when every user is not an admin. In both, the "not" changed the quantifier on its way in: "not every" is "some … not", and "not some" is "every … not".

| Statement | Its negation, `¬` moved in | What it takes to prove the negation |
|---|---|---|
| `∀ x, P x` | `∃ x, ¬ P x` | one value that fails: a counterexample |
| `∃ x, P x` | `∀ x, ¬ P x` | an argument about an arbitrary `x` |

The table shows the asymmetry you will meet in every refutation. A `∀` falls to one well-chosen value. An `∃` falls only to an argument that covers every value, as {{lesson 06-01}}'s `intro` does. So before you try to refute a statement, look at its outer quantifier: it tells you whether you are hunting for one value or reasoning about all of them.

### The two laws

Lean's library has a law for each quantifier. Here are their `#check` cards, from `demos/PrintQuantifiers.lean`:

```lean
/-- info: Classical.not_forall.{u_1} {α : Sort u_1} {p : α → Prop} : (¬∀ (x : α), p x) ↔ ∃ x, ¬p x -/
#guard_msgs in
#check Classical.not_forall
```

```lean
/-- info: not_exists.{u_1} {α : Sort u_1} {p : α → Prop} : (¬∃ x, p x) ↔ ∀ (x : α), ¬p x -/
#guard_msgs in
#check not_exists
```

Read past `.{u_1}` and `Sort u_1` (any type, as in {{lesson 06-03}}). `p` is any property. Each card is an `↔` ({{lesson 05-04}}), so `.mp` goes left to right and `.mpr` right to left. {{name Classical.not_forall}}: "not every `x` has `p`" is the same as "some `x` lacks `p`". {{name not_exists}}: "no `x` has `p`" is the same as "every `x` lacks `p`".

Commit b's reveal priced the first law's two directions; the same demo prices the rest. Three of the four directions are free. Only "not every `x`, so some `x` fails" costs `Classical.choice`.

:::fold Write something before opening: which of the two laws, as library facts, would you expect to depend on Classical.choice?
`Classical.not_forall`, whose name says so; `not_exists` is free in both directions. `demos/NegationAxioms.lean` prints the four directions proved by hand and the two library laws:

```lean
/-- info: 'NegationAxioms.forall_not_of_not_exists' does not depend on any axioms -/
#guard_msgs in
#print axioms forall_not_of_not_exists

/-- info: 'NegationAxioms.not_exists_of_forall_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_exists_of_forall_not
```

```lean
/-- info: 'Classical.not_forall' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Classical.not_forall

/-- info: 'not_exists' does not depend on any axioms -/
#guard_msgs in
#print axioms not_exists
```

A library law that packs a free direction with a classical one carries the classical price as a whole: use `Classical.not_forall.mpr` and the axiom list still shows `Classical.choice`. A refutation by hand, as in commit b's reveal, pays only for what it uses.
:::

:::fold Write something before opening: why is that one direction different?
A proof of `∃ x, ¬ P x` must name an `x` ({{lesson 06-04}}). The hypothesis `¬ ∀ x, P x` names nothing: it is a function that turns a proof of the `∀` into `False`. Knowing that some `x` fails is not knowing which. Over `Nat`, even when `P` can be computed, a search through `0, 1, 2, …` stops only if a failing number exists, and that is what you are trying to show. A proof of this direction has to take a classical step, as proof by contradiction did in {{lesson 05-06}}. The other directions build everything they claim from the pieces they are given.
:::

If you picked "neither: the same definition", you read `¬ ∀` and `∃ ¬` as spellings of one thing. They are two different types, a function and a box, linked by a law with a price. For a mathematician the classical direction is ordinary reasoning, and Lean accepts it; the axiom list records it.

### Moving ¬ through two quantifiers

With one law per quantifier, a `¬` moves through any row of quantifiers, one step at a time:

:::figure I150 caption="What you're looking at: a ¬ moving right through ∀ n, ∃ m, P n m, one quantifier per frame, with the law used at each step and its price." misread='`¬ ∀` means "for all, not"'

Statement B of the hook goes the same way: `¬ ∃ m, ∀ n, m > n` becomes `∀ m, ¬ ∀ n, m > n` ({{name not_exists}}), then `∀ m, ∃ n, ¬ m > n` ({{name Classical.not_forall}}). Read the last line: "whatever bound `m` you name, some `n` is not below it". To prove it, take `n := m`: no number is above itself. That is `every_bound_fails` in the lab's file, `examples/PushNegation.lean`:

```lean
theorem every_bound_fails : ∀ m : Nat, ∃ n : Nat, ¬ m > n := by
  intro m -- @at s1 -- @safe
  exact ⟨m, Nat.lt_irrefl m⟩ -- @at s2 -- @safe
```

It is {{lesson 06-03}}'s refutation of B, read in the other direction. `no_largest_from_push` then refutes B from it using the free directions only:

```lean
theorem no_largest_from_push : ¬ ∃ m : Nat, ∀ n : Nat, m > n := by
  rintro ⟨m, hm⟩ -- @at s3 -- @safe
  obtain ⟨n, hn⟩ := every_bound_fails m -- @at s4 -- @safe
  exact hn (hm n) -- @at s5 -- @safe
```

After B's box is open, `every_bound_fails m` hands over an `n` with `hn : ¬ m > n`, and `hm n` says `m > n`. The middle line uses a `∀` at `m` and keeps it, so it loses nothing: SAFE, like `have` in {{lesson 06-01}}.

The `¬` sometimes has to pass an arrow too: `¬ (p → q)` becomes `p ∧ ¬ q`, the condition holds and the conclusion fails. The deeper note "Why ¬ (p → q) is p ∧ ¬ q" at the end of REASON says why, and what each direction costs.

### Moving ¬ in your head is not moving it in Lean

`demos/NotForallIsNotPair.lean` refutes "every odd number avoids the multiples of 3". The author moved the `¬` in, saw "some odd number is a multiple of 3", and handed Lean a witness. The statement writes `n % 3 ≠ 0`: `≠` (typed `\ne`) is short for `¬ … = …`, so this is {{lesson 06-01}}'s claim with `¬ n % 3 = 0` spelled another way.

```lean
theorem odd_multiple_of_three : ¬ ∀ n : Nat, n % 2 = 1 → n % 3 ≠ 0 := by
  exact ⟨9, by decide⟩
```

:::read-the-error 06-quantifiers/demos/NotForallIsNotPair
- Lean underlines the anonymous constructor `⟨9, by decide⟩` on line {{fact 06-quantifiers/demos/NotForallIsNotPair first_error_line}}, the `exact` line.
- "The expected type … `→ False` is not an inductive type": the goal `¬ ∀ …` is shown as what it is, a function into `False`. `⟨…⟩` builds a value of a type with one constructor, such as `∧` or `∃`, and a function is not one.
- The cause is above the line: the negation was moved in the author's head, not in Lean's goal. The goal is still `¬ ∀`, not `∃`.
- Two fixes. Refute the `∀` directly: `intro h`, then `exact h 9 (by decide) (by decide)`, which uses `h` at the counterexample 9. Or prove the moved-in `∃` as its own theorem, then refute with it by the free direction, as `no_largest_from_push` does.
:::

### When decide cannot settle it

`decide` ({{lesson 01-05}}, or {{lesson 01-00}} on the fast lane) settles a statement when Lean finds a procedure that computes its truth. Is 9 prime, in the course's sense? The course's definition, from `demos/PrimeNotDecided.lean` (the same as in `examples/EulerRefuted.lean`):

```lean
/-- `n` is prime: `n` is at least 2 and its only divisors are 1 and `n`. -/
def IsPrime (n : Nat) : Prop := 2 ≤ n ∧ ∀ m, m ∣ n → m = 1 ∨ m = n
```

The demo asks `decide` twice: once on `¬ IsPrime 9`, and once after `show` has written the definition out in full (`show` replaces the goal by one that means the same, {{lesson 04-04}}):

```lean
theorem nine_not_prime : ¬ IsPrime 9 := by
  decide

theorem nine_not_prime_unfolded : ¬ IsPrime 9 := by
  show ¬ (2 ≤ 9 ∧ ∀ m, m ∣ 9 → m = 1 ∨ m = 9)
  decide
```

{{output 06-quantifiers/demos/PrimeNotDecided}}

Two layers stop it. First, `decide` looks for its procedure by the shape of the goal, and it does not look inside a definition: `IsPrime 9` is a name, not an "and". Second, written out, the goal holds `∀ m, m ∣ 9 → …`, and Lean has no procedure for that shape. Compare the code example "the spec that claimed too much", which `decide` does settle:

| Settled by `decide` | Not settled |
|---|---|
| `∀ i, i < 3 → cost i ≤ 250` | `∀ m, m ∣ 9 → m = 1 ∨ m = 9` |

Both claims are about finitely many numbers in practice: only `i` below 3 matter, and every divisor of 9 is at most 9. "Bounded", for `decide`, means more than that: the quantifier must come in a shape Lean recognises, such as `∀ i, i < k → …` or membership in a list. The divisor claim is decidable in principle; Lean does not see it.

:::lean src=chapters/06-quantifiers/demos/PrimeNotDecided.lean
`decide` does not unfold `IsPrime`, and after `show` writes it out, it finds no procedure for `∀ m, m ∣ 9 → …`: both attempts stop with "failed to synthesize".
:::

Refute it by hand instead. Assume `IsPrime 9`: `intro h` gives a pair, and `obtain ⟨_, hdiv⟩ := h` keeps its second half, `hdiv : ∀ m, m ∣ 9 → m = 1 ∨ m = 9`. That `∀` is what fails, and moving the `¬` into it says what to find: `∃ m, m ∣ 9 ∧ ¬ (m = 1 ∨ m = 9)`, a divisor that is neither 1 nor 9. The divisor 3 is one. Use `hdiv` at 3: each remaining fact is about fixed numbers, and `decide` checks those. The Core exercise `06-06-ex2m` builds this proof.

### Prove or refute: the workflow

Faced with a statement you do not know to be true, work in three steps.

1. Write the statement and its negation, with the `¬` moved all the way in. Both now say what to find.
2. Test small cases, or play the statement in the Quantifier Game of {{lesson 06-05}}, until you believe one of the two.
3. Prove that one. When several values break a `∀`, pick the one whose contradiction you can reach with the lemmas you have: a value that leaves a closed fact for `decide`, or one that a lemma such as {{name Nat.lt_irrefl}} or {{name Nat.not_lt_zero}} refutes. A value that breaks the claim is not enough if you cannot write down why.

Gate 06 and two of this lesson's exercises hand you each claim together with its negation and ask you to prove the true one; their READMEs say how the two slots are graded.

### A claim refuted, twice

:::two-handed math name="Euler's polynomial is not always prime"
Chapter 00 evaluated `euler n = n * n + n + 41` at the inputs 0 to 39, and every value was prime. Is it prime at every input? The negation, moved in, says some input gives a value that is not prime, and 40 is that input: `euler 40` is {{fact 00-the-claim-that-held/examples/Euler#at40 eval}}, and so is `41 * 41` ({{fact 00-the-claim-that-held/examples/Euler#square41 eval}}). On paper: 40 · 40 + 40 + 41 = 40 · 41 + 41 = 41 · 41.

```lean
theorem euler_not_always_prime : ¬ ∀ n : Nat, IsPrime (euler n) := by
  intro h -- @at s1 -- @safe
  obtain ⟨_, hdiv⟩ := h 40 -- @at s2 -- @safe
  exact absurd (hdiv 41 (by decide)) (by decide) -- @at s3 -- @safe
```

`intro h` assumes the claim. The second line uses `h` at 40 and opens the pair: `hdiv` says every divisor of `euler 40` is 1 or `euler 40`. The value 40 is your choice, but using a `∀` while keeping it loses nothing, so the step is SAFE; only `specialize`, which replaces `h`, is a CHOICE ({{lesson 06-01}}). At 41, `by decide` checks that 41 divides `euler 40`, so `hdiv` claims 41 is 1 or `euler 40`; the second `by decide` refutes that, and {{name absurd}} ({{lesson 05-03}}) closes the goal.
:::

:::two-handed code name="the spec that claimed too much"
A load test sent three requests, numbered 0 to 2, and `cost i` is the logged cost of request `i` in milliseconds (`examples/LatencySpec.lean`):

```lean
def cost (i : Nat) : Nat := if i = 0 then 120 else if i = 1 then 80 else 300
```

A spec says every request of the batch finished within 250 ms: `∀ i, i < 3 → cost i ≤ 250`. Moved in, its negation passes the `∀` and then the arrow: `∃ i, i < 3 ∧ ¬ cost i ≤ 250`. Request 2, at 300 ms, is the witness.

```lean
theorem slow_request : ∃ i : Nat, i < 3 ∧ ¬ cost i ≤ 250 := by
  exact ⟨2, by decide, by decide⟩ -- @at s1 -- @safe
```

```lean
theorem spec_too_strong : ¬ ∀ i : Nat, i < 3 → cost i ≤ 250 := by
  intro h -- @at s2 -- @safe
  obtain ⟨i, hi, hslow⟩ := slow_request -- @at s3 -- @safe
  exact hslow (h i hi) -- @at s4 -- @safe
```

Here, and only because the statement is closed (no free variable) and bounded in a shape Lean recognises (`∀ i, i < 3 → …`), `decide` also settles it, in one line:

```lean
theorem spec_too_strong_decided : ¬ ∀ i : Nat, i < 3 → cost i ≤ 250 := by
  decide -- @at s5 -- @safe
```
:::

The math claim ranges over every natural number, so `decide` has nothing to run. The code claim is about three requests, so it does. In both, the moved-in negation told you what to look for.

### On paper

:::paper
Fill the three blanks. Suppose Euler's polynomial gave a prime at every input. Take the input n = ___. Then n · n + n + 41 = 40 · 41 + 41 = 41 · ___, so 41 divides the value. The value is prime, so its divisor 41 is 1 or the value itself. But 41 is neither, because ___. So the polynomial is not prime at every input.
:::

:::fold Write something before opening: fill the three blanks.
n = 40. The value is 41 · 41. 41 is not 1, and it is smaller than 41 · 41, so it is not the value either. The first sentence, "suppose … at every input", is `intro h`; "take the input 40" is `h 40`.
:::

:::not-proved
`euler_not_always_prime` shows that one input, 40, gives a value that is not prime. It says nothing about how many inputs fail, nor which others (chapter 00 listed more for inputs below 100). `IsPrime` is the course's definition, not Mathlib's `Nat.Prime` (chapter 30), and the theorem is only as good as that definition. Axioms: {{fact 06-quantifiers/examples/EulerRefuted axioms}}; `propext` does not make a proof classical ({{lesson 05-06}}). The latency refutation is about three logged numbers, not about the service that produced them.
:::

:::from-code
Refuting a spec takes one failing input: a test that fails is a proof of `¬ ∀`. Proving that no input fails is the `∀` side, and a test suite cannot reach it over an unbounded input type. The two laws are what tells you which side you are on.
:::

:::from-math
These are de Morgan's laws for quantifiers, the infinite form of the laws in {{lesson 05-06}}. Constructively, `¬ ∀ x, P x` does not give `∃ x, ¬ P x`: the intuitionists, from Brouwer to Bishop, read an existence proof as a way to find its object, and "not all" supplies none. Classical mathematics accepts the step; Lean accepts it too and records `Classical.choice`. Source: "Intuitionistic Logic" in the [Stanford Encyclopedia of Philosophy](https://plato.stanford.edu/entries/logic-intuitionistic/).
:::

:::deeper
Does the classical step go away when `P` can be computed? On a finite domain, yes: test each value in turn, and the search ends with a failing value or a proof that none fails. That finiteness is also what lets `decide` settle the bounded latency spec. Over `Nat` it does not go away: from `¬ ∀ n, P n` with a computable `P` to `∃ n, ¬ P n` is **Markov's principle**. The search through `0, 1, 2, …` would find a failing `n`, but only an argument by contradiction says it ever stops. Markov's Russian school of constructive mathematics accepts the principle; intuitionistic logic does not prove it. Source: "Constructive Mathematics" in the [Stanford Encyclopedia of Philosophy](https://plato.stanford.edu/entries/mathematics-constructive/).
:::

:::deeper Why ¬ (p → q) is p ∧ ¬ q
If the condition `p` failed, the rule `p → q` would hold vacuously ({{lesson 05-05}}); if the conclusion `q` held, the rule would hold too. A broken rule needs the condition true and the conclusion false at once. That is the shape of every counterexample to a rule with a condition:

| The rule | Broken at | Because |
|---|---|---|
| `i < 3 → cost i ≤ 250` | `i = 2` | `2 < 3` holds, and `cost 2 ≤ 250` does not |

`demos/NegatedArrow.lean` proves both directions and pins what `#print axioms` reports for each:

```lean
/-- info: 'NegatedArrow.not_imp_of_and_not' does not depend on any axioms -/
#guard_msgs in
#print axioms not_imp_of_and_not

/-- info: 'NegatedArrow.and_not_of_not_imp' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms and_not_of_not_imp
```

A refutation uses the free direction: it holds the condition and the failure, and shows they break the rule.
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/examples/PushNegation.lean` and put the cursor at the end of the `intro m` line of `every_bound_fails` (line {{fact 06-quantifiers/examples/PushNegation#s1 line}}). The Infoview shows:

:::state 06-quantifiers/examples/PushNegation@s1 after

The goal is the moved-in negation of B at one `m`: build a box with a number that is not below `m`.

In a scratch file of your own, type `#check Classical.not_forall` and `#check not_exists`, and compare what the Infoview prints with the two cards in REASON. Then check this lesson's exercises from the repository root:

```sh
./prove check 06-06
```

To check the worked file on its own, run `./prove check chapters/06-quantifiers/examples/PushNegation.lean`. You should see:

:::expected 06-quantifiers/examples/PushNegation

## PRACTICE

The Warm-up proves the two directions of {{name not_exists}} by hand, without an axiom. The Core items use the prove-or-refute workflow: each claim comes with its negation, and you prove exactly one of the two. In the code variant, the claims are about a timeout rule; in the math variant, about odd numbers and primes. The read-the-state item shows a proof that switched to `False` too soon.

- Warm-up `06-06-ex1` in the browser: {{live 06-quantifiers/exercises/06-ex1-none-means-each-fails/NoneMeansEachFails}}
- Core `06-06-ex2` in the browser: {{live 06-quantifiers/exercises/06-ex2-the-spec-that-claimed-too-much/TooStrongSpec}}
- Core `06-06-ex2m` in the browser: {{live 06-quantifiers/exercises/06-ex2m-nine-is-not-prime/NotAllOddPrime}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` first if it does not exist yet) and answer the three prompts under 06-06, about the Core exercise you did (`06-06-ex2` or `06-06-ex2m`). For "why the statement says what I meant", say which slot of each pair you proved and how the moved-in negation decided it.

Compare your answers with "06-06 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## CARDS

```card
id: 06-06-a
q: Move the negation all the way into `¬ ∀ x, ∃ y, P x y`.
a: `∃ x, ∀ y, ¬ P x y`: each quantifier flips as the `¬` passes it.
```

```card
id: 06-06-b
q: Which direction between `¬ ∀ x, P x` and `∃ x, ¬ P x` needs a classical axiom, and why?
a: From `¬ ∀` to `∃ ¬` (`Classical.not_forall`): a proof of `∃` must name an `x`, and "not every `x`" does not say which. The other direction needs no axiom.
```
