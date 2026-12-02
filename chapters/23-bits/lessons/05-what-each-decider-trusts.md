---
id: 23-05
title: What each decider trusts
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: ["decide (+kernel)"]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 23-bits/examples/DeciderTerritory
figures: [I83b, I83]
recall: [10-02-b, 12-05-b, 23-03-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a `Decidable` instance carries ({{lesson 10-02}}), what you trust when `native_decide` closes a goal ({{lesson 12-05}}), and what a `bv_decide` proof trusts and does not trust ({{lesson 23-03}}). Today all three meet. This chapter has proved claims about bits with three tools that settle a claim by computing, and {{lesson 12-05}} named a fourth. This lesson puts the four side by side and asks one question of each: who ran the computation, and what does the proof ask you to believe about that run?

## COMMIT

A **decider** ({{lesson 10-02}}) is a procedure that settles a class of claims by computing a yes or a no. A proof's **footprint** is its axiom list ({{lesson 23-03}}): what the proof trusts beyond the kernel's own rules. This lesson adds one new form of a tactic you know: `decide +kernel`, read "decide with the kernel option" and typed exactly so. A word after `+` is a configuration option: it changes how the tactic runs, not what it proves.

In {{lesson 23-02}}, `decide` met a true claim about every pair of bytes, the safe midpoint `midSafe8 lo hi := lo + (hi - lo) / 2` on `UInt8`, and ran out of heartbeats (`demos/MidSafeDecideEight.lean`).

```commit
id: a
kind: choice
prompt: `decide` ran out of heartbeats on a true claim about every pair of bytes (`MidSafeDecideEight`). What does `decide +kernel` change?
choice: y | Who computes: the kernel evaluates the decision, and the footprint stays the same. | correct
choice: x | It runs compiled code and records the answer as an axiom, as `native_decide` does. | misc=kernel-flag-adds-axiom
choice: v | It lets the kernel accept the claim without evaluating the pairs at all. | misc=kernel-flag-skips-check
choice: w | Nothing: `decide` proves every true finite claim; it only needed more time. | misc=M45
feedback: y | Right. The same decision is evaluated by a different program, and the proof trusts nothing new. REASON shows where each program runs and why one finishes where the other stops.
feedback: x | That is what `native_decide` does: it runs compiled code and records the answer as an axiom made for that one proof. `+kernel` goes the other way: it hands the whole evaluation to the kernel, the part of Lean you already trust, and adds no axiom.
feedback: v | The kernel accepts nothing it has not checked. With `+kernel` it evaluates the decision for every pair, as the elaborator tried to; the difference is which program does the work, not how much work is done.
feedback: w | Heartbeats are a budget for the elaborator's work, not a question about truth. The claim was true and closed, and `decide` still stopped. Raising the limit is not the fix: course files keep the default, and the question is which program should do the evaluating.
```

The same 4-bit midpoint claim from {{lesson 23-02}}, `lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi` for every pair of 4-bit words, is proved four ways: by `decide`, by `decide +kernel`, by `native_decide`, and by `bv_decide` after `unfold`.

```commit
id: b
kind: choice
prompt: The same 4-bit midpoint claim is proved four ways, and the `bv_decide` run on it reaches the SAT solver, as the midpoint proof of {{lesson 23-03}} did. Which two of the four axiom lists are identical, name for name?
choice: x | `native_decide`'s and `bv_decide`'s: both run compiled code. | misc=same-mechanism-same-footprint
choice: z | `decide`'s and `native_decide`'s: both evaluate the same instance. | misc=native-decide-is-fast-decide
choice: y | `decide`'s and `decide +kernel`'s. | correct
choice: w | No two: each decider leaves its own mark in the list. | misc=kernel-flag-trusts-more
feedback: y | Right. The same decision, evaluated by a different program, adds nothing to the list. The other two each add an axiom made for that one proof, and REASON compares what each one runs.
feedback: x | Both add an axiom made for one proof, but each axiom is named after its theorem and the tactic that made it, so the names differ, and `bv_decide`'s list also holds `Classical.choice`, which the library lemmas it uses bring in.
feedback: z | `native_decide` evaluates the same instance, but as compiled code outside the kernel, and it records the answer as an axiom made for that one proof. `decide` records nothing.
feedback: w | `decide +kernel` changes which program evaluates the decision, not what the proof trusts: its list is the one `decide` gives.
```

## LAB

:::lab tactic-predictor model=23-bits/examples/DeciderTerritory caption="What you're looking at: five goals from this chapter; Lean ran each candidate decider on each goal, and the lab shows which closed it and what the others said."
Before each goal, say which candidates close it and why the others stop: a free variable, a limit, a definition they cannot see inside, or a goal outside their territory. At the third goal, the chapter's opening example, the triple (100, `0xFFFF_FFFF_FFFF_FFFF`, 2) with the price written `2 ^ 64 - 1`, plain `decide` is left out: REASON shows what it does there.
:::

:::reveal a
Who computes. `decide +kernel` skips the elaborator's evaluation and lets the kernel evaluate the decision once. On the claim about every pair of bytes it finishes, and the axiom list is pinned in `demos/MidSafeKernelEight.lean`:

```lean src=chapters/23-bits/demos/MidSafeKernelEight.lean
theorem midSafe8_in_range :
    ∀ lo hi : UInt8, lo ≤ hi → lo ≤ midSafe8 lo hi ∧ midSafe8 lo hi ≤ hi := by
  decide +kernel

/-- info: 'MidSafeKernelEight.midSafe8_in_range' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms midSafe8_in_range
```

On the 4-bit claim, where both finish, the lists are equal: {{fact 23-bits/demos/MidFourDecide axioms}} for `decide`, {{fact 23-bits/demos/MidFourKernel axioms}} for `decide +kernel`. Those names come from the `BitVec` library lemmas the instances use, not from the decider.
:::

:::misconception M45 src=chapters/23-bits/demos/DecideOnPow.lean
"`decide` proves any true statement about finite things" is the belief {{lesson 10-02}} first tested. It needs a `Decidable` instance and a closed goal, and even then its evaluation in the elaborator can stop at a limit on a claim that is closed and true. `DecideOnPow` is such a claim: the opening example's triple. REASON opens it.
:::

:::reveal b
`decide`'s and `decide +kernel`'s. Here are the four footprints, generated from the pinned demos:

| Demo | Decider | Footprint |
|---|---|---|
| `MidFourDecide` | `decide` | {{fact 23-bits/demos/MidFourDecide axioms}} |
| `MidFourKernel` | `decide +kernel` | {{fact 23-bits/demos/MidFourKernel axioms}} |
| `MidFourNative` | `native_decide` | {{fact 23-bits/demos/MidFourNative axioms}} |
| `MidFourBv` | `bv_decide` | {{fact 23-bits/demos/MidFourBv axioms}} |

Each extra name starts with the theorem's own name, then `_native`, then the tactic that made it. In your editor the number at the end may differ; the course tool and the editor number it differently, for the same axiom. If you run `./prove axioms` on these demos, skip the `def` lines it also prints, and read "outside this file's allow-list" after the extra name as the course's label for a name beyond the standard three, which these demos were written to show ({{lesson 23-03}}). (`bv_decide`'s list also shows `Classical.choice`; {{lesson 23-03}} found it even where no solver ran.)
:::

## REASON

If you picked "it runs compiled code and records the answer", you read `+kernel` as more power paid for in trust. If you picked "the kernel accepts the claim without evaluating", you read it as a shortcut. If you picked "it only needed more time", you read `decide` as one step. It is two, and they run in different places.

### Two places a computation can run

When Lean checks your file, two programs take part. The **elaborator** reads what you typed, runs your tactics, and builds a proof term: a large program with many heuristics, and nothing it does is trusted. The **kernel** is a small program that checks the finished term against the rules of the logic. It is the part you trust ({{lesson 12-05}}), and every tactic is part of the elaborator.

`decide` works in both. First, in the elaborator, it evaluates the instance's `Bool` ({{lesson 10-02}}); only if that gives `true` does it build the proof, and then the kernel evaluates the same `Bool` again to check it. The elaborator's evaluation has two budgets: a recursion depth and the heartbeat limit ({{lesson 23-02}}). `decide +kernel` skips the first evaluation and builds the same kind of proof, so the kernel evaluates once. The `decide` docstring on the course's pin (the Lean version the course is fixed to) says so: hover `decide` in your editor and read the `+kernel` entry, or the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/). The kernel is a different evaluator, with built-in fast arithmetic on natural numbers written as numerals ([reference manual, natural numbers](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Natural-Numbers/)); it has limits too, but different ones.

So `MidSafeDecideEight` and `MidSafeKernelEight` are the same claim, evaluated by different programs. The elaborator stopped; the kernel finished.

Here is the opening example's triple as a closed claim, with the price written `2 ^ 64 - 1`. Nothing in it is unknown:

:::read-the-error 23-bits/demos/DecideOnPow
- Lean underlines `decide`, on line {{fact 23-bits/demos/DecideOnPow first_error_line}}: the tactic stopped, and the statement is not blamed.
- "maximum recursion depth has been reached": the elaborator's evaluation nested deeper than its limit. This is the third outcome of {{lesson 10-02}}, a stop that says nothing about truth. The claim is true.
- The cause is the power. Written as `0xFFFF_FFFF_FFFF_FFFF`, the same price lets plain `decide` close the same claim, with no axioms at all (`demos/DecideOnHex.lean`). Evaluating `2 ^ 64` at type `UInt64` in the elaborator is what runs too deep, as the next demo shows.
- The fix: `decide +kernel`, which leaves the evaluation to the kernel (`demos/DecideKernelOnPow.lean`), or a hex numeral. This is why the chapter writes hex numerals in claims that `decide` must evaluate.
:::

Why a power? `UInt64` computes `x ^ n` by multiplying once per unit of the exponent, and in the elaborator each multiplication of that chain costs several levels of recursion, so the depth grows with the exponent until it passes the limit. The kernel's evaluation does not spend that budget. `demos/PowDepth.lean` shows one exponent that passes and one that does not:

```lean src=chapters/23-bits/demos/PowDepth.lean
theorem pow_forty : (2 : UInt64) ^ 40 = 0x100_0000_0000 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem pow_sixty_three : (2 : UInt64) ^ 63 = 0x8000_0000_0000_0000 := by
  decide
```

The same file closes the `^ 63` claim with `decide +kernel`, and the opening example closes the same way:

```lean src=chapters/23-bits/demos/DecideKernelOnPow.lean
theorem hook_passes : canAfford 100 (2 ^ 64 - 1) 2 = true := by
  decide +kernel

/-- info: 'DecideKernelOnPow.hook_passes' does not depend on any axioms -/
#guard_msgs in
#print axioms hook_passes
```

:::lean src=chapters/23-bits/demos/DecideKernelOnPow.lean
`decide +kernel` changes who evaluates the decision, not what the proof trusts: its footprint is the one `decide` would give. It does not lift the other limits. A free variable stops both, as the lab's second goal shows, and each extra bit still doubles the inputs: no evaluator reaches `2 ^ 128` pairs.
:::

:::fold Write something before opening: if decide and decide +kernel trust the same thing, why write plain decide first?
Not for trust: the footprints are equal. The docstring names the real difference. The elaborator's evaluation respects **transparency**, a setting with which an author can keep a definition closed to tactics, for example with the attribute `@[irreducible]`; the kernel's evaluation ignores it and unfolds everything. `demos/IrreducibleLimit.lean` marks a constant `@[irreducible]`: plain `decide` stops at it ("failed to reduce … reduction got stuck"), and `decide +kernel` closes the same claim. Plain `decide` therefore sees the code the way your other tactics do, and respects the author's choice. The course habit: write `decide`, and add `+kernel` when a limit stops it, so a reader of the proof sees where the kernel had to compute.
:::

### Compiled code instead of the kernel

The **compiler** turns definitions into a program a machine runs. `native_decide` ({{lesson 12-05}}) compiles the instance's `Bool`, runs it, and, if it returns `true`, adds an axiom stating that this `Bool` is `true`, made for that one proof. The kernel then checks one step: from the axiom to your claim. It never sees the computation.

:::preview
`demos/MidFourNative.lean` is the 4-bit claim decided this way:

```lean src=chapters/23-bits/demos/MidFourNative.lean
theorem midSafe4_in_range :
    ∀ lo hi : BitVec 4, lo ≤ hi → lo ≤ midSafe4 lo hi ∧ midSafe4 lo hi ≤ hi := by
  native_decide
```

Its footprint: {{fact 23-bits/demos/MidFourNative axioms}}.
:::

What does that axiom ask you to believe? That the compiled program computes what the definitions say. That covers the compiler, the interpreter (the program that runs code without compiling it first) and the runtime (the support code every compiled Lean program runs on, for memory and arithmetic), for your whole decision procedure. It also covers code that replaces a definition at run time. An **attribute**, written `@[…]` above a definition, is an instruction to Lean about that definition: one marked `@[implemented_by f]` runs as `f`, another Lean function, and one marked `@[extern]` runs as a function written in C; the kernel never compares the replacement with the definition it replaces. The `decide` docstring names this cost for `+native`, the same mechanism as `native_decide`. {{lesson 25-04}} returns to replaced definitions. Graded work refuses the axiom ({{lesson 12-05}}).

### `bv_decide`'s axiom, compared

{{lesson 23-03}} found the same kind of axiom in `bv_decide`'s footprint, and the same function makes both: Lean's source calls it "the basis for `native_decide` and `bv_decide`". It compiles a closed `Bool`, runs it, and records `true`. What it runs is the difference.

For `native_decide`, it runs your decision procedure: whatever instance Lean found for your claim, with every definition it calls. For `bv_decide`, it runs one fixed library function, `verifyBVExpr`, the certificate checker, on the bit-blasted claim and the SAT solver's certificate. A library theorem proves that checker sound: `true` means no counterexample exists (`demos/CertificateChecker.lean`). The solver, a separate program shipped with Lean's toolchain, is never believed.

:::figure I83b caption="What you're looking at: decide and decide +kernel as pipelines; the same decision, evaluated by the elaborator and then the kernel, or by the kernel alone; nothing is added to the footprint." misread="`decide +kernel` trusts more than `decide`"

:::figure I83 caption="What you're looking at: native_decide and bv_decide as pipelines; each runs compiled code once, shaded and marked AXIOM; native_decide runs your whole decision, bv_decide only a proved checker." misread="`native_decide` is `decide` but faster"

The generated half of these figures is the footprint table in commit b's reveal: the figures say what each list means, the table says what each list is.

:::two-handed code name="a slow table check in CI"
A team proves facts about a lookup table, every byte value checked by `decide`, and the table grows. CI starts failing on the heartbeat limit, and someone proposes `native_decide`, since it turns the build green. Read its footprint first: the green now means "compiled code said `true`", and the team's proof trusts the compiler for every function the table calls, including any replaced at run time. The honest moves are `decide +kernel`, which may finish where the elaborator stopped, as in `MidSafeKernelEight`, with nothing new to trust, or a proof of the property for every input, by the `.toNat` route of {{lesson 23-04}}.
:::

:::two-handed math name="a finite check is a proof by cases"
On paper, the 4-bit midpoint claim can be proved by listing every pair of 4-bit words and checking each by arithmetic. That is a proof by cases. `decide` does the same work by evaluation: the kernel computes the check for every pair and accepts the claim only if each one passes. Because `decide` lists cases, it needs a finite domain. `omega` works differently: it reasons symbolically over all natural numbers, but only about linear terms, which is why `n * n` stops it on the odd-square claim of {{lesson 23-04}} (`demos/OddSquareNat.lean`), while `bv_decide` proves that claim for every 64-bit word (`demos/OddSquare.lean`). For every natural number, the claim needs an idea, and {{lesson 23-04}} gives the paper proof.
:::

### Choosing

Territory says which tool can reach a goal; footprint says what you then believe. Use the least trust that reaches the goal:

1. `decide`, for a closed claim over small finite data.
2. `decide +kernel`, when `decide` stops on a limit: same trust.
3. For a claim with variables or a 64-bit width: a proof through `.toNat` and `omega` ({{lesson 23-04}}), with standard axioms only. `grind` often reaches the same goal in one line, also with standard axioms, as at the lab's second goal; it does not show where each guard is used, so graded items ask for the moves. Or `bv_decide`, which adds one recorded run of a checker proved sound, and which is the tool for finding counterexamples.
4. `native_decide`: never in graded work.

:::paper
Claim: for 4-bit numbers `lo ≤ hi`, the value `lo + (hi - lo) / 2` lies between `lo` and `hi`. Because `lo ≤ hi`, the difference `hi - lo` does not wrap: it is the true difference `d`, between 0 and 15. Half of it, rounded down, is between 0 and `d`. So `lo + d / 2` is at least `lo` and at most `lo + d`, which is `hi`, below 16. The sum never reaches 16, so it does not wrap either, and the claim holds for every pair. `decide` checks the same claim by listing every pair instead.
:::

:::not-proved
A check at 4 bits says nothing about 64 bits: the claim must be proved at the width the code runs. `bv_decide` covers every 64-bit pair, and trusts one compiled run of its checker per proof that reached the solver: {{fact 23-bits/demos/BvDecideFootprint axioms}} for the midpoint proof of {{lesson 23-03}}. `decide` and `decide +kernel` trust only the kernel and the library lemmas their lists name. None of the four says that the Lean definitions match the deployed service: `UInt64` in Lean is a model of the machine's words, and the code that ships is a different object.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/examples/DeciderTerritory.lean` and put the cursor at the start of the `decide +kernel` line in `hook_approves`, line {{fact 23-bits/examples/DeciderTerritory#t3 line}}. The Infoview shows the goal, a claim with no variables in it:

:::state 23-bits/examples/DeciderTerritory@t3 before

To change anything, work on a copy, not on the course file. Run `./prove my-proofs init` once if you have no `my-proofs/` folder, and copy the example to `my-proofs/DeciderTerritory.lean`. In the copy, delete ` +kernel` from that line and read the message: the same limit as in REASON. Put it back. Then add `#print axioms hook_approves` on the line before `end DeciderTerritory` and read the list.

Check this lesson's exercises from the repository root:

```sh
./prove check 23-05
```

Before you fill any GAP, the warm-up reports its starter state:

:::expected 23-bits/exercises/05-ex1-hand-it-to-the-kernel/KernelDecide

## PRACTICE

**Warm-up** (`23-05-ex1`, 5 minutes): the shipped check approves an empty account for a price and a fee of `2 ^ 63` each. Prove that approval with one tactic that lets the kernel compute.

**Core** (`23-05-ex2`, 8 minutes): three claims from a log-file index and a ring buffer, one tactic each. Pick the decider with the least trust that reaches each one.

**Stretch** (`23-05-ex3`, off the clock): state, and prove with the standard axioms only, that the bit trick of {{lesson 23-04}}, on bytes, is the floor average of every pair, in either order; then show with one pair that the safe midpoint has no such order-free property.

**Off the clock.** `23-05-st` gives four proofs of one 4-bit claim, named only by letters; read their footprints with `./prove axioms` and name the deciders. The Mixed item `23-mx` brings back the `.toNat` route on an 8-bit packet checksum, by induction over the payload. The review `23-review` is a teammate's specification for the log index's midpoint helper; find the wrong version it lets through before you read the proof. The AI item `23-ai1` is an assistant's proof that closes a goal and builds green; read its footprint before you believe its message.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-05, about the Core exercise (`23-05-ex2`). For the third prompt, say for each of the three proofs who ran the computation and what its footprint shows.

Compare your answers with "23-05 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-05-a
q: What does `decide +kernel` change compared with `decide`, and what does it not change?
a: Who computes: the kernel evaluates the decision once, instead of the elaborator first and the kernel after. It does not change the footprint or the trust: the axiom list is the same, and a free variable still stops it.
```

```card
id: 23-05-b
q: `native_decide` and `bv_decide` both add an axiom per proof. What does each axiom trust?
a: `native_decide`'s: the compiled code of your whole decision procedure, including any definition replaced at run time (`@[implemented_by]`, `@[extern]`). `bv_decide`'s: one compiled run of a single checker that is proved sound in Lean, on a certificate from a SAT solver that is not trusted.
```
