<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 25 · Refinement: fast code, simple model

A recap of each lesson in plain words, for revisiting. It is not the lesson: each section points back to its lesson for the full argument and the exercises.

## 25-01 · Abstraction functions and the commuting square

**The idea.** A program often keeps its data in a form chosen for speed: a log of writes, a ring of slots, a list of samples. Users are promised something simpler, the **model**: a definition short enough to read in one look. The **abstraction function**, written `view` in this chapter, maps each state of the implementation to the model state it stands for. It goes one way, from implementation to model, and it is usually many-to-one: two different logs can produce the same reads. For each operation, the **commuting square** says that running the implementation's operation, then viewing, gives the same model state as viewing, then running the model's operation, for every state and every argument. When every square holds, **the implementation refines the model**, and an induction on the list of operations (`view_run`) turns the squares into a statement about every sequence: every trace of the implementation, seen through the abstraction function, is a trace of the model.

**For programmers.** Tests sample the square at a few points; a theorem covers all of them. One failing point refutes a square, and no number of passing points proves one.

**For mathematicians.** The square says that `view` commutes with the operations: `view ∘ put = put' ∘ view`. `view` identifies the representations that produce the same model state.

**Worked example** (not an exercise). A set of user IDs is kept as a list that may hold duplicates; `add x` puts `x` at the front without checking. The model is a membership test, a function from IDs to `Bool`, and `view l` answers "does `x` occur in `l`?". The square for `add` says that `view (add x l)` answers yes at `x` and agrees with `view l` everywhere else, which is the model's insert. It holds for every list, duplicates included; the lists `[3, 3]` and `[3]` stand for the same set.

**The real mistakes.**

- Trusting passing tests. In `demos/DeleteResurrects.lean`, a `delete` that removes the newest entry passes three tests, and `decide` refutes its square at one store (`generated/out/25-refinement/demos/DeleteResurrects.txt`):

```text
error: Tactic `decide` proved that the proposition
  (((LogStore.empty.put "a" "1").put "a" "2").delete "a").view "a" =
    ((LogStore.empty.put "a" "1").put "a" "2").view.delete "a" "a"
is false
```

  The older write of `"a"` comes back. The fix is a tombstone, `⟨k, none⟩`, written at the front.
- Inducting on the operations without generalizing the store. After one step the rest runs from `s.apply op`, and an induction hypothesis about `s` alone cannot be used there (`demos/ViewRunStuck.lean`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  (s.run ops).view
in the target expression
  ((s.apply op).run ops).view = (s.view.apply op).run ops
```

- Expecting every square to need induction. When an operation touches only the front of the log and the reading starts there, both sides compute to the same function and `rfl` closes the square.

**Read more.** C. A. R. Hoare, "Proof of correctness of data representations", Acta Informatica, 1972. M. Abadi and L. Lamport, "The existence of refinement mappings", Theoretical Computer Science, 1991. "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/). <!-- lint-allow: number reason=publication years -->

## 25-02 · Ring buffer refines `List`

**The idea.** A **ring buffer** is a bounded queue in a fixed array: `head` is the slot of the oldest item, `size` the number of items, and indices wrap from the last slot to the first. It needs no specification of its own. Its **model** is the list queue (`Model.push` appends when there is room, `Model.pop` takes the front), and the **abstraction function** `view` reads the items at offsets `0` to `size - 1` from `head`, oldest first. Slots and wrap-around live only in `view` and in the **representation invariant** `Inv` (`head < cap` and `size ≤ cap`). The squares `view_push` and `view_pop` are proved for buffers that satisfy `Inv`; `new_inv`, `push_inv` and `pop_inv` show that a new buffer starts inside it and that both operations keep it. Abstraction function plus invariant is Hoare's method for data representations. Figure I88 draws the buffer above its list.

**For programmers.** `wrapAdd cap i n` replaces `(i + n) % cap` with one comparison and one subtraction. It equals the remainder only when `i < cap` and `n ≤ cap`; the invariant is what keeps every call there. The theorems are about values: `Array.set!` copies a shared array, so nothing here says "zero allocation".

**For mathematicians.** The slots are ℤ/capℤ, `wrapAdd` is addition of representatives reduced once, and `wrapAdd_inj` is cancellation restricted to representatives. `wrapAdd_eq_mod` is the miniature square: fast code equals the remainder under a precondition.

**Worked example** (`examples/RingBuffer.lean`, the run `wrapped`, checked by `#guard`). A buffer of capacity 4 takes pushes of 1, 2 and 3, gives up 1 to a pop, then takes 4 and 5. The pop moved `head` to slot 1 and left the old value in slot 0; the last push wraps around and writes slot 0. `view` reads offsets 0 to 3 from slot 1 and returns `[2, 3, 4, 5]`, the list that a list queue holds after the same steps. One more push leaves the view unchanged, because a full buffer refuses it, as `Model.push` does. The square for `pop` rests on one fact about slots, `wrapAdd_succ`: the item at offset `t` after the pop sat at offset `t + 1` before it.

**The real mistakes.**

- Expecting `omega` to prove a bound on `% cap` with a variable `cap` (`demos/ModOpaque.lean`). It treats the remainder as an unknown and prints values that are not a real counterexample:

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

  The statement is true (`demos/ModSlotLemma.lean` proves it with `Nat.mod_lt`); work with `wrapAdd` and `split`, or name the lemma.
- Expecting the fast function to agree with `%` everywhere. `wrapAdd 8 6 13` is not the remainder of 19 by 8 (`demos/WrapAddMod.lean`).
- Proving the square for every `RingBuf` value. It is false on junk values such as `head` past the end; prove it under `Inv`, and prove that the operations keep `Inv`.

**Read more.** C. A. R. Hoare, "Proof of correctness of data representations", Acta Informatica, 1972. "Arrays" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/). <!-- lint-allow: number reason=publication year, not a count -->

## 25-03 · Stuttering steps

**The idea.** Some steps of an implementation have no counterpart in the model. A write log only grows, so the store **compacts** it now and then: it rewrites the log and keeps only the newest entry for each key, the one every read stops at. Clients never asked for that step, and the model, a function from keys to values, has no operation for it. A **stuttering step** is a step of the implementation that the abstraction function maps to no change: its square has the identity on the model side, `s.compact.view = s.view`. It is still a theorem to prove, because a wrong compaction breaks it. With stuttering steps allowed, refinement says: every run of the implementation, seen through the abstraction function, is a run of the model in which some states repeat. In Lean that is `view_exec`: running client operations and compactions in any order, then viewing, gives the model's run of the client operations alone.

**For programmers.** Background work (compaction, rebalancing, cache refills, garbage collection) is where this shape appears. "Internal" does not mean "harmless": nobody watches it, and it rewrites everything a read depends on.

**For mathematicians.** Two traces that differ only by repeated states are stuttering equivalent. Cancelling a step up next to a step down in a walk is a stuttering step for the walk's end point, as reducing a word is for the group element it names.

**Worked example** (not an exercise). A shopping cart is kept as a list of "add item" and "remove item" events; the model is the multiset of items. Merging an "add" with a later "remove" of the same item into nothing is a stuttering step: the event list gets shorter and the multiset is unchanged. The theorem to prove is that merging any such pair leaves the multiset alone.

**The real mistakes.**

- Inducting on the log without generalizing the accumulator. `compactLog` recurses with a longer `seen` in the branch that keeps an entry, so an induction hypothesis about the original `seen` does not fit there (`demos/CompactStuck.lean`):

```text
error: Type mismatch
  ih
has type
  replay (compactLog seen rest) k = replay rest k
but is expected to have type
  replay (compactLog (e.key :: seen) rest) k = replay rest k
```

  The fix is `induction log generalizing seen`, with the hypothesis `k ∉ seen` carried along.
- Keeping the wrong entry. A compaction that walks the log oldest first keeps one entry per key and never grows the log, yet an overwritten value comes back (`demos/CompactEffects.lean`). Only the square catches it.
- Dropping delete markers too early. A tombstone hides every older write to its key; removing it before the older entries are gone brings the old value back. Deduplicating first and dropping markers after is safe (the Stretch, `25-03-ex3`).
- Stating only the square. `view_compact` holds for a "compaction" that does nothing; that the log does not grow is a statement about the implementation alone, `compactLog_length`.

**Read more.** M. Abadi and L. Lamport, "The existence of refinement mappings", Theoretical Computer Science, 1991. L. Lamport, *Specifying Systems* (Addison-Wesley, 2002), the sections on stuttering and implementation. "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/). <!-- lint-allow: number reason=publication year -->

## 25-04 · Fast code, slow spec

**The idea.** Every definition in Lean has two readers. The kernel reads it when it checks a proof: `decide`, `rfl` and every tactic proof are checked against the definition's equations. The compiler reads it when it builds the program that `#eval` and `lake exe` run. Without attributes, both read the same text, so a theorem about a function is about the code that runs, up to the compiler and the runtime themselves. Two attributes let the compiler read something else.

`@[implemented_by f]` on a definition tells the compiler to run `f` instead. Lean checks only that `f` has the same type. Nothing relates the two results, `#print axioms` shows nothing, and every theorem about the definition stays green while the program does something else. That missing link is the **trust gap** (figure I89). The attribute exists for code that cannot be an ordinary Lean definition, such as unsafe pointer tricks; calls into C use the sibling attribute `@[extern]`.

`@[csimp]` goes on a theorem `@f = @g` (read `@f` as "`f` with every argument explicit"). Once the kernel has checked it, code compiled after the theorem runs `g` wherever it calls `f`. The proof is the bridge, so you trust only the compiler and the runtime.

**For programmers.** This is the reference implementation and the optimised one, with the equivalence proved instead of tested. The library does it for its own lists: `List.length` and `List.map` are defined by plain recursion for proofs and run as tail-recursive loops through `@[csimp]` theorems. Review every `@[implemented_by]` in a diff as an unproved claim.

**For mathematicians.** A `@[csimp]` theorem is an equality of functions, proved once, that licenses replacing one closed form by another everywhere: the same move as using n² wherever the sum of the first n odd numbers appears, after proving the identity.

**Worked example: the odd-number sum.** `sumOdd n` adds 1 + 3 + … + (2n − 1) one term at a time; `sq n` is `n * n`. Induction proves `sumOdd n = n * n`: the step adds `2 * n + 1` to `n * n`, which is `(n + 1) * (n + 1)`. `funext` turns that into `@sumOdd = @sq`, and the tag `@[csimp]` lets compiled code compute `sumOdd 100000000` with one multiplication (`examples/OddSum.lean`). Proofs still read the slow definition.

**The real mistakes.**

- Trusting the attribute. `demos/ImplementedByGap.lean` proves `checksum [1, 2, 3] = 6` by `decide`, while `#eval checksum [1, 2, 3]` prints `3` (both pinned under `#guard_msgs`): the attached `checksumFast` drops the last byte. Ask the claim directly, and `decide` answers it at one input (`demos/FastDiffers.lean`):

```text
error: Tactic `decide` proved that the proposition
  checksumFast [1, 2, 3] = checksum [1, 2, 3]
is false
```

  "Proved … is false" is a verdict, not "unknown".
- Tagging the pointwise theorem. `attribute [csimp]` on `checksum bytes = checksumTR bytes` is refused, because the compiler replaces one name by another and needs `@checksum = @checksumTR`; `demos/CsimpChecksum.lean` pins the message. Prove the pointwise form, then `funext`.
- Fixing the accumulator. The loop's lemma must hold for every starting value: `induction bytes generalizing acc`. Without `generalizing`, the hypothesis is about the first value only and the `cons` case is stuck (lesson 08-04).

**What it does not establish.** A `@[csimp]` theorem proves two Lean functions equal. It says nothing about the compiler's translation, `@[extern]` code, `Float`, memory or time.

**Read more.** The documentation of both attributes in the Lean source at the course's version: [`implemented_by`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Compiler/ImplementedByAttr.lean) and [`csimp`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Compiler/CSimpAttr.lean); the library's own `@[csimp]` theorems in [`Init/Data/List/Basic.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Data/List/Basic.lean).

## 25-05 · Lean as an oracle

**The idea.** A spec, the model other code is proved against, is also a program: it runs, and it says what every reply should be. Used that way it is a **test oracle**, a program that gives the right answer so a test can compare another program's answer with it. Feeding the same inputs to the model and to an implementation and comparing the outputs is **differential testing**. The implementation can be in any language; here it is `Imp`, imperative Lean with an array and loops, standing in for code that nobody will prove. A generator turns a **seed** into a request sequence, so every failure can be replayed; a **shrinker** cuts a failing sequence down, one request at a time, while the replies still differ; the result is kept as a **regression test**.

A run is a sample. It says the implementation agrees with the model on the sequences tried, and nothing about any other sequence: 1000 sequences of 3 requests found no failure, and a check of every sequence of up to three requests over the same alphabet confirms that none can show the bug; it needs four. It also says nothing about whether the model is what users need, the **model gap**: a value with a space cannot even be sent in this protocol, and concurrency and crashes are not in the model at all.

**For programmers.** This is how a proof reaches code that will never be proved: the spec is the test suite's source of truth, and the proofs that other code refines it are what make that truth worth trusting.

**For mathematicians.** It is computing cases of a conjecture before proving it. Euler's polynomial n² + n + 41 is prime for n from 0 to 39 and not at 40.

**Worked example** (`examples/KvModel.lean`, checked by `#guard`). The model as a program: `parseReq` reads a line of the protocol (`put k v`, `del k`, `get k`, `compact`), `respond` answers a list of lines, starting from the empty store, and a line that does not parse gets the reply `error`. To `put a 1`, `PUT a 2`, `get  a` it answers `ok`, `error`, `found 1`: commands are lower case, so the second write never happens. To `put a hello world`, `get a` it answers `error`, `missing`: a value with a space cannot be sent at all, which is part of the model gap. `main` reads standard input and prints one reply per line; export the file as a project (lesson 09-06) to run it.

**The real mistakes.**

- Dropping tombstones before removing the writes they hide. On the shrunk sequence the regression test fails (`generated/out/25-refinement/demos/RegressionGuard.txt`):

```text
error: Expression
  Model.empty.replies shrunk == { log := #[] }.replies shrunk
did not evaluate to `true`
```

  The fix is the order of the work: keep the newest entry per key first, then drop tombstones.
- Proving claims about `Imp` with `decide`. In `demos/ImpDecideStuck.lean`, `decide` proves the model's replies and gets stuck on the implementation's; claims about `Imp` go through `#guard`, which runs compiled code.
- Reading a passing run as a proof: "a thousand sequences passed, so the service is verified". The run covers the sequences it sampled.

**Read more.** C. Disselkoen and others, "How We Built Cedar: A Verification-Guided Approach", FSE Companion 2024, on differential random testing against executable Lean models. C. A. R. Hoare, "Proof of correctness of data representations", Acta Informatica, 1972, for the model and abstraction function underneath. <!-- lint-allow: number reason=publication years, not counts -->

## The rest of the chapter

- **Stretch** (`25-03-ex3`): two compactions that also drop delete markers; one order is a stuttering step and the other is not.
- **Review** (`25-review`): a read cache in front of the write log, with one flaw hidden behind a `sorry`.
- **AI items**: `25-ai1`, a checksum swapped in with `@[implemented_by]`; `25-ai2`, a million passing cases called a verification.
- **Mixed** (`25-mx`): a sensor's run-length event log, its abstraction function and its invariant.
- **Gate 25**: a memo table in front of a shipping-rate service, whose abstraction function, invariant and statement you write. Its twin is a sorted list of user IDs standing for a set.

## Further reading

- C. A. R. Hoare, "Proof of correctness of data representations" (Acta Informatica, 1972), where the abstraction function and the representation invariant come from.
- Martín Abadi and Leslie Lamport, "The existence of refinement mappings" (Theoretical Computer Science, 1991), for stuttering steps, history and prophecy variables.
- Chapters 04 and 11 of the sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/), which check refinement with a model checker. <!-- lint-allow: number reason=publication years and chapter numbers, not counts -->
- The web version of this chapter: https://indicogni.com/learn/prove-it/25-refinement/
