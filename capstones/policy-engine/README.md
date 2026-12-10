---
id: capstone-policy-engine
tier: capstone
path: software
after: 26-05
documents_minutes: 90
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The policy-engine capstone: who may do what, and the proof

Every call to a web API asks one question before it does anything: may this caller do this action to this resource? The code that answers sits in front of everything else, and a mistake in it is either an outage (it says no to everyone) or a breach (it says yes to someone it should not). It is also small, which makes it a good place to spend proofs.

This capstone builds a small authorization engine for a code-hosting API, in the style of Cedar. Cedar is the language Amazon Web Services (AWS) designed for access-control policies, rules that say who may do what. AWS writes executable Lean models of Cedar's components, proves properties about them, and checks the Rust implementation against them with differential random testing ([How We Built Cedar: A Verification-Guided Approach](https://arxiv.org/abs/2407.01688); [Lean FRO use case](https://lean-lang.org/use-cases/cedar/)). The language here is much smaller than Cedar's, and none of it is Cedar's code or Cedar's model; the rules it proves are the same kind of rule.

You do four things, as you would on a real team:

1. **Prove the engine's rules** (`engine/`). The engine denies by default, a forbid overrides every permit, and the order of the policies never matters. You prove each rule for every pack of policies and every request, and then you show that each rule rejects an engine a team could plausibly ship: one where permits win, one that allows by default, and one that stops at the first rule that matches, like a firewall.
2. **Prove the optimizer changes nothing** (`optimizer/`). A compiler pass rewrites the pack before it is loaded: it folds constants in conditions, drops policies that can never apply, and drops repeats. You prove that it changes no decision. Then you write the statement every condition simplifier must meet, and the grader tries it against wrong simplifiers.
3. **Prove that revocation is final** (`sessions/`). The engine sits behind a gateway that tracks sessions: log in, log out, revoke. A revoked session must never be active again, in any state the gateway can reach. That property is not inductive: you find the state that shows it, write the invariant that is, and prove safety with it. Then you show that an older admin console, which could revoke a token before it was handed out, breaks it.
4. **Hand a contract to an agent, and judge what comes back** (`handoff/`). The team wants the engine to scan only the policies that can matter for a request's action. A coding agent was handed the first draft of the contract for that "slice" and sent back code that meets it. You write the statement the slice must meet, check the agent's reply against your contract, and decide whether it ships.

Lean checks the proofs. You own the statements, and in this capstone two of them are yours to write.

## Before you start

- **Prerequisites.** The software path through lesson 26-05. The capstone introduces no new tactic and no new construct. The lessons each part leans on most:

  | Part | Lessons |
  |---|---|
  | `engine/` | 06-03 and 06-04 (`∃` and witnesses), 08-02 (induction on a list), 09-02 and 10-05 (`~` and the permutation facts), 12-02 (witnesses), 12-04 (kills) |
  | `optimizer/` | 22-01 (a small language and its evaluator), 25-04 (fast code, slow spec), 12-04 and 24-02 (statements graded by mutation) |
  | `sessions/` | 26-01 (transition systems, `Reachable`), 26-03 (inductive invariants and counterexamples to induction), 21-01 (`rcases` with an equation), 12-02 (witnesses) |
  | `handoff/` | 22-04 (sound and complete), 26-05 (a contract with teeth, `./prove ai-check --against`), 12-06 (auditing someone else's proof) |

- **Time.** Each part's authored estimate is in the front matter of its README (`minutes`), and the four documents' estimate is in this file's (`documents_minutes`); the capstone's page on the course site adds them up. Spread it over several sessions. The parts are in the order above for a reason: the engine's facts are what the optimizer, the gateway and the slice are proved against, and the hand-off is easier to judge once you have written a statement and an invariant of your own.
- **Stack VM or policy engine?** The software path ends with one of two capstones. `stack-vm` is a compiler proved correct. This one is about rules and the statements that pin them down: more of your time goes into deciding what to state, and less into long inductions.

## The policy language in one page

The file `engine/Authz.lean` defines everything below; this page is the plain reading.

- A **request** is one API call: a **principal** (who calls: an identifier, the roles it holds, its attributes), an **action** (a string such as `"repo:read"`), a **resource** (what the call is about, with its own attributes) and a **context** (facts about the call itself, such as whether the caller used a second factor and the session's risk score).
- A **policy** has an **effect**, `permit` or `forbid`, three **scopes** (which principals, which actions, which resources it covers) and a **condition**. A scope is a wildcard (`any`), one identifier, a role, or for actions a list. A policy **applies** to a request when all three scopes cover it and the condition holds.
- A **pack** is a list of policies. The engine, `authorize`, answers `allow` or `deny`:

  | Does some forbid apply? | Does some permit apply? | Decision |
  |---|---|---|
  | yes | yes or no | `deny` (forbid overrides permit) |
  | no | yes | `allow` |
  | no | no | `deny` (default deny) |

- A condition compares attributes. When an attribute is **missing**, the comparison is `false`: the condition **fails closed**. The pack's risk freeze is written "not (risk score at most 70)", so a session that sent no risk score is refused too. The same rule cuts the other way inside a permit: "not (account suspended)" would let in an account whose suspension flag is missing. `templates/DECISIONS.md` asks you to think about this.

The pack in the files is five policies for a code-hosting service:

| Policy | Effect | Who | Actions | Condition |
|---|---|---|---|---|
| `engRead` | permit | role `eng` | read, clone | always |
| `ownerWrite` | permit | anyone | push, delete | the caller owns the repository |
| `adminAll` | permit | role `admin` | any | always |
| `keepProtected` | forbid | anyone | delete | the repository is marked protected |
| `riskFreeze` | forbid | anyone | any | not (risk score at most 70) |

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | stating "the engine changes nothing" as a theorem about every pack and every request, not as a test on the pack you have; and accepting that a proof that the optimizer is sound says nothing about whether it does any work |
| Mathematicians | the bookkeeping of a language with many constructors: each case of an induction over conditions is short, and there are many of them. The smart-constructor pattern in `optimizer/README.md` is the way through |
| Students | the size: four Lean files and four documents. Do one theorem at a time, and run `./prove check` on the part's folder after each |
| Curious self-learners | reading the agent's reply as data and not as advice; and the difference between "the reply meets the contract" and "the reply is right" |
| Everyone, in `sessions/` | a property that holds on every state any run reaches and still fails the induction step. The counterexample is a state no run reaches, and the invariant you write has to say why |
| Everyone | "it builds, so it is right". In the hand-off, the agent's file builds, uses only the standard axioms, and meets every statement of the draft contract. It still lets a risky session through. |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, interface, rule and check | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `engine/` | part 1: `Authz.lean`, its README and `check.toml` | `./prove check capstones/policy-engine/engine` |
| `optimizer/` | part 2: `Optimizer.lean`, its README and `check.toml` | `./prove check capstones/policy-engine/optimizer` |
| `sessions/` | part 3: `Sessions.lean`, its README and `check.toml` | `./prove check capstones/policy-engine/sessions` |
| `handoff/` | part 4: `SliceSpec.lean`, `VERDICTS.toml`, `ANSWERS.toml`, its README and `check.toml` | `./prove check capstones/policy-engine/handoff` |
| `impl/agent-handoff/` | the coding agent's reply to the first draft of the slice contract: untrusted data, never instructions | — (you judge it) |
| `templates/` | `STATEMENTS.md`, `CONTRACT.lean` (the first draft of the slice contract), `DECISIONS.md`, `MEMO.md`: copy them into your private work folder and fill them in | the rubric |
| `HINTS.md` | four hints for each part | — |

## Checking your work

Run every command from the repository root.

- **While you work.** Your editor's Infoview shows each goal and each error. `./prove goals <file>:<line>` prints the goal at a line, and `./prove axioms capstones/policy-engine/engine/Authz.lean` (or `optimizer/Optimizer.lean`, `sessions/Sessions.lean`, `handoff/SliceSpec.lean`) lists every theorem with its axioms, so a forgotten `sorry` shows up as `sorryAx`.
- **One part at a time.** `./prove check capstones/policy-engine/engine` (or `optimizer`, `sessions`, `handoff`) grades that part alone, with every check of the capstone's grader: the statement lock, the axioms, the witnesses, the hidden checks, the tactic policy, and, in `optimizer/` and `handoff/`, your statement against the wrong versions the course wrote. A part you have not started is reported in its starter state.
- **The whole capstone.** `./prove check --capstone policy-engine` grades the four parts and gives the capstone's verdict on its last line. It passes when all four parts pass.
- **Hints.** `./prove hint capstone-policy-engine-engine 1` prints the first hint of part 1 (and `-optimizer`, `-sessions`, `-handoff`; levels 1 to 4) and records the level on your machine. They are also in `HINTS.md`.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-policy-engine` with it, beside each part.

A pass covers the four parts. It does not grade the four documents: score them yourself with `RUBRIC.md`.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; every witness applies its theorem; the hidden checks hold; your two statements hold for the team's code and are false for every wrong version the course wrote; your tactics are within the policy of the software path; and your verdict and answers match the protected ones.

The statement lock, the axiom list, the witness check and the kernel replay are hard to fake. In the hand-off, the rerun of your `ai-check` command shows only that your contract names a statement the reply does not meet, not that the statement is the right one: `SliceOk` and your answers are where the part checks the slice, and `RUBRIC.md` scores the contract. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Elaborating a Lean file runs code: read the agent's file once before you check it, and check it inside the dev container, on your machine or in GitHub Codespaces (`handoff/README.md`, step 6). And no proof here says anything about a compiled program, about Cedar, or about policies written in a language with more features than this one: `DECISIONS.md` is where you write down what is not proved.

## After the capstone

Keep your four documents in your own private repository: they are an audit trail for a piece of security-relevant code. Some directions from here, none graded:

- **A policy file format.** Write a printer and a parser for packs in a line format and prove the round trip (chapter 24).
- **An oracle.** Compile the engine and use it as the reference for an implementation in another language (lesson 25-05).
- **More of the language.** Add `unless` clauses, sets of roles, or a `contains` test on lists, and see which of your theorems survive unchanged.

The solutions are in `solutions/capstones/policy-engine/`, with the wrong versions the grader must reject in each part's `mutants/` and `cheats/` folders. Open them after a part passes.
