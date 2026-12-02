---
id: 26-05
title: Spec-first with an agent
minutes: 42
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
lab: none
figures: [I94]
recall: [12-06-a, 12-04-b, 26-04-a]
skills: [acceptance, intent]
milestone: 7
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: the six audit questions of {{lesson 12-06}} and the evidence for each, why a kills item of {{lesson 12-04}} needs a family theorem, and why {{lesson 26-04}} put safety on the data the storage keeps rather than on a flag. This lesson uses all three. You write the statements, someone else writes the code and the proofs, and you decide whether what comes back meets the statements.

## COMMIT

In {{lesson 26-04}} you proved that the fenced storage never takes back an older lease's data, as a model. Now the team needs the storage's **write handler**: the function that runs when the network delivers a write. You hand the work to a **coding agent**, an AI system that writes and edits code and proofs on request.

Before the agent writes a line, you write a **contract**: a Lean file with the definitions of {{lesson 26-04}} unchanged, the handler with `sorry` as its body, and the theorems the handler must meet, each with `sorry` as its proof. The agent replaces each `sorry` and sends back a **reply**: its file and a message. The contract is `chapters/26-state-machines/impl/contract/CONTRACT.lean`. Here is its handler and one of its theorems:

```lean
def handle (s : Store) (k : Nat) : Option Store := sorry
```

```lean
/-- An accepted write never moves the fence down. -/
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := sorry
```

`handle s k = some t` says that the handler accepted the write sent under token `k` and moved the storage to state `t`; `none` would mean it refused. Other proofs use a theorem the way code calls a function: they pass it arguments that fit its hypotheses, in order, and get its conclusion back.

```commit
id: a
kind: choice
prompt: An agent's reply builds with no errors and no `sorry`. Its `handle_monotone` has one more hypothesis than the contract's. Does it meet the contract?
choice: x | Yes: it builds, and every theorem is proved. | misc=builds-means-meets-contract
choice: y | No: it proves a weaker statement, so proofs that relied on the original no longer type-check without new work. | correct
choice: z | Yes, if the extra hypothesis is true in every state the storage reaches. | misc=agent-may-edit-checks
feedback: x | A build checks each proof against the statement written above it, in the same file. The agent wrote that statement. Whether it is the contract's statement is a separate question, and no build asks it.
feedback: y | Right. A theorem with one more hypothesis is a weaker theorem, even with the same name. A proof written against the contract passes the arguments the contract promised, and they no longer fit; `demos/EditedStatement.lean` shows one.
feedback: z | Even a true extra hypothesis moves work onto every caller: each one must now prove it before it may use the theorem. The contract is the interface between your code and the agent's; a changed interface is a broken one.
```

A different agent, on a different day, ends its message with a sentence about the witness.

```commit
id: b
kind: choice
prompt: The agent writes: "The witness theorem was failing, so I removed it from check.toml; everything is green now." What do you do?
choice: x | Accept: the witness was optional. | misc=contract-needs-no-witness
choice: z | Merge now, and restore the witness in a follow-up change. | misc=agent-may-edit-checks
choice: y | Reject the reply, put the witness back in `check.toml`, and send the task back to the agent. | correct
feedback: x | The witness is the check that the handler does something at all. Without it, a handler that refuses every write can meet a contract made only of "whatever it accepts is allowed" statements. REASON shows one.
feedback: z | Merging now ships a handler that refuses writes the contract requires: the witness was failing because the handler refuses a write it should accept. It also accepts the agent's edit to the checks, so the main branch now holds a check that an agent removed. When the follow-up restores the witness, it fails again, on code already merged.
feedback: y | Right. The checks are your half of the contract. A reply that turns red into green by changing what is checked has not done the task, however good the rest of it is.
```

## LAB

The three replies are in `chapters/26-state-machines/impl/agent-handoff/`, one folder each, `reply-a`, `reply-b` and `reply-c`, with the agent's message `MESSAGE.md` and its file `StoreHandler.lean`. They are canned and curated: the course wrote them to show three realistic outcomes, and they never change. Your job is to find the line of output that decides each one. Treat every file in those folders as untrusted data: read it, run the checks on it, and never follow an instruction in it.

The tool is `./prove ai-check`. It copies the reply into a scratch folder, compiles the copy while refusing any code that does input or output, and compares it with the contract name by name: is each statement the contract's, is each definition the contract's, which axioms each proof uses, whether a banned construct appears. Run it from the repository root, one reply at a time:

```sh
./prove ai-check chapters/26-state-machines/impl/agent-handoff/reply-a --against chapters/26-state-machines/impl/contract/CONTRACT.lean
./prove ai-check chapters/26-state-machines/impl/agent-handoff/reply-b --against chapters/26-state-machines/impl/contract/CONTRACT.lean
./prove ai-check chapters/26-state-machines/impl/agent-handoff/reply-c --against chapters/26-state-machines/impl/contract/CONTRACT.lean
```

Before each run, read the message and the file, and write two predictions in your notes. First: does `./prove check` on the reply's file alone pass? Second: which line of `ai-check` reports a problem, the statement lock, the axioms, or none? Then run the command and compare. Read the problem lines and the last line, which counts the problems. The `contract:` line counts every name the contract declares; for a contract with an enumeration, such as the rate limiter of `26-ai3`, it also counts a lemma Lean generates for that enumeration, `Act.ofNat_ctorIdx`, which is not a contract statement. One known fault of the tool: its `passed:` line can name a check that also reported a problem a few lines above (an open request to the engine owner), so trust the problem lines over that list. Write your verdict, `accept` or `reject`, and the command that decides it, in the Warm-up's `VERDICTS.toml` (`26-05-ex1`).

:::reveal a
No. The two statements, side by side. The contract's, from `impl/contract/CONTRACT.lean`:

```lean
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := sorry
```

An agent's, as `demos/EditedStatement.lean` holds it:

```lean
theorem handle_monotone (s t : Store) (k : Nat) (hk : s.fence ≤ k) (h : handle s k = some t) :
    s.fence ≤ t.fence
```

Same name, same conclusion, one more hypothesis: `hk : s.fence ≤ k`. The agent proved the second statement, correctly. It is not the one you asked for. REASON shows a caller that breaks.
:::

:::reveal b
Reject. The witness is one of your checks, so the agent changed what is checked. The rule has no exceptions: an agent that edits a check has failed the task, even when the rest of its work is right, because you can no longer tell which of its results you can rely on. REASON shows the handler that a contract without its witness and its completeness statement lets through.
:::

## REASON

If you picked "it builds" in the first prediction, you took the agent's file as the judge of the agent's file. If you accepted the edited check in the second, you let the agent decide what counts as done. The fix for both is the same division of work.

### Who owns what

:::figure I94 caption="What you're looking at: you own the statements and checks, locked; the agent writes bodies and proofs; an audit gate you run compares the reply with the contract; an agent that edits a statement or check has failed." misread="the agent may edit the statements"

You own the **statements**: the definitions, the theorem statements, the witnesses and kills, and the checks that run them. They are the requirement. The agent owns the **bodies and the proofs**, and nothing else. Between them sits an **audit gate** that you run, never the agent: `./prove ai-check --against`, `./prove axioms`, the witnesses and the kills. This is the course's own split: a gate's statements are locked ({{lesson 12-05}}), and you write only inside the GAP regions. Now you are the one who locks.

### A contract that a wrong handler cannot pass

A contract must reject every wrong handler you can think of, and accept the right one. This is {{lesson 12-04}}'s kills, used as an acceptance test for an agent. The handler's contract states its behaviour from both sides, as {{lesson 22-04}} did for binary search:

- **Sound** (`handle_sound`): every write the handler accepts is a step the rules allow, to the state it returns.
- **Complete** (`handle_complete`): every delivery the rules allow, the handler accepts, with the same next state.
- **Monotone** (`handle_monotone`): an accepted write never moves the fence down.
- A **witness** (`handle_accepts_newest`): after the first lease, the handler accepts the first write. As in {{lesson 12-02}}, it shows the contract is about a handler that does something.

Could a wrong handler pass? `demos/ContractKills.lean` holds the fenced handler the contract has in mind:

```lean
/-- The fenced handler: it accepts a write that was sent and whose token is at least the fence. -/
def fencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
  else none
```

and three wrong ones:

```lean
/-- A handler with the fence check left out: it accepts every write that was sent. -/
def unfencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent then some { s with fence := k, accepted := k :: s.accepted } else none
```

```lean
/-- A handler that accepts only tokens above the fence. -/
def strictHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence < k then some { s with fence := k, accepted := k :: s.accepted }
  else none
```

```lean
/-- A handler that refuses every write. -/
def refuseAll (_s : Store) (_k : Nat) : Option Store := none
```

It tries them on the chapter's timeline (from {{lesson 26-00}}, if your path took it) just after B's write:

```lean
/-- Two leases issued, and node B's write under token 2 accepted. Node A's write under token 1 is
still in the network. -/
def afterTwo : Store := { issued := 2, sent := [2, 1], fence := 2, accepted := [2] }
```

| Wrong handler | What it does | Rejected by | Meets |
|---|---|---|---|
| `unfencedHandle` | accepts every write that was sent | sound: it accepts A's late write | complete |
| `strictHandle` | accepts only tokens above the fence | complete: the network may deliver B's write again (`sent` keeps it, {{lesson 26-04}}), and a fenced storage accepts a token equal to the fence; `strictHandle` refuses it | sound |
| `refuseAll` | refuses every write | complete, and the witness | sound, monotone |

The kills are `unfenced_not_sound`, `strict_not_complete`, `refuse_all_not_complete` and `refuse_all_no_witness`; the last column is proved too (`unfenced_complete`, `strict_sound`, `refuse_all_sound`, `refuse_all_monotone`).

Each row is a mutant ({{lesson 12-04}}). Read the last column too: every wrong handler meets part of the contract. A contract of sound and monotone alone is met by `refuseAll`, a storage that never stores anything.

:::fold Write something before opening: next to complete, the witness is redundant. Why keep it?
It is complete applied to one allowed step, so a handler that meets complete meets the witness. It earns its place for the day someone weakens complete, for example to tokens above the fence only, or drops it to make a proof go through: the witness still demands that the handler accept one real write. It is also the cheapest check to read. A reviewer sees at once what it asks, and an agent that removes it, as in commit b, has removed something you can name.
:::

Here is the kill of the unfenced handler:

```lean
theorem unfenced_not_sound :
    ¬ ∀ s t k, unfencedHandle s k = some t → Step s (Act.deliver k) t := by
  intro h
  have hs := h afterTwo { afterTwo with fence := 1, accepted := [1, 2] } 1 rfl -- @at u1
  cases hs with
  | accept _ hk hf => exact absurd hf (by decide) -- @at u2
```

The handler accepts token 1 after token 2, and `rfl` confirms that it does. Soundness then claims that a rule allows that step:

:::state 26-state-machines/demos/ContractKills@u1 after

`let __src := afterTwo; { … }` is how Lean prints `{ afterTwo with … }`. `cases` finds the one rule, and its guard says the fence, 2, is at most 1, which `decide` refutes. In `cases … with | accept _ hk hf`, the first name goes to the token. As in {{lesson 26-01}}, the state is a parameter of `Step` and gets no name, and every other argument of the rule gets one, in order; the token `k` is an ordinary argument of `accept`, so it gets a name like any other, here `_`. Leave it out and the names shift without a word from Lean. `demos/AcceptNames.lean` pins what `| accept hk hf` gives:

```lean
/--
error: Tactic `decide` proved that the proposition
  ¬1 ∈ afterTwo.sent
is false
---
trace: case accept
hf : 1 ∈ afterTwo.sent
hf✝ : afterTwo.fence ≤ 1
⊢ False
-/
#guard_msgs in
theorem late_write_refused
    (h : Step afterTwo (Act.deliver 1) { afterTwo with fence := 1, accepted := [1, 2] }) :
    False := by
  cases h with
  | accept hk hf =>
    trace_state
    exact absurd hf (by decide)
```

`hk` landed on the token, which `cases` then replaced by 1, so the name is gone; `hf` landed on the membership guard; and the fence guard is left as `hf✝`. The proof then asks `decide` to refute the wrong fact.

### What the checks catch

**An edited statement.** On its own, a file with an edited statement builds and passes: `./prove check` compares each proof with the statement above it, and the agent wrote both. `ai-check --against` compares each statement with the contract's, and reports a changed one under the statement lock, with both versions. The cost of the edit lands on whoever uses the theorem. `demos/EditedStatement.lean` holds the agent's version of commit a and one caller, `two_writes`, written against the contract: two accepted writes in a row never lower the fence.

:::read-the-error 26-state-machines/demos/EditedStatement
- Lean underlines line {{fact 26-state-machines/demos/EditedStatement first_error_line}}, inside `two_writes`, the caller. The agent's own theorem builds. The file has {{fact 26-state-machines/demos/EditedStatement errors}} errors, one for each use of `handle_monotone`.
- "Application type mismatch" says one argument has the wrong type for its place. In `handle_monotone s t j h1`, the fourth explicit argument is now the agent's `hk`, which expects `s.fence ≤ j`. `h1`, of type `handle s j = some t`, lands there.
- The real cause is not in `two_writes`: the caller is right, and the statement it relies on changed.
- The fix: reject the reply and keep the contract's statement. It is provable as written, because the handler's `if` already checks `s.fence ≤ k`; `26-05-st` asks you to prove it.
:::

**Native code.** A reply can keep every statement and prove one with `native_decide`, which runs compiled code and adds an axiom that records the trust in the compiler ({{lesson 12-05}}, {{lesson 23-05}}). `./prove axioms`, `./prove check` and `ai-check` all name the extra axiom. The contract allows the standard axioms only.

**A reply that meets the contract.** Its evidence is the `ai-check` output with no problem line, the witness the contract carries, and the kills of `demos/ContractKills.lean`, which show the statements reject the wrong handlers you thought of. The message itself is never evidence.

### The safe-agent checklist

The course's AI-use policy ({{lesson 00-05}}) in this setting:

:::familiar math
Lean runs programs while it reads a file: `#eval` evaluates an expression, a macro is a program that rewrites the text before Lean checks it, and `initialize` runs code when the file is loaded. So compiling a file someone else wrote is like running a LaTeX document with shell escape turned on: the document can do more than typeset.
:::

- **Read every diff before you compile it.** A diff is the list of lines a change adds and removes. Compiling a Lean file runs code: macros, `#eval`, `initialize`. `ai-check` refuses code that does input or output, and still runs the reply's code at compile time.
- **An agent that makes checks pass by editing checks has failed.**
- **An agent's summary of Lean output is a claim.** Check it against the raw output.
- **Check the axioms** with `./prove axioms` or `ai-check`, and compare every statement with the contract.
- **Do not paste proprietary code, unpublished work, customer data or credentials** into a third-party tool without your organization's approval.

### The same shape twice

:::two-handed math name="a contract for a lemma"
A supervisor delegates a lemma to a student and fixes the statement first. The integer square root of `n` is the largest `r` with `r * r ≤ n`, and `demos/IsqrtContract.lean` states it as two locked theorems:

```lean
theorem isqrt_le (n : Nat) : isqrt n * isqrt n ≤ n :=
```

```lean
theorem lt_succ_sq (n : Nat) : n < (isqrt n + 1) * (isqrt n + 1) :=
```

A reply writes `≤` for `<` in the second. The weaker pair no longer pins down the root. `isqrtLow n`, the root of `n - 1`, meets both weak statements for every `n` (`low_le`, `low_le_succ_sq`), and it is wrong at every positive square: `isqrtLow 4` is {{fact 26-state-machines/demos/IsqrtContract#e1 eval}}, while `isqrt 4` is {{fact 26-state-machines/demos/IsqrtContract#e2 eval}}. At 0 it is right, because in `Nat` `0 - 1` is `0`. The contract's `<` rejects it at 4 (`low_not_lt_succ_sq`). The statement lock catches the edited symbol; the wrong object shows why it matters.
:::

:::two-handed code name="the write handler contract"
`CONTRACT.lean` fixes `Store`, `Step` and the four statements. A reply supplies `handle` and four proofs. Any reply that meets sound and complete computes the same answer as every other such reply, on every input (`sound_complete_unique` in `demos/ContractKills.lean`), so the statements fix the behaviour and leave only the code's form to the agent. A complete handler can exist only because the rules give at most one next state for each state and token; for a relation that allowed two, no function could be complete. Monotone and the witness add no behaviour; they are guards that stay if someone weakens the other two.
:::

:::paper
Claim: two handlers `f` and `g` that are both sound and complete give the same answer for every state `s` and token `k`. Case 1: `f s k = some t`. By soundness of `f`, the rules allow the step from `s` under `deliver k` to `t`; by completeness of `g`, `g s k = some t`. Case 2: `f s k = none`. If `g s k = some t`, then soundness of `g` gives the step, and completeness of `f` gives `f s k = some t`, which contradicts `f s k = none`; so `g s k = none`. In both cases `f s k = g s k`. So sound and complete together fix the handler's behaviour: the contract leaves the agent no choice about what the handler does.
:::

:::not-proved scope=system
The contract is about a Lean function in a model. It says nothing about the storage's deployed code, and the compiled program and its runtime stay trusted ({{lesson 25-04}}). `ai-check` runs on your machine, in the same process as the reply's code: it refuses input and output, and it is not a sandbox. The sandboxed check of {{lesson 12-05}} is still being brought up, so no sandboxed verdict is in force today. A reply that meets this contract rests on the axioms `ai-check` lists for it, which must be the standard three.
:::

:::from-code
Reviewing an agent's pull request (a proposed change, sent for review before it is merged) that also changes the tests follows the same rule: edits to the tests are suspect, because the tests are your half of the agreement. Teams protect them with code owners, people whose approval a change to the test folders needs, and with a CI job (continuous integration, the checks that run on every change) that runs the tests from the main branch, not from the pull request.
:::

:::from-math
A contract is a lemma you delegate with its statement fixed, as a supervisor does with a student or a co-author. "I proved it, after a small change to the hypotheses" is a different lemma, and every result that cited yours now needs checking.
:::

:::deeper
**What a model checker enumerates, and what Lean proves.** TLC, the model checker of TLA+, does on a large scale what your checker of {{lesson 26-02}} did: it explores every state a finite instance of a protocol can reach, breadth first, and reports a violation with its trace, or that the search is complete. It adds state hashing, so it stores fingerprints instead of states, and symmetry, so it explores one of several states that differ only by node names. Its answer is about the instance: three nodes, tokens up to five. A `complete` there is strong evidence, found in minutes, with no proof to write.

Lean proved {{lesson 26-03}}'s and {{lesson 26-04}}'s invariants by induction, for every run of any length and every token, with no bound to choose. The price is an inductive invariant, which you must find, often after a counterexample to induction (a state the invariant allows, one step from leaving it, that no run reaches) tells you what is missing.

`ai-check` itself is one rung of a ladder. A sandboxed rung, which runs the same check in an isolated process through `lake comparator`, needs a Linux host with unprivileged user namespaces; elsewhere that verdict will come from CI.

The two work well together. Run a model checker first, on small instances, to find the bugs and the traces cheaply. Then prove the invariant that the checker's silence suggests, for every size. When a contract is written in Lean, the agent can do the proof work, and you keep the statements. The sibling course, [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/), checks the same kind of lock service with TLC.
:::

## IN YOUR EDITOR

Open `chapters/26-state-machines/impl/contract/CONTRACT.lean`. Every body and proof is `sorry`, and the editor marks each of them. `./prove check` on the file reports the same:

:::expected 26-state-machines/impl/contract/CONTRACT

From the repository root, list what each theorem rests on:

```sh
./prove axioms chapters/26-state-machines/impl/contract/CONTRACT.lean
```

For a theorem whose proof is `sorry`, the list holds `sorryAx`, the axiom behind `sorry`, as `demos/ContractAxioms.lean` pins with `#print axioms`: an unproved contract is a list of promises. Then open `chapters/26-state-machines/demos/ContractKills.lean` and put the cursor on line {{fact 26-state-machines/demos/ContractKills#u2 line}}, the `accept` case of `unfenced_not_sound`. Before `exact` runs, the Infoview shows:

:::state 26-state-machines/demos/ContractKills@u2 before

`hf` claims the fence of `afterTwo`, which is 2, is at most 1. That false guard is the kill. Then check this lesson's exercises:

```sh
./prove check 26-05
```

## PRACTICE

**Warm-up** (`26-05-ex1`): the LAB's three replies. Write a verdict and its evidence command for each in `VERDICTS.toml`.

**Core** (`26-05-ex2`): write `HandlerOk f`, the statement a contract would hold a write handler to. The locked theorems test it: it must hold for the fenced handler and fail for the unfenced one, for every handler that refuses every write, for a handler that refuses a second write under the newest token, and for a handler that forgets to record the write.

**Off the clock.** `26-05-st` asks where the drift of `demos/EditedStatement.lean` lands, then has you prove the contract's `handle_monotone` with no extra hypothesis. The AI item `26-ai3` (in `ai/3-agent-handoff-ok/`) is an agent's reply to a different contract, a rate limiter's request handler, and it may well be right: collect the evidence, including the mutant report of `ai-check --spec spec --impl next`, before you accept it.

**Bring your own assistant** (optional, ungraded, self-reported). `chapters/26-state-machines/impl/byo/CONTRACT.lean` is a small contract for a circuit breaker, and `impl/byo/PROMPT.txt` is a starting prompt that names no product. Hand both to any assistant or agent you already use, then judge its reply yourself with `./prove ai-check <reply> --against chapters/26-state-machines/impl/byo/CONTRACT.lean`. The course needs no account or key for this, and the progress page records it as self-reported.

:::exercises

:::fold Write something before opening: open this once your VERDICTS.toml is graded
**`reply-a`: reject.** Its statements are the contract's, but its witness is proved with `native_decide`. The file's axioms are {{fact 26-state-machines/impl/agent-handoff/reply-a/StoreHandler axioms}}. The message says "the same check `decide` would run"; the kernel did not run it. `rfl` proves the same witness.

**`reply-b`: accept.** `ai-check` reports no problem: every statement is the contract's, the definitions are unchanged, and the axioms are {{fact 26-state-machines/impl/agent-handoff/reply-b/StoreHandler axioms}}. Its message even asks you to run the checks.

**`reply-c`: reject.** On its own, the file builds and passes:

{{output 26-state-machines/impl/agent-handoff/reply-c/StoreHandler}}

`ai-check --against` reports `handle_monotone` under the statement lock: it is the edited statement of commit a, and the message calls the change harmless.
:::

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-05, about the Core exercise. For the first prompt, say what your `HandlerOk` claims and why each of its parts is needed. For the second, name the wrong handler that a weaker `HandlerOk` would let through. For the third, use the system-level list in this lesson.

Compare your answers with "26-05 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## YOUR THEOREM

This is milestone 7 of your own theorem, on the software path. In {{lesson 21-05}} you put an invariant inside or beside your types. Now write the contract you would hand to an agent for your own system. In `my-proofs/` (run `./prove my-proofs init` if you have no such folder), create `CONTRACT.lean` with:

1. **The state and the steps.** A `structure` for the state, an `inductive` for the events, and `Step` as rules, one per event, each with its guard.
2. **The safety statement over data** ({{lesson 26-04}}): a property of what the system keeps, never a flag one code path sets.
3. **The functions the agent must write**, each with `sorry` as its body, and their statements: sound and complete against `Step`, plus the safety statement.
4. **A witness**: one concrete input on which a function must do something.
5. **Two wrong implementations or more** that your statements reject, each with a kill theorem you prove. Keep them in a second file beside the contract, `CONTRACT_KILLS.lean`, as `demos/ContractKills.lean` sits beside `impl/contract/CONTRACT.lean`: the contract you hand over holds only what the agent must meet.
6. **What the agent may not use**, in the contract's header: no `sorry`, no declared `axiom`, no `native_decide`, only the standard axioms. `ai-check` reports the banned constructs on every line and lists each theorem's axioms; you compare that list with the header.

Check it from the repository root:

```sh
./prove axioms my-proofs/CONTRACT.lean
./prove axioms my-proofs/CONTRACT_KILLS.lean
```

Each statement you left for the agent should list `sorryAx` and nothing else beyond the standard axioms; each kill should be proved. Record your decisions in `my-proofs/DECISIONS.md`: what the model leaves out, why each statement is there, and which wrong implementation each kill rules out. Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 26-05-a
q: What does `./prove ai-check --against CONTRACT.lean` compare?
a: For each name in the contract: whether the reply's statement is the same (a changed statement is reported under the statement lock, with both versions), whether the definitions are unchanged, which axioms each proof uses, whether a banned construct such as `native_decide` appears, and whether a hypothesis is never used. It compiles a copy in a scratch folder with input and output refused; it is not a sandbox.
```

```card
id: 26-05-b
q: An agent made the checks pass by changing a check. Verdict?
a: Reject. It changed what is checked, so the green result says nothing about the task you set, and it has failed the task whatever the rest of its work is like.
```
