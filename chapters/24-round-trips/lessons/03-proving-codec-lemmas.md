---
id: 24-03
title: Proving codec lemmas
minutes: 42
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [injection]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 24-round-trips/examples/TakeExactLemmas
figures: [I2401, I2402]
recall: [08-04-a, 02-02-b, 24-02-a]
skills: [reading-goals, adversarial-inputs, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 08-04}}: when an induction step is stuck because the hypothesis is about one fixed value, you generalize that value before the induction. From {{lesson 02-02}}: a constructor stores its arguments in a new value and computes nothing. From {{lesson 24-02}}: the frame lemma must hold for every `rest`, because reading the next frame uses it again at a different rest. The first fixes a stuck proof, the second is the whole idea behind this lesson's new tactic, and the third is why `rest` is the one variable that does not need generalizing.

## COMMIT

{{lesson 24-02}} proved the stream round trip of the frame codec, with two things taken on trust. One was a lemma, `takeExact_append`, used without a proof. The other was the hypothesis `h : payload.length < 256`, the **length cap**, which every frame theorem carries. This lesson proves the lemma and its partner, and treats the cap as what a tester would call an adversarial input: the smallest payload the format cannot hold.

```commit
id: a
kind: choice
prompt: A payload of 256 bytes, one more than the length cap allows. What does `decodeFrame (encodeFrame payload)` return?
choice: x | `some (payload, [])`: the payload comes back whole, with nothing after it. | misc=byte-holds-any-length
choice: y | `none`: the length overflows, and decoding fails. | misc=overflow-is-an-error
choice: z | An empty payload, with all 256 bytes left over as the rest. | correct
choice: w | Nothing: Lean refuses to compile the encoder for payloads that long. | misc=overflow-is-an-error
feedback: x | That would need a length byte that holds 256. A byte holds 0 to 255, and `UInt8.ofNat` keeps the remainder of the length divided by 256 ({{lesson 24-01}}). The decoder can only read the byte that was written.
feedback: y | Nothing in the encoder or the decoder checks for overflow. `UInt8.ofNat` wraps without a word, and the decoder reads the wrapped byte as an honest length. A length of 0 can always be satisfied.
feedback: z | Right. The length byte is the remainder of 256 divided by 256. The decoder believes it, reads an empty payload, and hands back everything after the length byte as the rest.
feedback: w | Lean checks types, and every list of bytes has the type the encoder asks for. How long a list is shows up only when the code runs, and then `UInt8.ofNat` wraps instead of failing.
```

The lab's second fact goes the other way: when `takeExact` answers, what is its answer? Its proof reads one step of `takeExact` backwards. In that step, the inner read of the tail answered `some (c, r)`, and the outer read answered with `x` put in front, so the hypothesis is `h : some (x :: c, r) = some (chunk, rest)`. `some` and pairs are constructors ({{lesson 02-02}}), and this lesson's new tactic, `injection`, works on an equation whose two sides are built by the same constructor: it gives equations between their arguments.

```commit
id: b
kind: choice
prompt: `h : some (x :: c, r) = some (chunk, rest)`. After `injection h with hpair`, what is `hpair`?
choice: x | `(x :: c, r) = (chunk, rest)`: the `some` is gone from both sides. | correct
choice: y | Two facts at once, `x :: c = chunk` and `r = rest`. | misc=injection-peels-all
choice: z | Nothing useful: `some` is a function, and a function can send two inputs to one output. | misc=constructor-is-a-function
feedback: x | Right. The argument of `some` is the pair, so one `injection` takes off one layer. A second one, on `hpair`, splits the pair into one equation per slot.
feedback: y | That is where two `injection`s end up. Each one takes off a single constructor, outermost first: `some`, then the pair.
feedback: z | A constructor computes nothing: it stores its argument, so equal boxes have equal contents. That is exactly what a defined function such as `half` lacks, and why `injection` refuses one.
```

## LAB

:::lab proof-theater model=24-round-trips/examples/TakeExactLemmas caption="What you're looking at: two facts about takeExact, each proved by induction, and one step of takeExact read back from its answer. Watch the hypothesis h lose one constructor at each injection."
Step through `takeExact_append` first: before the `show` line, ask why no row of `takeExact` fits the goal yet. Then step through `takeExact_cons_some`. At `injection h with hpair`, settle the second prediction; at `injection hpair with h1 h2`, cover the next state and predict `h1` and `h2`. Last, `takeExact_sound`. Its `induction` line is one step whose card sums up the whole block below it, so step on to `| succ n ih =>`, where the second case opens, and read the hypothesis `ih` there. Which variables does it start with `∀` over?
:::

:::reveal a
An empty payload, with all 256 bytes left over. `demos/LengthCapOverflow.lean` writes payloads of 255 and 256 bytes:

| Payload length | First byte of its frame (`head?`) |
|---|---|
| 255 | {{fact 24-round-trips/demos/LengthCapOverflow#head255 eval}} |
| 256 | {{fact 24-round-trips/demos/LengthCapOverflow#head256 eval}} |

Decoding the 256-byte payload's frame and measuring the two parts of the answer gives the pair of lengths {{fact 24-round-trips/demos/LengthCapOverflow#decode256 eval}}: an empty payload, and a rest that holds the whole payload.

On a stream this is worse than one lost message. The writer meant the 256 bytes as one payload; the reader takes them as the start of the next frame, so it reads a payload byte as the next length byte. From there the reader is out of step with the writer. The usual fix is not in the decoder at all: the encoder must refuse a payload of 256 bytes or more, or the format must use a longer length field ({{lesson 24-04}} shows one).
:::

:::reveal b
`(x :: c, r) = (chunk, rest)`: one layer, `some`, is gone. The lab's next step, `injection hpair with h1 h2`, splits the pair into `h1 : x :: c = chunk` and `h2 : r = rest`. REASON walks through both steps with Lean's states.
:::

## REASON

If you picked "`none`: the length overflows", you expected the format to notice; nothing in it does, and the cap is the format's limit. If you expected two facts from one `injection`, each `injection` takes off one constructor. If you read `some` as a function that might merge inputs, the difference between a constructor and a function is the heart of this lesson.

### Induction on the payload

Start with the lemma {{lesson 24-02}} took on trust:

```lean src=chapters/24-round-trips/examples/TakeExactLemmas.lean
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
```

It is about every list `xs`, so it is proved by induction on `xs` ({{lesson 08-02}}): one case for the empty list, which `rfl` closes by computing, and one for `x :: xs`, where `ih` is the statement for `xs`:

:::state 24-round-trips/examples/TakeExactLemmas@a3 both

Before the `show`, no row of `takeExact` fits: its third row needs a count `n + 1` and an input `x :: …`. Both forms hold by computation, as in {{lesson 24-02}}. Then `takeExact` keeps `x` and asks for `takeExact xs.length (xs ++ rest)`, the left side of `ih`, and `simp only [takeExact, ih]` finishes. The step did nothing to `rest`, so it never needed generalizing.

### The length cap, as an adversarial input

What happens to a proof that forgets the cap? `demos/RoundTripNoCap.lean` states the stream round trip without it, and starts where every frame proof starts:

```lean src=chapters/24-round-trips/demos/RoundTripNoCap.lean
theorem decodeFrame_encodeFrame (payload rest : List UInt8) :
    decodeFrame (encodeFrame payload ++ rest) = some (payload, rest) := by
  have hlen : (UInt8.ofNat payload.length).toNat = payload.length := by
    simp only [UInt8.toNat_ofNat']
    omega
```

:::read-the-error 24-round-trips/demos/RoundTripNoCap
- Lean underlines `omega`, line {{fact 24-round-trips/demos/RoundTripNoCap first_error_line}}, inside the `have` that claims the length survives the byte.
- "a possible counterexample may satisfy the constraints": `omega` lists conditions on unknown numbers that it could not rule out. The `where` block names them: `a` is the payload's length, `b` the length divided by 256 (`↑` is read "cast": `omega` works over the integers).
- Read the constraints in words. `0 ≤ a - 256*b ≤ 255` only says that `b` is the quotient. `b ≥ 1` is the news: the length is 256 or more. `omega` has found commit a's payload.
- The cause is the missing hypothesis. Add `(h : payload.length < 256)` and `b ≥ 1` becomes impossible, so `omega` closes the step. The cap is the limit of the format, not a technicality of the proof.
:::

### Taking constructors apart: `injection`

From {{lesson 02-02}}: a constructor stores its arguments and computes nothing. `some v` is a box with `v` inside; the pair `(a, b)` has two slots; `x :: xs` holds a head and a tail. Two consequences follow.

- **Injective:** two values built by the same constructor are equal only when their arguments are equal.
- **Disjoint:** values built by different constructors are never equal. `some p` is never `none`, and `x :: xs` is never `[]`.

{{tactic injection}} uses both. `injection h with h'` takes `h : C a = C b`, where `C` is a constructor, and replaces it by `h' : a = b`, with one name per argument after `with`. When the constructors differ, the hypothesis is impossible, and `injection` closes the goal on the spot. `demos/InjectionMoves.lean` shows each move:

:::state 24-round-trips/demos/InjectionMoves@peelPair after

:::state 24-round-trips/demos/InjectionMoves@clash both

:::figure I2401 caption="What you're looking at: injection peels one constructor per step, some first, then the pair, ending with one equation per argument. Different constructors never meet; half is not a constructor, and sends 6 and 7 to one value." misread="injection works on any function"

Why only constructors? A function that computes can send two inputs to one output: {{lesson 24-01}}'s `half` gives {{fact 24-round-trips/demos/HalvingInverse#halfSeven eval}} for 7 and {{fact 24-round-trips/demos/HalvingInverse#halfSix eval}} for 6, so `half a = half b` does not give `a = b`.

:::lean src=chapters/24-round-trips/demos/InjectionNeedsConstructors.lean
`injection` applies only when both sides of the equation are applications of constructors; on `half a = half b` it fails.
:::

`cases h` ({{lesson 08-06}}) also takes `some a = some b` apart; it replaces `b` by `a` everywhere, which leaves:

:::state 24-round-trips/demos/InjectionMoves@casesSome after

`injection` keeps both sides and names the equations, one layer at a time.

:::familiar math
Lists, options and pairs form a **term algebra** (for lists, the initial algebra of `nil` and `cons`): two terms are equal only when they are built the same way. `++` is not a constructor, which is why `injection` refuses an equation between appends, and why cancelling a prefix needs a length condition: `[1] ++ [2, 3]` and `[1, 2] ++ [3]` are the same list.
:::

### What a take answer is made of

`takeExact_sound` says what any answer of `takeExact` is: a chunk of exactly `n` items and a rest, which together give back the input. {{lesson 24-04}} uses it to prove that the frame decoder accepts nothing but encodings.

```lean src=chapters/24-round-trips/examples/TakeExactLemmas.lean
theorem takeExact_sound {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
```

Its step needs one step of `takeExact` read backwards, which the lab proves first:

```lean src=chapters/24-round-trips/examples/TakeExactLemmas.lean
theorem takeExact_cons_some {α : Type} (n : Nat) (x : α) (tl chunk rest : List α)
    (h : takeExact (n + 1) (x :: tl) = some (chunk, rest)) :
    ∃ c', takeExact n tl = some (c', rest) ∧ chunk = x :: c' := by
```

Read the conclusion aloud: there is some list `c'` (`∃` is read "there exists", {{lesson 06-04}}) such that the inner read of the tail `tl` answered `c'` with the same rest, and `chunk` is `x` in front of `c'`. Its proof opens `takeExact` in `h` and splits the `match` on the inner read:

:::state 24-round-trips/examples/TakeExactLemmas@k2 after

Each case knows what the inner read answered: `heq✝` is that answer, named `heq` by `rename_i` on the next line. The `none` case closes with `injection h`, because `none` and `some` never meet. In the `some` case, two injections take `h` apart:

:::state 24-round-trips/examples/TakeExactLemmas@k5 after

Then `subst h1 h2` ({{lesson 21-02}}) replaces `chunk` by `x :: c` and `rest` by `r` everywhere, and `⟨c, heq, rfl⟩` is the answer: the witness `c`, the fact `heq`, and `rfl` for `x :: c = x :: c`.

In `takeExact_sound` itself, the step takes that answer apart again with `obtain ⟨c, heq, rfl⟩ := takeExact_cons_some n x tl chunk rest h`. The pattern has three parts, one per piece of the `∃ … ∧ …`: `c` names the witness, `heq` names the fact about the inner read, and `rfl` in the last place does not name the equation `chunk = x :: c` at all. It uses it at once, as `subst` would: `chunk` is replaced by `x :: c` everywhere, and the equation is gone. Before and after:

:::state 24-round-trips/examples/TakeExactLemmas@s3 both

After the step, `chunk` has disappeared: the goal and `h` speak of `x :: c` instead, and the new `heq` is about the tail. Now `ih tl c heq` gives the length of `c` and `c ++ rest = tl`, and both parts of the goal follow.

### What to generalize

`ih tl c heq` applies the induction hypothesis to the tail and to the shorter chunk. That works only because the proof started `induction n generalizing xs chunk`. Without it:

```lean src=chapters/24-round-trips/demos/IHStuck.lean
    | cons x tl =>
      obtain ⟨c, heq, rfl⟩ := takeExact_cons_some n x tl chunk rest h
      obtain ⟨hl, ha⟩ := ih heq
```

:::read-the-error 24-round-trips/demos/IHStuck
- Lean underlines `heq` in `ih heq`, line {{fact 24-round-trips/demos/IHStuck first_error_line}}. "Application type mismatch": the function `ih` got an argument of the wrong type.
- `heq` says what the inner read answered: `takeExact n` on the tail `tl` gave `some (c, rest)`, a shorter chunk. `ih` wants a fact about `takeExact n` on the whole input `x :: tl`, and the whole chunk `x :: c`.
- The cause is earlier: `induction n` with nothing generalized. The input and the chunk were in the context before the induction started, so the hypothesis is about those two lists, fixed. The step changes both.
- The fix is {{lesson 08-04}}'s: generalize what the step changes, `induction n generalizing xs chunk`. Then `ih` starts with a `∀` over `xs` and `chunk`, a function you can give the tail and the shorter chunk.
:::

:::figure I2402 caption="What you're looking at: one step of takeExact. The input and the chunk shrink from the outer call to the inner one; the rest is the same. Generalize the two that change." misread="the induction hypothesis follows the tail by itself"

`fun_induction` ({{lesson 08-05}}) follows the function's own recursion and picks the generalization for you. This chapter does it by hand, because choosing what to generalize is the skill a codec proof keeps needing, and the checks of its induction exercises refuse `fun_induction`, `grind` and `simp_all` for that reason.

:::fold Write something before opening: does `rest` need generalizing here? What would happen if you generalized it anyway?
No. Every step hands the same `rest` on: the inner call's rest is the outer call's rest. Generalizing it anyway is harmless. `demos/GeneralizeRest.lean` proves the lab's theorem with `induction n generalizing xs chunk rest`; the hypothesis then starts with a `∀` over `rest` too, and the only other change is one more argument where it is applied:

```lean src=chapters/24-round-trips/demos/GeneralizeRest.lean
      obtain ⟨hl, ha⟩ := ih tl c rest heq -- @at g4
```

The file builds with {{fact 24-round-trips/demos/GeneralizeRest errors}} errors. Generalize what the step changes; generalizing more costs an argument, and generalizing less gets stuck.
:::

### Every answer of an `Option`

The Core asks you to state what every answer of a take function is. For an `Option` `o`, `r ∈ o` is read "`r` is in `o`" and typed `\in`; it says that `o` is `some r`. So `∀ r ∈ o, …` says something about the answer when there is one, and holds with nothing to check when `o` is `none`. In `demos/OptionMembership.lean`, `3 ∈ some 3` decides to {{fact 24-round-trips/demos/OptionMembership#memSome eval}} and `3 ∈ none` to {{fact 24-round-trips/demos/OptionMembership#memNone eval}}. A claim about every answer of `decodeFrame` on a frame with a byte after it decides to {{fact 24-round-trips/demos/OptionMembership#allAnswers eval}}; on the short frame `[5, 7, 8]`, where there is no answer, it decides to {{fact 24-round-trips/demos/OptionMembership#noAnswer eval}}. When the answer is a pair, `r.1` and `r.2` are its two parts ({{lesson 24-02}}).

### One idea, two hands

:::two-handed code name="takeExact's soundness"
For a decoder, `takeExact_sound` says the chunk it hands over is exactly the next `n` bytes, and the rest is exactly what follows: nothing dropped, added or reordered. The proof inducts on the count, generalizing the input and the chunk, and takes each answer apart with `injection`.
:::

:::two-handed math name="the prefix cancellation"
A list can be cut at a given length in only one way. So if `xs ++ ys = xs' ++ ys'` and `xs` and `xs'` have the same length, then `xs = xs'` and `ys = ys'`. `examples/PrefixCancel.lean` proves it by induction on `xs`, generalizing `xs'`, which shrinks with it; in the step, `injection` splits the equation of two `::` cells into the heads and the tails.

```lean src=chapters/24-round-trips/examples/PrefixCancel.lean
theorem prefix_cancel {α : Type} (xs ys xs' ys' : List α) (h : xs ++ ys = xs' ++ ys')
    (hl : xs.length = xs'.length) : xs = xs' ∧ ys = ys' := by
```
:::

:::fold Write something before opening: the library surely has the prefix cancellation already. How would you find its name?
Ask `exact?` ({{lesson 11-03}}) on the statement. `demos/PrefixSearch.lean` pins its answer:

```lean src=chapters/24-round-trips/demos/PrefixSearch.lean
/--
info: Try this:
  [apply] exact List.append_inj h hl
-/
#guard_msgs in
example {α : Type} (xs ys xs' ys' : List α) (h : xs ++ ys = xs' ++ ys')
    (hl : xs.length = xs'.length) : xs = xs' ∧ ys = ys' := by
  exact?
```

Both halves of the chapter's codec say the same thing: a length tells you where to cut.
:::

:::paper
Claim: if `takeExact n xs` answers `some (chunk, rest)`, then `chunk` has length `n` and `chunk ++ rest = xs`. Proof by induction on `n`, for all `xs` and `chunk` at once. If `n = 0`, `takeExact` answers `some ([], xs)`; equal `some`s have equal contents, so `chunk = []` and `rest = xs`, and both parts hold. If `n` is `m + 1`, the input cannot be empty, or there would be no answer; say it is `x :: xs'`. Then the inner read of `xs'` answered some `(c, rest)`, and `chunk = x :: c`. The induction hypothesis, at `xs'` and `c`, gives `c` of length `m` and `c ++ rest = xs'`; so `x :: c` has length `m + 1`, and `(x :: c) ++ rest = x :: (c ++ rest) = x :: xs'`.
:::

:::not-proved
These are facts about lists, not about buffers in memory: no theorem here mentions an array, an index or a socket. `takeExact_sound` assumes the whole input is present; it says nothing about a reader that receives bytes in pieces, where "too few bytes so far" and "too few bytes ever" differ. `takeExact_append` needs no cap, but every frame theorem built on it does. The proofs use the axioms {{fact 24-round-trips/examples/TakeExactLemmas axioms}}.
:::

:::from-code
`injection` is pattern matching on an equation. In a language with algebraic data types, `match (a, b) { (Some(x), Some(y)) => … }` binds the contents of two values built by the same constructor; `injection` is the proof that the bound contents are equal when the values are.
:::

:::from-math
Injectivity and disjointness of constructors are the "no confusion" properties of an inductive type, and Lean derives them for every inductive definition (the generated `noConfusion` principle).
:::

## IN YOUR EDITOR

Open `chapters/24-round-trips/examples/TakeExactLemmas.lean` and put the cursor at the end of line {{fact 24-round-trips/examples/TakeExactLemmas#z3 line}}, the second `injection` in the case for zero of `takeExact_sound`. The Infoview shows:

:::state 24-round-trips/examples/TakeExactLemmas@z3 after

`hpair` is gone: it became `h1` and `h2`, one equation per slot of the pair. The next line, `subst h1 h2`, replaces `chunk` and `rest` everywhere, and the goal becomes a fact about `[]` and `xs` that `rfl` proves twice. Then move to the `obtain` line in the step case, and compare `chunk` before and after it.

Check this lesson's exercises from the repository root:

```sh
./prove check 24-03
```

The lab's file, checked on its own, reports this:

:::expected 24-round-trips/examples/TakeExactLemmas

## PRACTICE

**Warm-up** (`24-03-ex1`, 6 minutes): prove that `takeExact n xs` is `none` whenever `xs` holds fewer than `n` items, by induction on `n`. Its step reads from the tail, so the first decision is what to generalize. It is the other side of `takeExact_append`, and the lab does not prove it.

**Core** (`24-03-ex2`, 8 minutes): write `Sound take`, what every answer of a take function must be, with `∀ r ∈ …`, and prove it for the service's reader, which guards the count and then calls `takeExact`. `takeExact_sound` is supplied. The check tries your statement on wrong take functions a teammate might write.

**Off the clock.** `24-03-st` asks three questions about the lab's states: what `ih` quantifies over in `takeExact_sound`, which step of `takeExact_cons_some` removes `some`, and what one of the pair's equations says.

:::exercises

## EXPLAIN IT

Open `chapters/24-round-trips/NOTES.md` (run `./prove notes 24` first if it does not exist yet) and answer the three prompts under 24-03, about the Core exercise. For the second prompt, say which clause of your statement each wrong take function broke. For the third, say what your statement allows when a take function answers `none`.

Compare your answers with "24-03 check your explanation" in `chapters/24-round-trips/HINTS.md`.

## CARDS

```card
id: 24-03-a
q: Your induction on `n` is stuck: the hypothesis mentions the whole input and the whole chunk, and the step has a fact about the tail. What do you generalize?
a: The variables the step changes: the input and the chunk, `induction n generalizing xs chunk`. The rest is the same in every step, so it can stay fixed.
```

```card
id: 24-03-b
q: `h : some (a, b) = some (c, d)`. What does `injection h with h'` give, and when does `injection` not apply?
a: `h' : (a, b) = (c, d)`; a second `injection` gives `a = c` and `b = d`. It needs constructor applications on both sides; on an equation between values of a defined function, such as `half a = half b`, it fails.
```
