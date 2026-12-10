---
id: 42-02
title: Designing a lemma API
minutes: 39
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: [10-03]
lens: both
lab: tactic-predictor
lab_model: 42-proof-engineering/demos/SimpNormalFormClash
figures: [I145, I157]
recall: [10-01-b, 10-03-b, 42-01-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why two `@[simp]` lemmas that undo each other make `simp` fail ({{lesson 10-01}}), the three ways to let `grind` use a definition ({{lesson 10-03}}), and what made a client proof fragile in {{lesson 42-01}}. The first matters most today. {{lesson 10-01}} showed that the direction of one tagged lemma matters; this lesson shows that the tags of a whole library have to agree with each other.

## COMMIT

In {{lesson 42-01}} you were the client: a library changed, and your proof had to survive it. Now you are the library author. The quota library has a new lemma that spells `charge` out as the structure it builds. Its author tagged it `@[simp]` (read "tagged simp") next to the lemma clients already use:

```lean
/-- `charge` spelled out as a structure. -/
@[simp] theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ := rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega
```

One fact about `simp` you need: it rewrites a term from the inside out. Before it tries a lemma on `f x`, it has already rewritten `x` as far as its lemmas go.

```commit
id: a
kind: choice
prompt: Both lemmas are tagged `@[simp]`. Does a bare `simp` close `((q.charge n).charge m).remaining = q.remaining - n - m`?
choice: x | Yes: `remaining_charge` matches the outer `remaining` and fires twice. | misc=simp-lemma-always-fires
choice: z | Yes: when one order of rewrites gets stuck, `simp` backs up and tries another. | misc=simp-searches-to-close
choice: w | No: the two lemmas undo each other, so `simp` stops at a loop. | misc=clash-is-loop
choice: y | No: `charge_def` rewrites each inner `charge` before `remaining` is reached. | correct
feedback: x | That is what would happen if `remaining_charge` were the only tagged lemma about `charge`. Inside first means the inner `charge` terms are rewritten before `simp` looks at `remaining`, and by then the pattern is gone.
feedback: z | `simp` does not back up. It rewrites with whatever tagged lemma matches where it is looking, and it stops when nothing matches any more, closed or not.
feedback: w | Neither lemma is the reverse of the other: `charge_def` turns a charge into a structure, `remaining_charge` turns `remaining` of a charge into a subtraction. `simp` does not loop here; it stops, with a goal left.
feedback: y | Right. The LAB shows what is left.
```

The library goes further. It seals `remaining` with `@[irreducible]` ({{lesson 41-04}}) and states, once, what `remaining` means (`demos/SealedRemaining.lean`):

```lean
/-- Units left before the limit (0 once the limit is passed). -/
@[irreducible] def remaining (q : Quota) : Nat := q.limit - q.used

/-- The characterizing lemma: what `remaining` means, stated once by the library. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  rfl
```

```commit
id: b
kind: choice
prompt: A client wants `(Quota.mk 2 5).remaining = 3`: 5 units of limit, 2 used. Which one-line proof still works after the seal?
choice: x | `rfl` | misc=seal-is-cosmetic
choice: y | `decide` | misc=seal-is-cosmetic
choice: v | `rw [← remaining_eq]` | misc=rewrite-either-way
choice: z | `simp only [remaining_eq]` | correct
choice: w | None of them: a sealed definition cannot be unfolded at all. | misc=seal-is-a-lock
feedback: x | `rfl` has to compute `remaining` to see that both sides are 3, and the seal tells it not to look inside `remaining`.
feedback: y | `decide` evaluates the claim to `true` by computation, and the computation stops at the sealed `remaining`.
feedback: v | `←` rewrites right to left: it looks for `limit - used` in the goal, to turn it into `remaining`. The goal has `remaining`, not `limit - used`, so nothing matches.
feedback: z | Right. The lemma rewrites `remaining` into `limit - used`. `simp only` also reduces a field of a structure written out, such as `{ used := 2, limit := 5 }.limit`, to its value, and its built-in procedures evaluate arithmetic on numerals, so this one call closes the goal: {{fact 42-proof-engineering/demos/SealedRemaining#s1 goals_after}} goals after it.
feedback: w | The seal stops `rfl` and `decide` at default transparency. A lemma the library proves, such as `remaining_eq`, still rewrites `remaining`, and so does `unfold remaining`, which asks for the unfolding by name.
```

## LAB

:::lab tactic-predictor model=42-proof-engineering/demos/SimpNormalFormClash caption="What you're looking at: the client goal of commit a in a library that tags both charge_def and remaining_charge; Lean ran each of four calls on it, and the lab shows what each left."
Predict each call before you open it: does it close the goal, leave a goal, or fail? The first is commit a's question. The last is what `simp?` printed for it.
:::

:::reveal a
A bare `simp` leaves a goal. So does `simp only [charge_def]`, with the same residue: the two calls did the same thing, because `charge_def` was the only lemma `simp` used. `simp only [remaining_charge]` closes the goal, and so does `simp [-charge_def]`: the default simp set with `charge_def` removed, written with a minus sign. The goal is fine; the library's tags are what failed.
:::

The residue `simp` leaves, as the Infoview shows it after the `simp` step of `two_charges`:

:::state 42-proof-engineering/demos/SimpNormalFormClash@c1 after

Both `charge`s are gone, rewritten into one structure `{ used := …, limit := … }`, read "the quota whose used is … and whose limit is …". `remaining` is still there, and no tagged lemma speaks of `remaining` of a structure, so `simp` stopped.

:::reveal b
`simp only [remaining_eq]` is the proof that works. `rfl` and `decide` fail at the seal; `rw [← remaining_eq]` looks for the wrong side. "None" is wrong: a lemma still rewrites a sealed definition, and so does `unfold remaining`, which asks for the unfolding by name. REASON shows each of these on the pinned toolchain, in `demos/SealedRemaining.lean`.
:::

## REASON

### A library's lemmas are its interface

If you picked "`remaining_charge` matches the outer `remaining`", you read a `@[simp]` lemma as firing wherever its left side appears in your goal; it fires only where its left side appears when `simp` gets there. If you picked the loop, you read two clashing lemmas as undoing each other; they do not, and `simp` stops because nothing matches.

A client proof can depend on a library's lemma names, its `@[simp]` and `@[grind]` tags and the bodies of its definitions; {{lesson 42-01}} showed them breaking, from the client's side. "API" (application programming interface) is the programmer's word for the part of a library that other code is meant to use; here the other code is proofs. **Designing a lemma API** means choosing what clients may depend on, and making that choice work: tags that cooperate, one stated meaning for each definition, and the rest sealed.

### Simp normal form

{{lesson 10-01}} defined the **normal form** of a goal for a simp set: what is left when no lemma in the set matches. A library designer turns that around: for each kind of term, pick the shape every goal should end in, the **simp normal form**, and tag a lemma `@[simp]` only if it rewrites toward that shape.

The quota library's shape keeps its own words: `remaining`, `charge`, numbers. Its tagged lemmas are **push lemmas**, each pushing one operation through another: `remaining_charge`, `charge_charge` (two charges are one), `remaining_reset`. `charge_def` is an **unfolding lemma**: it replaces `charge` by its body. A library needs both kinds, and it cannot tag both kinds for the same operation.

:::figure I145 caption="What you're looking at: tagged lemmas that all point to one shape; then the clash, the goal drawn as a tree numbered in simp's visiting order, inside first. charge n q is q.charge n." misread="any true equation is a good simp lemma"

Here is the client theorem of commit a, closed by `simp` alone, in the library that tags both:

:::read-the-error 42-proof-engineering/demos/SimpNormalFormStuck
- Lean underlines the `by` of `two_charges`, on line {{fact 42-proof-engineering/demos/SimpNormalFormStuck first_error_line}}: the whole proof ended with a goal left, so the error sits where the proof starts.
- The goal is the residue of `simp`: `remaining` of a structure on the left.
- The cause is in the library: `charge_def` is tagged, so `simp` rewrote both `charge`s before `remaining_charge` could match.
- The library's fix: keep `charge_def` as a named lemma, untagged. A client's fix: `simp only [remaining_charge]` or `simp [-charge_def]`.
:::

In the clashing library, `simp?` names only the unfolding lemma:

```lean
/--
info: Try this:
  [apply] simp only [charge_def]
-/
#guard_msgs in
example (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = q.remaining - n - m := by
  simp?
  simp only [remaining]
  omega
```

In `demos/SimpNormalFormFixed.lean`, `charge_def` is still a theorem but untagged; `simp` closes the goal, and `simp?` names the push lemma:

```lean
/--
info: Try this:
  [apply] simp only [remaining_charge]
-/
#guard_msgs in
example (q : Quota) (n m : Nat) :
    ((q.charge n).charge m).remaining = q.remaining - n - m := by
  simp?
```

The rule behind the picture: **a tagged lemma's left side must already be in normal form**, so no other tagged lemma may rewrite any part of it. `remaining_charge`'s left side contains `q.charge n`, which `charge_def` rewrites. Three rules of thumb follow:

- Tag push lemmas: `remaining_charge`, `charge_charge`, `remaining_reset`.
- Keep unfolding lemmas (`charge_def`, `remaining_eq`) named but untagged; clients ask for them with `simp only […]` or `rw`.
- Never tag a lemma and its reverse: the pair loops ({{lesson 10-01}}).

:::fold Write something before opening: why is the structure form `{ used := …, limit := … }` a bad normal form for this library?
A client's statements are about `remaining`, `charge` and `reset`, so the library's lemmas are stated in those words too. Once a goal is in structure form, no lemma about `remaining` or `charge` matches any more, and `simp` can only unfold further. A normal form should be a shape the library's own lemmas can still read.
:::

The math library meets the same rule. `TriLib` (`examples/TriLib.lean`), the chapter's triangular-number library, defines `tri` by recursion and tags `tri_succ`, which peels one step off `tri (n + 1)` and leaves `tri n`, the way a push lemma leaves `remaining`. It leaves Gauss's formula `two_mul_tri` untagged. `demos/TriNormalForm.lean` tags the formula too. On `2 * tri (n + 1)`, `simp` rewrites the inside first, with `tri_succ`, and the product the formula waits for is gone:

:::state 42-proof-engineering/demos/TriNormalForm@m1 after

There, `simp?` prints `simp only [tri_succ]`: the formula never fired. Its left side, `2 * tri n`, also rarely appears as written; on `tri n + tri n` the tag does nothing:

```lean
/-- error: `simp` made no progress -/
#guard_msgs in
example (n : Nat) : tri n + tri n = n * (n + 1) := by
  simp
```

Named, the formula does the work: `have h := two_mul_tri n` and `omega` prove that fact. Clients cite `two_mul_tri` by name.

### Characterizing lemmas and sealing

A **characterizing lemma** says what one definition means, once, in terms clients already know: `remaining_eq` says `q.remaining = q.limit - q.used`. With it proved, the library can seal the definition with `@[irreducible]` ({{lesson 41-04}}), read "tagged irreducible". The attribute is a hint to the **elaborator**, the part of Lean that runs tactics: by default its `rfl` and `decide` no longer unfold the definition.

:::read-the-error 42-proof-engineering/demos/SealedRfl
- Lean underlines `rfl`, on line {{fact 42-proof-engineering/demos/SealedRfl first_error_line}}: the tactic itself failed.
- "is not definitionally equal": `rfl` could not compute both sides to one value, because the sealed `remaining` stays as it is.
- The statement is true; the proof depends on a body the library asked clients not to read.
- The fix: `simp only [remaining_eq]`, which rewrites `remaining`, reduces the fields of `Quota.mk 2 5` and evaluates `5 - 2`, closing the goal.
:::

`decide` stops at the same place (`demos/SealedRemaining.lean`). Three proofs in that file pass, two by naming the definition: a seal changes the default, not what you can ask for by name:

```lean src=chapters/42-proof-engineering/demos/SealedRemaining.lean lines=62-73
```

:::figure I157 caption="What you're looking at: the transparency levels of 41-04 again. A sealed definition such as remaining sits in the irreducible region: rfl and decide stop short of it, unfold by name still reaches it." misread="if `rfl` fails the terms are different"

If you picked "none of them", you read the seal as a lock. It is a convention that tells clients the body is not part of the API. If you picked `rfl` or `decide`, you read it as cosmetic: it changes what the elaborator computes by default, and those two tactics are computation.

:::deeper
The kernel, which re-checks every finished proof, ignores the hint. `demos/SealedKernel.lean` (read only) proves the same closed goal with `decide +kernel`, which hands the evaluation to the kernel, and with `with_unfolding_all rfl`, which lets `rfl` unfold every definition: both pass with no message. `@[irreducible]` shapes what tactics do; it hides nothing from Lean.
:::

:::lean src=chapters/42-proof-engineering/demos/SealedRemaining.lean
`@[irreducible]` stops `rfl` and `decide` unfolding a definition by default; lemmas and naming the definition still reach its body.
:::

Why seal? So that the library can change the body later: a proof through `remaining_eq` survives any body for which `remaining_eq` still holds. This lesson's Core runs your file against two sealed versions with different bodies; {{lesson 42-03}} draws the same line around a whole file.

:::two-handed math name="the sealed triangle"
`demos/SealedTri.lean` defines `tri n = 0 + 1 + ⋯ + n` by Gauss's closed form `n * (n + 1) / 2` and seals it. Its characterizing lemma is the formula doubled, so that no division appears: `two_mul_tri n : 2 * tri n = n * (n + 1)`. `decide` stops at the seal; through the formula, a closed fact and a general one both go through:

```lean
/-- A client's closed fact, through the formula. -/
theorem tri_four : tri 4 = 10 := by
  have h := two_mul_tri 4
  omega

/-- A client's general fact, through the formula: each triangular number is at most the next. -/
theorem tri_le_tri_succ (n : Nat) : tri n ≤ tri (n + 1) := by
  have h1 := two_mul_tri n
  have h2 := two_mul_tri (n + 1) -- @at t1
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at h1 h2 -- @at t2
  omega
```

`omega` reads `tri 4` as an unknown number and solves for it from `h`.
:::

:::two-handed code name="the sealed quota"
`demos/SealedRemaining.lean` seals `remaining` and states `remaining_eq`. A general client fact goes through the lemma, never through the body:

```lean
/-- A general client fact, through the lemma. -/
theorem remaining_le_limit (q : Quota) : q.remaining ≤ q.limit := by
  rw [remaining_eq]
  omega
```

A later version may compute `remaining` with an `if`; as long as it proves `remaining_eq`, this proof does not change.
:::

Why the triangle needs the `simp only` line: `omega` decides **linear arithmetic** over `Nat` and `Int`, sums of unknowns times numerals. A product of two unknowns, such as `n * n`, is outside that fragment, so `omega` treats each product as a fresh unknown. Before the line, `h1` and `h2` hold two different products, two unrelated unknowns. After it, both are sums that share the product `n * n`:

:::state 42-proof-engineering/demos/SealedTri@t2 both

:::from-math
Think of how analysis uses the real numbers. Most courses construct ℝ once, by Dedekind cuts or Cauchy sequences, and then never look at the construction again: every proof goes through the axioms of a complete ordered field. Those axioms are the characterizing lemmas, and not looking at the cuts is `@[irreducible]`. A proof that opened the cuts would break if someone swapped in the Cauchy construction; a proof from the axioms would not. The math Cores of this lesson and of {{lesson 42-03}} (`42-02-ex2m`, `42-03-ex2m`) run your file against two constructions of `tri` for that reason.
:::

:::deeper
Mathlib goes one step further with `irreducible_def`. It does not tag the definition; it hides the body behind an opaque wrapper and generates the defining equation as a lemma named `<name>_def`, which is then the only way to the body. `math/chapters/42-proof-engineering/demos/IrreducibleDefTri.lean` defines `tri` with it:

```lean src=math/chapters/42-proof-engineering/demos/IrreducibleDefTri.lean lines=13-57
```

`unfold tri` reaches only the wrapper, and `decide +kernel` cannot evaluate it either; `rw [tri_def]` proves the fact. Against `@[irreducible]` above, `unfold` and the kernel succeed. A characterizing lemma you state yourself, such as Gauss's formula, is often a better interface than the defining equation, because it says what clients want to know.
:::

### Deliberate `@[grind]` tags

`grind` ({{lesson 10-03}}) has its own lemma set, and an API decides what goes in it too. With `remaining` sealed and nothing tagged for `grind`, a one-word client proof fails:

:::read-the-error 42-proof-engineering/demos/GrindApi
- Lean underlines `grind`, on line {{fact 42-proof-engineering/demos/GrindApi first_error_line}}. `grind` assumed the opposite of the goal, `h`, and looked for a contradiction.
- The assignment block gives numbers to terms `grind` could not see into, `q.remaining` and `(charge n q).remaining`, that make `h` true.
- To `grind`, `remaining` is an unknown function: nothing links `remaining` of a charged quota to `remaining` of the original.
- The fix is in the API: tag lemmas that tell `grind` what `remaining` and `charge` mean.
:::

Read the assignment as a model, a mathematician's countermodel: a world in which `remaining` is an arbitrary function from quotas to numbers, and the goal is false. Each equation you tag for `grind` is a constraint that world must also satisfy; tag enough of them and no such world is left. `demos/GrindApiTagged.lean` tags the characterizing lemma and the two **field lemmas**, `used_charge` and `limit_charge`, which say what a charge does to each field:

```lean src=chapters/42-proof-engineering/demos/GrindApiTagged.lean lines=23-32
```

`@[grind =]`, read "tagged grind equals", uses the equation's left side as a pattern: whenever a term of that shape appears among `grind`'s facts, the equation is added (the docstring of `grind`, `Init/Grind/Tactics.lean` in Lean's source). With these three, the one-word proof passes:

```lean
/-- A client fact: a charge never increases what remains. -/
theorem charge_remaining_le (q : Quota) (n : Nat) : (q.charge n).remaining ≤ q.remaining := by
  grind
```

The `grind` and `simp` sets are separate: `remaining_eq` is tagged for `grind` only, and stays an untagged unfolding lemma for `simp`.

### Two consistent normal forms

Some libraries tag the characterizing lemma for `simp` too, and stay consistent:

| | Normal form in the library's words | Normal form in fields and arithmetic |
|---|---|---|
| Tagged `@[simp]` | push lemmas: `remaining_charge`, `charge_charge`, the field lemmas | the characterizing lemma `remaining_eq`, the field lemmas |
| What a goal ends as | `q.remaining - n` | `q.limit - (q.used + n)` |
| Pick it when | clients reason in the library's own words, and the body may change | clients finish with arithmetic tactics, and the definition is a stable formula |

Either is consistent, since no tagged lemma rewrites another's left side; mixing them is not. Pick one per library, and write it in the docstrings. Every library in this chapter's exercises uses the first, including this lesson's `QuotaSealed` (field lemmas tagged, `remaining_eq` untagged) and the `QuotaKit` of {{lesson 42-03}}.

### An API checklist

For each lemma or definition a library exports, decide on purpose:

| Question | The quota library's answer |
|---|---|
| Name | Mathlib's convention, the left side's operations from the outside in: `remaining_charge` for `(q.charge n).remaining`, so clients guess right. |
| Statement | Left side in normal form, right side simpler; a characterizing lemma in words clients know. |
| `@[simp]`? | Push lemmas yes, unfolding lemmas no, never a lemma and its reverse. |
| `@[grind]`? | The characterizing and field lemmas, so `grind` sees through the seal. |
| Sealed? | Once the characterizing lemma is proved. |
| Docstring | What it says in words; for a definition, which lemma clients use; for the library, its normal form. |

:::deeper
The rule "a tagged lemma's left side must be in normal form" can be checked by a tool. Batteries, a library Mathlib builds on, has a linter named `simpNF`; its documentation says it "checks that the left-hand side of a simp lemma is not simplified by a different lemma" ([source at the revision this course's Mathlib uses](https://github.com/leanprover-community/batteries/blob/b4b25a3886a16daacaf6615c2eea7170a6e8f458/Batteries/Tactic/Lint/Simp.lean)). `math/chapters/42-proof-engineering/demos/SimpNFClash.lean` runs it on the clashing quota library and pins the part of its report that names the lemmas:

```lean src=math/chapters/42-proof-engineering/demos/SimpNFClash.lean lines=38-48
```

It reports `remaining_charge` and names `charge_def` as the lemma that simplifies its left side. The Lean reference manual's section on [simp normal forms](https://lean-lang.org/doc/reference/4.36.0/The-Simplifier/Simp-Normal-Forms/) adds the other half: right-hand sides should be in normal form too, which helps rewriting stop.
:::

:::from-code
A lemma API plays the part of a public interface. A tagged simp lemma is closer to an event handler than to a function: it runs whenever its pattern appears, so two handlers that react to the same event can fight. Sealing a definition is like keeping a field private behind a getter: the getter's contract (`remaining_eq`) is public, the representation is not. As with reflection in Java or C#, a determined client can still look inside (`unfold`); the seal says that doing so is at the client's own risk.
:::

:::paper
A charge never increases what remains. Let q be a quota and n a number of units. By the characterizing lemma, what remains after the charge is the charged quota's limit minus its used, and by the two field lemmas these are q's limit and q's used plus n. So what remains is limit − (used + n), where subtraction stops at 0. Subtracting a larger number from the same limit never leaves more, so this is at most limit − used, which by the characterizing lemma again is what remained before the charge. The argument never mentions how remaining is computed, only what it means.
:::

:::not-proved
The quota lemmas say nothing about whether `used` and `limit` match the counters of a real service, and `remaining_eq` is only as useful as its statement: a library could seal a wrong definition and prove a matching wrong lemma. A seal is not a secret: the kernel and `unfold` still read the body. One-word `grind` proofs can bring in an axiom you did not write: `charge_remaining_le` in `demos/GrindApiTagged.lean` depends on {{fact 42-proof-engineering/demos/GrindApiTagged axioms}}. The same file pins `#print axioms` for the three tagged lemmas, and none of them depends on any axiom, so these come from the proof `grind` built. If your project must stay constructive, check `./prove axioms` on every proof that uses `grind`.
:::

## IN YOUR EDITOR

Open `chapters/42-proof-engineering/demos/SimpNormalFormClash.lean` and put the cursor at the end of line {{fact 42-proof-engineering/demos/SimpNormalFormClash#c1 line}}, the `simp` step of `two_charges`. The Infoview shows:

:::state 42-proof-engineering/demos/SimpNormalFormClash@c1 after

Move the cursor down one line, to the end of `simp only [remaining]`, and watch `remaining` disappear from both sides. Then open `demos/SimpNormalFormFixed.lean`, the same library with `charge_def` untagged, and put the cursor after its `simp?`: the suggestion names `remaining_charge`. Check this lesson's exercises from the repository root:

```sh
./prove check 42-02
```

To check the demo on its own, run `./prove check chapters/42-proof-engineering/demos/SimpNormalFormClash.lean`. You should see:

:::expected 42-proof-engineering/demos/SimpNormalFormClash

The Core items import a sealed library that exists only in the grader's workspace, so the Infoview shows no goals there. Read the exported statements in the item's README, put `trace_state` on its own line in a proof and run `./prove check 42-02-ex2` (or `-ex2m`) to see the goal at that line, and read Lean's message before the line that names a version.

## PRACTICE

**Warm-up** (`42-02-ex1`, about 5 minutes): a quota library that tags unfolding lemmas next to push lemmas, and three locked client theorems that a bare `simp` does not close. Make the push lemmas do the work.

**Core, code** (`42-02-ex2`, about 8 minutes): a library that seals `remaining` and exports only `remaining_eq` and the two field lemmas. State the push lemma it lacks, then prove three client theorems. Your file is checked against two versions of the library whose bodies for `remaining` differ.

**Core, math** (`42-02-ex2m`, about 8 minutes): a library that seals the triangular numbers and exports only Gauss's formula, doubled. State `tri_zero` and `tri_succ` from it, then prove three client facts. Your file is checked against two versions of the library that compute `tri` in different ways.

Do either Core variant; both count.

**Read the proof state** (`42-02-st`, off the clock): in `demos/SimpNormalFormClash.lean`, which lemma fired, which tagged lemma never did, and after which step `remaining` disappears. Then prove a client theorem in the clashing library so that the push lemma fires.

:::exercises

## EXPLAIN IT

Open `chapters/42-proof-engineering/NOTES.md` (run `./prove notes 42` first if it does not exist yet) and answer the three prompts under 42-02, about the Core exercise you did (`42-02-ex2` or `42-02-ex2m`).

Compare your answers with "42-02 check your explanation" in `chapters/42-proof-engineering/HINTS.md`.

## CARDS

```card
id: 42-02-a
q: When does a true `@[simp]` lemma never fire?
a: When another `@[simp]` lemma rewrites part of its left side first (`simp` rewrites the inside of a term first). Keep unfolding lemmas untagged so that push lemmas can match.
```

```card
id: 42-02-b
q: What does `@[irreducible]` stop, and what still works?
a: It tells the elaborator not to unfold the definition by default, so `rfl` and `decide` stop at it. The library's lemmas, `unfold` and `simp only [f]` by name, and the kernel still see the body. Mathlib's `irreducible_def` hides the body behind its `_def` lemma.
```
