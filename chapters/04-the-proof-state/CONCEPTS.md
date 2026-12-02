<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 04 · The proof state

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

While a proof is unfinished, Lean keeps a **proof state**: a stack of goals. Each goal is a card. Above its line sit the names you may use, each with its type: objects such as `a b : Nat` or `p q : Prop`, and hypotheses such as `hp : p`, read "hp is a proof of p". Below the line, after the turnstile `⊢` (read "the goal is"), sits the one statement still to prove. Each move of this chapter works on the first goal:

| Move | Fits when | What it does to the first goal | Badge | Lesson |
|---|---|---|---|---|
| `exact e` | the type of `e` is the goal, after unfolding and computing | closes the goal | SAFE on a goal with no shared `?` hole; else CHOICE | 03-02, read in 04-01 |
| `constructor` | the goal is `p ∧ q` | replaces it by two goals, `p` then `q` | SAFE on `∧` | 04-02 |
| `·` | several goals are open | focuses on the first; its block must close it | structure | 04-02 |
| `intro h` | the goal is `p → q` | adds `h : p`; the goal becomes `q` | SAFE | 04-03 |
| `apply h` | the goal matches the end of the type of `h` | replaces the goal by one goal per condition of `h` left before that end (all of them when the goal is not an arrow) | CHOICE | 04-03 |
| `assumption` | some name has the goal's type | closes the goal | SAFE on a goal with no shared `?` hole; else CHOICE | 04-03 |
| `have h : t := e` | `e` proves `t` | adds `h : t`; the goal stays | SAFE | 04-04 |
| `show t` | some open goal is `t`, after computing | moves that goal to the front, written as `t` | SAFE | 04-04 |
| `suffices h : t by tac` | `tac` proves the goal from `h : t` | the goal becomes `t` | CHOICE | 04-04 |

A badge labels a kind of move: a tactic, the named lemma it uses, and the class of goals it is used on. A kind of move is SAFE if, in every state where it applies, the goals it leaves are provable whenever the goal it started from was. Otherwise it is a CHOICE: in some state it loses a provable goal. `intro`, and `constructor` on a conjunction, are SAFE. `exact` and `assumption` on a goal that shares no `?` hole with another open goal are SAFE; on a goal that shares a hole such as `?b`, closing it fills the hole in the others too, so they are a CHOICE. `apply` with a rule is a CHOICE (04-03).

Behind the moves, each script builds a term, and `#print` shows it (04-05). Errors are reported where Lean noticed the problem, which is often below the line that caused it (04-06).

### Words of this chapter

- **Context:** the names above the line, each with its type. Nothing there is owed.
- **Object, hypothesis:** a name for a thing the statement is about (`a : Nat`, `p : Prop`); a name for a proof (`hp : p`). A hypothesis whose type is an arrow is a **rule**.
- **Dagger name** `x✝`: a name Lean made up, or the name of an older hypothesis after a newer one reused it (`hFits✝`, `demos/DaggerOnReuse.lean`); the hypothesis is there, but you cannot type its name.
- **Case tag:** `case` and a name on top of a card, given by the step that made the goal. A theorem's first goal has none.
- **Goal stack:** the ordered list of open goals. New goals go on top; tactics work on the top one, the **first goal**.
- **Definitionally equal:** the same after unfolding definitions and computing. `exact` and `show` compare types this way.
- **Term, hole:** the proof object a script builds; a hole is a part not built yet, and each open goal is a hole.
- **Elaborator, kernel:** the elaborator turns your text into a term and reports almost every error; the kernel is the small checker that accepts or rejects the finished term.

## 04-01 · Anatomy of a proof state

**The idea.** A proof state is a list of goals, each drawn as a card. Above the line sits the **context**, names with their types; below it, after `⊢`, sits the **goal**. The theorem builds the first card: everything before the colon of the statement becomes the context, and the statement after the colon becomes the goal. An **object** names a thing the statement is about (`signedIn verified : Prop`, `a b c : Nat`); a name of type `Prop` is a statement, not a fact. A **hypothesis** names a proof (`hSigned : signedIn`, "hSigned is a proof of signedIn"). A rule such as `viewRule : member → canView` is a function from proofs of `member` to proofs of `canView`.

`exact e` closes the goal when the type of `e` is the goal as Lean computes it: up to unfolding definitions and computing where needed while it compares. So `exact Nat.dvd_refl 2` closes `2 ∣ 1 + 1` (`demos/ExactComputes.lean`), but a statement that is only logically equivalent, such as `q ∧ p` for `p ∧ q`, does not match. `exact` never searches the context.

A name you did not choose, such as the proof taken by `fun _ =>`, is shown with a dagger. A card carries a **case tag** when the step that made it gave it one (`demos/StateAnatomy.lean` shows every part at once).

**For programmers.** The state is a type checker's view of a typed hole: the names in scope above, the type the hole needs below. A dagger name is a compiler-generated temporary.

**For mathematicians.** The state is the "Let … Assume … To show …" header of the current step. Lean computes `1 + 1` to `2` for you, but it supplies no remark such as "by symmetry".

**Worked example** (`examples/ShareCheck.lean`):

```lean
theorem may_view (member canView : Prop) (viewRule : member → canView) (hMember : member) :
    canView := by
  exact viewRule hMember -- @at a2 -- @safe
```

**The real mistakes.**

- Handing over the wrong hypothesis. `demos/WrongHypothesis.lean` writes `exact hSigned` where the goal is `verified`; the expected type is the goal:

```text
error: Type mismatch
  hSigned
has type
  signedIn
but is expected to have type
  verified
```

- Reading `p q : Prop` as "p and q hold", or the lines above the turnstile as more goals.
- Typing a dagger name. `demos/DaggerCannotBeTyped.lean` writes `exact x✝`; Lean reads the name `x` and stops at the dagger:

```text
error: Unknown identifier `x`
```

**Read more.** "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); "Reading Proof States" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Reading-Proof-States/), which also describes case labels and inaccessible names.

## 04-02 · The goal stack

**The idea.** A proof can have several goals open at once, kept in order: the **goal stack**. New goals go on top, and every tactic of this lesson works on the top goal, the **first goal**; the others wait unseen. `constructor` on `p ∧ q` replaces the goal by `p` (tagged `left`) and then `q` (tagged `right`). It proves nothing by itself, and it is SAFE: a proof of `p ∧ q` needs both parts anyway. `∧` groups to the right, so `p ∧ q ∧ r` is `p ∧ (q ∧ r)`, and one `constructor` leaves two goals, the second still a conjunction.

The **focus dot** `·` (typed `\.`) starts a block that sees the first goal alone and must close it; inside it, the card still shows its tag. Each block is checked on its own, so each wrong block gets its own error.

**For programmers.** A stack of pending tasks: splitting a task pushes its pieces on top, depth first. A `·` block is a scoped block that must return.

**For mathematicians.** A `·` block is one claim of "We prove both claims. Claim 1: … Claim 2: …"; nested dots are sub-claims.

**Worked example** (`examples/DivisorBetween.lean`):

```lean
theorem divisor_between (d n : Nat) (hn : 0 < n) (hd : d ∣ n) : 0 < d ∧ d ≤ n := by
  constructor -- @at c1 -- @safe
  · exact Nat.pos_of_dvd_of_pos hd hn -- @at c2 -- @safe
  · exact Nat.le_of_dvd hn hd -- @at c3 -- @safe
```

**The real mistakes.**

- Expecting a tactic to find the goal it fits. `demos/FirstGoalOnly.lean` runs `exact hq` right after `constructor` on `p ∧ q`; it meets the first goal, `p`:

```text
error: Type mismatch
  hq
has type
  q
but is expected to have type
  p
```

- Counting three goals after one `constructor` on a three-part conjunction.
- Reading `·` as layout. `demos/BulletLeftOpen.lean` closes only `verified` inside a block that split `verified ∧ member`; Lean reports the rest at that block's dot:

```text
case right.right
signedIn verified member : Prop
hSigned : signedIn
hVerified : verified
hMember : member
⊢ member
```

**Read more.** "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); "Tactic Proofs" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/).

## 04-03 · Working backward: intro and apply

**The idea.** When no term of the goal's type is in sight, work **backward**, from the goal toward what you have.

- `intro h` proves an implication by assuming its condition: on `p → q` it adds `h : p` and leaves `q`. Several names on one line go to the conditions from left to right; `intro` checks nothing about what the names say. With no name, Lean picks one with a dagger (`a✝`).
- `apply h` lines up the goal with the end of the type of `h`. On a goal that is not an arrow, that end is the conclusion of `h` (after the last arrow; `→` groups to the right), and the goal is replaced by one goal per condition, in order. On an arrow goal the match can use only part of the chain, and fewer goals are left: `apply commentRule` on `verified → canComment` leaves only `canView`, and `apply Nat.dvd_trans` on `a ∣ b → b ∣ c → a ∣ c` leaves none (`demos/ApplyOnArrowGoal.lean`). With several goals, each is tagged with the argument it fills, after its parent's tag (`a`, `a.a`, `h₁`); with one, that goal keeps the old tag. `apply` is a CHOICE: `apply Nat.dvd_add` turns the true goal `2 ∣ 1 + 1` into `2 ∣ 1` twice.
- `assumption` closes the goal with any hypothesis of the goal's type, dagger names included.

To show a goal cannot be proved, describe a situation where every hypothesis is true and the goal false (numbers, or true and false for atoms; a rule with a false condition counts as true, 05-05). A goal can also ask for a number: after `apply Nat.dvd_trans` on `a ∣ c`, the middle number is a hole `?b`, and `apply Nat.dvd_trans hab` fixes it.

**For programmers.** `apply f` is a call whose arguments are not computed yet; each missing argument becomes a goal.

**For mathematicians.** "It suffices to show P": a sufficient condition can be false, which is why `apply` is a CHOICE.

**Worked example** (`examples/DivisorOfSum.lean`):

```lean
theorem dvd_sum (a b c : Nat) (hab : a ∣ b) (hac : a ∣ c) : a ∣ b + c := by
  apply Nat.dvd_add -- @at s1 -- @choice
  · exact hab -- @at s2 -- @safe
  · exact hac -- @at s3 -- @safe
```

**The real mistakes.**

- `exact` with a rule that still needs its conditions (`demos/ExactNotApply.lean`):

```text
error: Type mismatch
  commentRule
has type
  canView → verified → canComment
but is expected to have type
  canComment
```

- `apply` with a rule that ends in something else (`demos/ApplyWrongConclusion.lean`):

```text
error: Tactic `apply` failed: could not unify the conclusion of `downloadRule`
  canDownload
with the goal
  canView
```

- Closing a goal that shares a hole with the wrong hypothesis. In `demos/SharedHole.lean`, `assumption` picks `had : a ∣ d`, and the next goal becomes `d ∣ c`:

```text
error: Type mismatch
  hbc
has type
  b ∣ c
but is expected to have type
  d ∣ c
```

**Read more.** "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); George Pólya, *How to Solve It* (1945), on working backwards.

## 04-04 · Working forward: have, show and suffices

**The idea.** Working **forward** builds new facts from the ones you hold until one of them is the goal.

- `have h : t := e` checks that `e` proves `t` and adds `h : t`; the goal does not change. SAFE.
- `show t` writes down the goal you believe you have. Lean compares `t` with the goals after unfolding and computing; it picks the first open goal that matches, moves it to the front and displays it as `t` (so `show 2 ∣ 2` on `2 ∣ 1 + 1` leaves `2 ∣ 2`, `demos/ShowPicksGoal.lean`). If none matches, the proof stops. SAFE.
- `suffices h : t by tac` states the last step first: `tac` proves the old goal from an assumed `h : t`, and the goal becomes `t`. A CHOICE: if `t` does not follow from the context, the new goal is unprovable.

Naming a fact pays when it is used twice: worked backward, `examples/PayoutRelease.lean` derives `feeFits` in two branches; worked forward, it names `hFits` once.

**For programmers.** `have` is a `let` that binds a proven fact. `show` is an assertion about the state, checked on the spot.

**For mathematicians.** `have` is "We first show that …", `suffices` is "It suffices to show that …", `show` is "We must show that …"; in Lean each one is checked.

**Worked example** (`examples/SumBoundForward.lean`):

```lean
theorem sum_le_suffices (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ≤ a + b := by
  suffices hsum : d ∣ a + b by -- @at r1 -- @choice
    exact Nat.le_of_dvd hpos hsum -- @at r2 -- @safe
  exact Nat.dvd_add hda hdb -- @at r3 -- @safe
```

**The real mistakes.**

- Giving `have` a proof of a different fact (`demos/HaveWrongTerm.lean`); the expected type is the statement after the colon:

```text
error: Type mismatch
  hda
has type
  d ∣ a
but is expected to have type
  d ∣ a + b
```

- Writing a goal that is not the goal: `show verified ∧ signedIn` on `signedIn ∧ verified` fails (`demos/ShowChecksTheGoal.lean`).
- Choosing a statement the context cannot reach: `suffices hHand : approvedByHand by …` in `demos/SufficesDeadEnd.lean`.
- Expecting the name from `suffices` after its block: `hFits` exists only inside it.

**Read more.** "Tactics" and "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/).

## 04-05 · Tactics build terms

**The idea.** A proof is a term (lesson 03-02), and a script is a way to write it. When a proof starts, its term is one hole whose type is the statement; each tactic fills a hole, completely or with a piece that has new holes: `constructor` writes a pair of two holes, `apply r` writes `r` applied to one hole per condition, `intro h` writes `fun h =>`, `have` and `suffices` write `have h := e; rest`, and the `show t` tactic wraps the rest in `id`, which records the type and does nothing else. `#print` shows the finished term, not the script:

```lean
/--
info: theorem PrintProofs.pair_tactic : ∀ (p q : Prop), p → q → p ∧ q :=
fun p q hp hq => ⟨hp, hq⟩
-/
#guard_msgs in
#print pair_tactic
```

`∀` is read "for all": the proof also takes `p` and `q` themselves. `by` inside a term stands for the term its tactics build; `exact` inside a script takes a term. Who checks? The elaborator runs the tactics and reports almost every error; the kernel re-checks the finished term. A tactic can make a statement pass only by putting an axiom into the term, such as `sorryAx` from `sorry`, and `#print axioms` lists every one.

**For programmers.** A script is a code generator whose output ships: the term.

**For mathematicians.** Curry–Howard: a proof of an implication is a function, and a proof of a conjunction is a pair.

**Worked example** (`examples/SumBoundTerm.lean`):

```lean
theorem sum_bound_term (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b :=
  ⟨Nat.dvd_add hda hdb, Nat.le_of_dvd hpos (Nat.dvd_add hda hdb)⟩
```

**The real mistakes.**

- Swapping the halves of a pair in term mode (`demos/TermModeMismatch.lean`):

```text
error: Application type mismatch: The argument
  hq
has type
  q
but is expected to have type
  p
in the application
  And.intro hq
```

- Missing a rule inside a nested tactic block (`demos/TermWithBadBlock.lean`).
- Reading only the first message: a `by` block inside a term is elaborated after the term around it (`demos/NestedByOrder.lean`).

**Read more.** "Elaboration and Compilation" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Elaboration-and-Compilation/); "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/).

## 04-06 · Reading errors

**The idea.** Every message has four parts. The **header** gives the file, line and column where Lean noticed the problem, and a severity: `error` (the file does not build; Lean still adds the declaration, filled with `sorry`, so `#print axioms` lists `sorryAx`, `demos/ErrorStillAdded.lean`) or `warning` (it builds, with advice). The **first line** names the kind. The **body** holds the evidence: what you gave and what was wanted, or the goal left open. **Trailers** (`Note:`, `Hint:`) add facts.

The underline marks the first step where a check failed; each `·` block is checked on its own. The cause is often earlier: a wrong `intro` name, or a CHOICE such as `apply` that left a goal nothing can prove. The reverse also happens: an unfinished proof is reported at the `by` that opened it, an unfinished bullet at its `·`. An error says this attempt failed; a counterexample, not the error, shows that a statement is false.

**For programmers.** Walk back from where the problem surfaced, as with a stack trace.

**For mathematicians.** A referee's "this does not follow" marks where an argument stopped working; the reason is often earlier.

**Worked example** (`examples/FixedErrors.lean`):

```lean
theorem may_view (invited member linkUser canView : Prop)
    (inviteRule : invited → member) (memberRule : member → canView)
    (linkRule : linkUser → canView) (hLink : linkUser) : canView := by
  exact linkRule hLink -- @at f6 -- @safe
```

**The real mistakes.**

- Fixing the underlined line. In `demos/SwappedNames.lean`, `intro hVerified hView` names the conditions in the wrong order, and Lean underlines the `exact` line below it:

```text
error: Type mismatch
  hView
has type
  verified
but is expected to have type
  canView
```

- Blaming the last step for a wrong CHOICE: in `demos/WrongRuleApplied.lean` the goal became unprovable at `apply memberRule`.
- Treating every error as a broken attempt: `demos/MissingHypothesis.lean` states something false (take `a = b = 2`, `c = d = 1`), and only a change of statement fixes it.

**Read more.** "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/).
