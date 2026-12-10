---
id: 42-05
title: Working at community scale
minutes: 39
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: blueprint-viewer
lab_model: 42-05-event-log
figures: [I4255, I113, I4251, I4252]
recall: [42-03-a, 11-06-b, 12-05-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. What a public theorem exports to the files that import it ({{lesson 42-03}}): today a teammate cites a node whose proof is still `sorry`. What goes into a minimal working example ({{lesson 11-06}}): today you build one out of a project, not out of a single file. The rungs of the trust ladder ({{lesson 12-05}}): today they become the jobs of a CI pipeline.

## COMMIT

So far in this chapter, one person wrote the library and its clients. Large formalizations are written by many people at once, who prove different lemmas of one development on different days, ask strangers for help, and merge each other's changes. This lesson is about the habits that make that work, and about what Lean does when one of the pieces is still missing.

```commit
id: a
kind: choice
prompt: A teammate's lemma `log_bound` still ends in `sorry`. You prove `main_bound` with a proof that cites `log_bound` and has no `sorry` of its own. What does Lean do with `main_bound`?
choice: y | It refuses `main_bound`: a proof may not cite a lemma that is still `sorry`. | misc=sorry-blocks-use
choice: x | It accepts `main_bound`, warns on `log_bound` only, and records the gap in `main_bound`'s axioms. | correct
choice: z | It accepts `main_bound` with no warning, and `main_bound` counts as proved. | misc=plan-is-proof
feedback: y | Lean never refuses a citation because the cited proof is unfinished. `sorry` is a proof of anything, recorded as the axiom `sorryAx`; your proof type-checks against `log_bound`'s statement, which is all a citation needs. That is what lets a team work on many lemmas at once.
feedback: x | Right. The reveal shows Lean's own output: one warning, where `sorry` is written, and `sorryAx` in the axioms of everything that reaches it.
feedback: z | Accepted, yes; proved, no. `main_bound` rests on `log_bound`, and `log_bound` rests on `sorryAx`, the axiom behind every `sorry`. The warning marks where the hole is; the axiom list marks everything standing on it.
```

{{lesson 11-06}} built a minimal working example from a single stuck proof. Now the proof is deep inside your team's project.

```commit
id: b
kind: choice
prompt: A proof in your team's project fails at `omega`, and you want help from people who have never seen the project. Which question is most likely to get a useful answer?
choice: w | A short file that keeps `import MyProject` and the failing proof, with the full message and the Lean version. | misc=more-context-helps
choice: x | The whole failing file and its imports, the message, and the Lean and Mathlib versions. | misc=more-context-helps
choice: y | A short file with no imports that fails with the same message, the message in full, and the Lean version. | correct
choice: z | A short file with no imports that fails, and the message in your own words with the Lean version. | misc=paraphrase-is-enough
feedback: w | Nobody but your team has `MyProject`, so a helper cannot run the file. Copy the definitions the failing step needs into the file instead of importing them.
feedback: x | A helper can run it, if they fetch the same imports, but then has to find the failing step among everything that does not matter.
feedback: y | Right. A helper can paste it into an empty file, see the same message, and answer in minutes. REASON builds one from the chapter's hook.
feedback: z | Close, but the message is the evidence and a summary is your guess about it. A paraphrase such as "omega cannot handle the subtraction" would be wrong here: `omega` handles truncated subtraction, and the real issue is a term it treats as an unknown number. The message says so; the paraphrase hides it.
```

## LAB

:::lab blueprint-viewer model=42-05-event-log caption="What you're looking at: one development about quota event logs as a graph, one stage at a time. Each node is a definition or a theorem; a theorem is proved, sorry, or blocked by a sorry it uses."
Step from the first stage to the last. Before each step, predict which theorem will still say sorry, and which blocked node turns proved. Choose a blocked node to see the sorry it waits for.
:::

The development is about the quota library's event log: a `List Event` of charges and resets, applied in order by `replay`. Its main theorem says that, however long the log, what remains afterwards is at most the limit. The lab shows three files of the same development, `examples/EventLogPlan.lean`, `examples/EventLogLeaves.lean` and `examples/EventLog.lean`. Print each one's graph from the repository root:

```sh
./prove deps chapters/42-proof-engineering/examples/EventLogPlan.lean
./prove deps chapters/42-proof-engineering/examples/EventLogLeaves.lean
./prove deps chapters/42-proof-engineering/examples/EventLog.lean
```

Each line names a declaration, its status, and the declarations its statement or proof mentions. Two counts describe each stage. The lab's header counts the theorems with `sorry` written in them, one warning each: {{fact 42-proof-engineering/examples/EventLogPlan warnings}}, {{fact 42-proof-engineering/examples/EventLogLeaves warnings}} and {{fact 42-proof-engineering/examples/EventLog warnings}}. The engine also counts the theorems that depend on a `sorry`, written or reached: {{fact 42-proof-engineering/examples/EventLogPlan sorries}}, {{fact 42-proof-engineering/examples/EventLogLeaves sorries}} and {{fact 42-proof-engineering/examples/EventLog sorries}}. At the second stage the two counts differ. Which theorem is in the second count and not the first, and why?

:::reveal a
Lean accepts `main_bound`. `demos/SorryDownstream.lean` is the commitment, with Lean's answer pinned under `#guard_msgs`:

```lean
/-- info: 'SorryDownstream.main_bound' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms main_bound
```

The file builds, with one warning, at the line where `sorry` is written:

{{output 42-proof-engineering/demos/SorryDownstream}}

Both theorems depend on a `sorry`; only one is warned about. A theorem like `main_bound`, with no `sorry` of its own and `sorryAx` in its axioms, is **blocked**. The second stage of the lab has one: its main theorem, counted by the engine and not by the header.
:::

:::reveal b
The dozen-line file. It is a **minimal working example** ({{lesson 11-06}}): the smallest file that fails the same way as yours and runs on its own. Building one from a project takes a few more decisions than building one from a single proof: which definitions to copy, which lemmas to delete, and which to keep as statements. REASON makes one from the chapter's hook, and the Warm-up asks you for another.
:::

## REASON

If you picked "it refuses `main_bound`", you expected `sorry` to stop work downstream. It does the opposite: a missing proof never blocks a citation, which is what lets many people work on one proof. If you picked "`main_bound` counts as proved", you read the warning as the list of what is unfinished. The axiom list is that list.

### Large formalizations are team software

A formalization with hundreds of lemmas has the problems of any large software project: who works on what, and what is done. Large Lean projects answer with a **blueprint**: a graph of the development, written before most proofs exist.

- A **node** is one definition or one theorem, with a name and a Lean statement.
- An **edge** from one node to another says that the first one's statement or proof uses the second.
- A **leaf** is a theorem whose proof uses no other theorem of the blueprint.
- Each theorem has a **status**: **proved** (nothing it uses, directly or through other nodes, has a `sorry`), **sorry** (`sorry` is written in its own proof), or **blocked** (no `sorry` of its own, but `sorryAx` reaches its axiom list through a node it uses).

The way of working is **skeleton first**. State every lemma with `sorry` as its proof. The file builds, which is already a check: every statement is well typed. Then write the main theorem's proof from the statements. This step also draws the graph: `./prove deps` draws an edge only where a statement or proof writes another declaration's name, and a `sorry` proof writes none, so at the first stage the theorems point at definitions, never at each other. The edges between theorems appear as proofs cite them. Read the planned edges from your blueprint table, and which nodes are proved from the graph (`./prove deps` or the lab); pick a `sorry` node whose planned uses are all proved, leaves first. The statements never move, so a teammate's finished proof never breaks yours. While any node below is open, `sorryAx` travels upward along the edges, as `demos/SorryDownstream.lean` showed.

:::lean src=chapters/42-proof-engineering/demos/SorryDownstream.lean
A citation of an unfinished lemma builds; `sorryAx` enters the axioms of every declaration that reaches it, and only the `sorry` itself is warned about.
:::

:::figure I4255 caption="What you're looking at: the lab's development at its second stage. Two leaves proved, one node sorry, and the main theorem, with its final proof, blocked until that node is proved." misread="a blocked node needs work of its own"

:::two-handed code name="the event-log blueprint"
The lab's development has four theorems. Two are leaves: `limit_apply` (no single event changes the limit) and `remaining_le_limit` (what remains is at most the limit, for any quota). One is in the middle: `limit_replay` (no log changes the limit), which uses `limit_apply`. The two `limit` lemmas are those of the code Core in {{lesson 42-01}}; here they are nodes. The main theorem uses the other two:

```lean
/-- Main: after any log, what remains is at most the limit. Uses the other two. -/
theorem remaining_replay_le (es : List Event) (q : Quota) :
    remaining (replay es q) ≤ q.limit := by
  have h1 := remaining_le_limit (replay es q) -- @at e7
  rw [limit_replay] at h1 -- @at e8
  exact h1 -- @at e9
```

At the second stage this exact proof is already in the file, while `limit_replay` is still `sorry`. Writing it early checked that the statements below it are strong enough: had `limit_replay` been stated too weakly, the `rw` would have failed then, when fixing a statement costs one line, not a finished proof.
:::

:::two-handed math name="the bound blueprint"
Claim: the `n`-th triangular number lies between half the square and the square, `n * n ≤ 2 * tri n` and `tri n ≤ n * n`. The leaf is Gauss's formula doubled, `two_mul_tri : 2 * tri n = n * (n + 1)`. The square bound `tri_le : tri n ≤ n * n` uses it. The main theorem `tri_between` uses both, so the graph is a diamond, not a chain: a lemma used twice is proved once. At the second stage `tri_le` is `sorry`, and the main theorem, whose proof is already final, is blocked:
:::

:::deps 42-05-tri-bound stage=2

:::fold Write something before opening: at the second stage of the bound blueprint, two teammates want to help. One offers to prove `tri_between`, the other `tri_le`. Which offer helps?
`tri_le`. `tri_between` already has its final proof: it is blocked, not open, and turns proved by itself when the node below it is proved. Only a `sorry` node needs work, and only one whose uses are proved can be finished today. In a large project this is what the blueprint's page shows a newcomer: the nodes that are ready to prove.
:::

Two public projects show the scale. The polynomial Freiman–Ruzsa conjecture (PFR), from additive combinatorics, was formalized by a team of contributors led by Terence Tao, working from a blueprint ([project page](https://teorth.github.io/pfr/)). Tao's [tour of its blueprint](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/), dated 18 November 2023, says the project had been launched less than a week before; in a comment on that post dated 5 December 2023 he recorded that "the entire dependency graph is now green". Its blueprint page colors each node by its progress, as the lab does. A **magma** is a set with one binary operation and no laws assumed. The Equational Theories Project took the 4,694 equational laws of magmas that use the operation at most four times and settled, for each ordered pair of laws, whether the first implies the second in every magma, with a generating set of the answers checked in Lean and the rest derived from it by programs outside Lean ([project page](https://teorth.github.io/equational_theories/); [final report](https://arxiv.org/abs/2512.07087)). In his account of 9 December 2025 ([post](https://terrytao.wordpress.com/2025/12/09/the-equational-theories-project-advancing-collaborative-mathematical-research-at-scale/)), Tao writes: "Interestingly, modern AI tools did not play a major role in this project", adding that it was largely completed in 2024, before the most recent models. {{lesson 45-05}} returns to that project.

:::from-math
The mathematics branch drew a larger blueprint by hand, for the theorem that a group of prime order is cyclic. It follows below.
:::

:::figure I113 caption="What you're looking at: the mathematics branch's blueprint for a group of prime order being cyclic. It draws its cards as the lab does: proved solid, sorry dotted, blocked in the accent colour." misread="a node with no `sorry` is finished mathematics"

### How Lean, Std and packages take contributions

Each project writes down how it takes changes, and the rules differ more than you might guess.

:::fold Write something before opening: you found a wrong docstring in Lean's core library, and a missing lemma in a small package listed on Reservoir. Where does each change go, and can you open a pull request for it?
Each project writes down how it takes changes; read that first. As of {{date build}}:

- **Lean itself** (the compiler, the kernel and the core library). Its [contribution guide](https://github.com/leanprover/lean4/blob/master/CONTRIBUTING.md) says that only the Lean FRO team and a small set of regular contributors may open pull requests, and that pull requests from anyone else are closed automatically. Everyone else opens an issue: a bug report, or a feature proposal as an issue titled `RFC:`. A pull request needs passing CI before maintainers look at it.
- **Std**, the standard library, ships with Lean: its source sits beside `Init` in the toolchain, so a change to Std is a change to the Lean repository, under the same guide.
- **Reservoir**, Lean's package registry, does not take submissions. Its [inclusion criteria](https://reservoir.lean-lang.org/inclusion-criteria) say it indexes public GitHub repositories automatically, about daily, when they have a `lake-manifest.json` at the root, a license that GitHub detects and that is OSI-approved, and at least two stars. A change to a package goes to that package's own repository and its own rules; Reservoir only lists it.

Mathlib has its own review process, which {{lesson 46-02}} covers on the math lens.
:::

### Asking for help at scale

Where to ask, as of {{date build}}: the Lean community's chat runs on Zulip, organized in channels and topics. Its [Meet us page](https://leanprover-community.github.io/meet.html) asks newcomers to start a new topic in the *new members* channel and to put longer code between lines of three backquotes. Paste the minimal file, the message in full and the Lean version.

The recipe of {{lesson 11-06}} still holds. A project adds one problem: the failing step sits under imports, other files and many lemmas. Shrink it in this order, checking after each step that the message is unchanged:

1. **Keep the exact error,** in full. It is the evidence; a summary is a guess about it.
2. **Inline only what the step needs:** copy each definition the failing goal mentions into one new file. Do not import your project; nobody else has it.
3. **Delete or `sorry` the rest.** Delete what the step does not use. A lemma it uses stays as its statement with `sorry` as the proof: the helper needs the statement, not your proof.
4. **No imports beyond `Init`**, which every Lean file has without asking. A question about Mathlib imports `Mathlib` instead.
5. **Check it on its own,** in an empty file and at live.lean-lang.org, and say which Lean you used: the playground runs its current one, the course {{version lean}}.

Here is the hook's failure from `demos/BrittleOnV2.lean`, shrunk. The tactic steps before the failing one are replaced by the goal they left, read in the Infoview, as in {{lesson 11-06}}. The two library lemmas go: the failing step, `omega`, reads only the goal and its hypotheses, so it uses neither.

```lean
structure Quota where
  used : Nat
  limit : Nat

def remaining (q : Quota) : Nat := q.limit - q.used

def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge (a + b) q) + a + b := by
  trace_state -- @at m1
  omega -- @at m2
```

That is `demos/HookMwe.lean` without its header. `trace_state` prints the goal as text, ready to paste ({{lesson 11-06}}).

:::figure I4251 caption="What you're looking at: the parts of the hook's file around the failing omega step, each marked keep, cut, or replaced by the goal it left; then the dozen-line result, checked on its own." misread="a minimal example must contain every line the original proof used"

:::read-the-error 42-proof-engineering/demos/HookMwe
- Lean underlines the `omega` line, line {{fact 42-proof-engineering/demos/HookMwe first_error_line}}. In `demos/BrittleOnV2.lean` the same message sits on line {{fact 42-proof-engineering/demos/BrittleOnV2 first_error_line}}, below a library and a `simp` step.
- "A possible counterexample may satisfy the constraints": `omega` treated each term listed after `where` as an unknown number, and found values that break the goal.
- The real cause is the unknown `remaining (charge (a + b) q)`: `omega` cannot see that it equals `remaining q - (a + b)`. Both messages name it, so the small file asks the same question as the big one.
- The fix, once someone answers: give `omega` that fact, as `simp only [charge_charge, remaining_charge]` does in {{lesson 42-01}}.
:::

Try it in your browser, where the course's grader is not involved: {{live 42-proof-engineering/demos/HookMwe}}

:::fold Write something before opening: the minimal file drops `charge_charge` and `remaining_charge`. When would you have to keep a lemma, with `sorry` as its proof?
When the failing step uses it. Had the stuck proof been `simp only [charge_charge]` followed by `omega`, and had the question been "why does this `simp only` leave this goal?", the lemma would be part of the question: keep its statement, replace its proof by `sorry`, and the file still runs. What decides is what the failing step reads, not what the original file contained.
:::

### CI for a Lean project

**Continuous integration** (CI) runs checks on every proposed change, on a clean machine, before it is merged. For a Lean project the checks follow the trust ladder of {{lesson 12-05}}:

- **`lake build`, with warnings shown.** Errors fail it; a `sorry` or a deprecated name only warns, so the job should show warnings, or fail on them.
- **`lake test` and `lake lint`** run the test driver and the lint driver that the lakefile configures (a test driver can be a file of `#guard` checks); see `lake test --help` and the [reference manual](https://lean-lang.org/doc/reference/4.36.0/).
- **An axiom allow-list:** a step that runs `#print axioms` (or `./prove axioms`) on the main theorems and fails on anything you did not allow. `sorryAx` is the usual catch.
- **`lake check`** ({{lesson 41-05}}) builds the project, exports it and replays it through the kernel inside a sandbox; any axiom outside the standard ones fails it. The sandbox runs only on a Linux machine that allows it (`./prove doctor` says whether yours does). Never pass its flag that turns the sandbox off.
- **The release-candidate job** ({{lesson 42-04}}), in a separate lane: on a schedule, not on each pull request, the same build against the next Lean, so that you read its deprecations before you upgrade. It never blocks a merge.

The course runs such a pipeline on itself (`.github/workflows/proofs.yml`): it builds the engine, fails on its warnings, then checks every item and solution with `./prove`.

:::figure I4252 caption="What you're looking at: the checks a pull request runs, each with what it catches; the release-candidate job in a separate, scheduled lane; and the one thing none of them checks." misread="a green pipeline means the theorems are the right ones"

:::paper
The bound blueprint on paper. **Node A**: for every `n`, `2 · T(n) = n(n + 1)`; uses nothing; by induction on `n`. **Node B**: `T(n) ≤ n²`; uses A: A gives `2 · T(n) = n² + n ≤ 2n²`, because `n ≤ n²` for every natural number `n`. **Node C**: `n² ≤ 2 · T(n)` and `T(n) ≤ n²`; uses A and B: A gives `2 · T(n) = n² + n ≥ n²`, and B is the second half. At the second stage A is proved, B open and C blocked; once B is proved, C needs no new work.
:::

:::not-proved
A green CI over a blueprint says that every node checks against its statement, from {{fact 42-proof-engineering/examples/EventLog axioms}} for the event-log development, with no `sorryAx` anywhere. It does not say that the statements are the right ones: that `remaining_replay_le` is the property the quota service needs, or that the blueprint's main theorem matches the paper's ({{lesson 12-01}}). A minimal working example proves nothing at all: it reproduces a failure.
:::

:::from-code
A blueprint is a build graph with a status per target and a ticket per open target. "Blocked" is a target whose own recipe is fine while a dependency is not built. Lean, unlike most build tools, finishes the build anyway and records the gap in the axiom list of every declaration downstream. The CONTRIBUTING rules above are a project's pull request policy, read as you would read any other project's.
:::

:::from-math
A blueprint is how a long paper is planned, with each citation written down as an edge and each lemma typed before anyone proves it. Large projects keep a LaTeX blueprint beside the Lean files, with the dependencies recorded by hand, and generate the colored graph from both. For a question about Mathlib, the community's [page on minimal working examples](https://leanprover-community.github.io/mwe.html) accepts a plain `import Mathlib`.
:::

:::deeper
**Planned edges and real edges.** Projects that want the planned graph before the proofs exist write the planned edges by hand, as LaTeX blueprints do, and the hand-written graph can drift from the Lean files. The axiom list needs no plan: it is computed from the proof terms, so it is always right about what is proved.
:::

## IN YOUR EDITOR

Open `chapters/42-proof-engineering/examples/EventLogLeaves.lean` and put the cursor on the `sorry` of `limit_replay` (line {{fact 42-proof-engineering/examples/EventLogLeaves#l1 line}}). The Infoview shows the node that is ready to prove next, with every hypothesis its statement promised:

:::state 42-proof-engineering/examples/EventLogLeaves@l1 before

Prove it there (the code Core of {{lesson 42-01}} has the same lemma), then run `./prove deps` on the file again: `limit_replay` turns proved, and so does the main theorem, whose proof you did not touch. Undo your edit. Then check this lesson's items from the repository root:

```sh
./prove check 42-05
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 42-proof-engineering/exercises/05-ex1-make-it-minimal/MakeItMinimal

## PRACTICE

These exercises give you a blank page: you write the statements of the helper lemmas yourself. Each README names the blueprint's nodes and says in words what each one claims.

**Warm-up** (`42-05-ex1`, about 5 minutes): a proof near the end of a longer file fails at `omega`. Write a minimal working example of that failure in a nearly empty file. The check passes when your file fails the same way; whether it is minimal is yours to judge, with the rubric in the hints.

**Core, code** (`42-05-ex2`, about 8 minutes): a log never pushes `used` past the limit, as long as its total cost fits. State the blueprint's two lemmas with `sorry`, prove the main theorem from them so that the graph has its edges, look at it with `./prove deps`, then prove the lemmas, leaf first.

**Core, math** (`42-05-ex2m`, about 8 minutes): if `n % 3 ≠ 1`, then 3 divides the `n`-th triangular number. The same skill on a three-node blueprint.

Do either Core variant; both count.

**Read the proof state** (`42-05-st`, off the clock): a stuck `omega` under a long list of hypotheses. Before asking anyone, decide which hypotheses the step needs, then prove the claim.

**Mixed** (`42-mx`, off the clock): the length-indexed vectors of {{lesson 40-01}}, in a library that renames one lemma and untags another between two versions; your file must pass against both.

:::exercises

## EXPLAIN IT

Open `chapters/42-proof-engineering/NOTES.md` (run `./prove notes 42` first if it does not exist yet) and answer the three prompts under 42-05, about the Core exercise you did (`42-05-ex2` or `42-05-ex2m`). For the second prompt, name a node whose statement, if weakened, would make the main theorem's proof fail, and say at which line. For the third, use the box "What this proof does not establish" in REASON.

Compare your answers with "42-05 check your explanation" in `chapters/42-proof-engineering/HINTS.md`.

## CARDS

```card
id: 42-05-a
q: What does a `sorry` in one blueprint node do to the nodes that use it?
a: They still build, without a warning of their own, and `sorryAx` appears in their axioms: they are blocked. The final check must show no `sorryAx` anywhere.
```

```card
id: 42-05-b
q: A proof fails deep inside a large project. What goes into the question you post?
a: A minimal working example: the exact error, only the definitions the failing step needs inlined, lemmas it uses kept as statements with `sorry`, no imports beyond `Init`, checked on its own and on live.lean-lang.org, with the Lean version.
```
