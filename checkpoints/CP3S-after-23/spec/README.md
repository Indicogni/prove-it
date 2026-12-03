---
id: CP3S-spec
tier: checkpoint
minutes: 60
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 3, Software, spec item: an API gateway

## Requirement

An API gateway, the service that receives every request first and passes it on, sits in front of a fleet of backend servers. For each request it looks up the backend that serves the request's route, and it reserves memory pages for the body before reading it from the network. You state what the lookup must do, and repair the page count, which miscounts huge bodies.

**Terms used here.** An *API* is the set of requests a program accepts from other programs; the *API gateway* passes each request on to one of the *backend* servers that do the work. A request's *route* names the service it asks for, here a number. Its *body* is the data it carries. A *page* is a fixed-size block of memory, here 4096 bytes. *Content-Length* is a header, a labelled line at the start of the request, that states the size of the body in bytes. The sender chooses it, so any value up to the largest `UInt64` can arrive.

**Part A.** The routing table is a list of `(route, backend)` pairs, newest first. The supplied `route r table` returns `some b`, the backend `b` of an entry for route `r`, or `none`. Write `spec f`, what any lookup `f` must do for every route and every table: it is **sound** (the answer is `none`, or the backend of an entry whose route is `r`) and **complete** (if the table has an entry for `r`, the answer is not `none`). Then prove `spec route`. The grader decides your statement on hidden pairs of a route and a table, for wrong versions of `route` written from real lookup bugs and made by small systematic changes, and it must be false for each. Say what a correct answer satisfies, not how to compute one.

**Part B.** Pages hold 4096 bytes. The shipped `pagesNaive` rounds `n / 4096` up by adding 4095 before it divides, at 64 bits, and a client chooses `n` through the `Content-Length` header of its request. Prove `pagesNaive_wraps`: some size gets fewer pages than its bytes need; give the size and let `decide` check it. Write `pages`, a page count at 64 bits, with no detour through `Nat`, and prove `pages_toNat`: read as a number, your count is the true count for every size.

This is a stage II item: the file supplies the code you read and every statement; you write `spec`, `pages` and the proofs, with lemmas of your own in `helpers`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Gateway.lean` | `Gateway` | `route` | `(r : Nat) : List (Nat × Nat) → Option Nat` (supplied) | read |
| `Gateway.lean` | `Gateway` | `spec` | `(f : Nat → List (Nat × Nat) → Option Nat) : Prop`, of the form `∀ q : Nat × List (Nat × Nat), …` | write the body (`s1`) |
| `Gateway.lean` | `Gateway` | `pagesNaive` | `(n : UInt64) : UInt64 := (n + 4095) / 4096` (supplied) | read |
| `Gateway.lean` | `Gateway` | `pages` | `(n : UInt64) : UInt64` | write the body (`s2`) |
| `Gateway.lean` | `Gateway` | `spec_ref` | `spec route` | prove (`g1`) |
| `Gateway.lean` | `Gateway` | `pagesNaive_wraps` | `∃ n : UInt64, (pagesNaive n).toNat * 4096 < n.toNat` | prove (`g2`) |
| `Gateway.lean` | `Gateway` | `pages_toNat` | `(n : UInt64) : (pages n).toNat = (n.toNat + 4095) / 4096` | prove (`g3`) |

**Hidden inputs.** One input of the mutation check is a pair `q : Nat × List (Nat × Nat)`: `q.1` is the route, `q.2` the table, and `e.1` and `e.2` are the route and the backend of an entry `e`. The statement must be decidable on a concrete pair (lesson 10-02). A quantifier over the entries is decidable when it is bounded by the table, `∀ e ∈ q.2, …` or `∃ e ∈ q.2, …`; a quantifier over the lookup's answer, such as `∀ b, f q.1 q.2 = some b → …`, is decidable too, because there is one answer to try. `∃ b : Nat, (q.1, b) ∈ q.2` ranges over every number and is not.

**Vocabulary.** `spec` and `pages` share one list: `∀`, `∃`, `∈`, `=`, `≠`, `∧`, `∨`, `¬`, `→`, `↔`, `none`, `some`, pairs and their projections `.1` and `.2`, `if … then … else`, numerals, the comparisons `<` and `≤`, and arithmetic. Nothing else: `spec` may not name `route` or any other definition, and `pages` may not use `.toNat` or any other way into `Nat`. Order and arithmetic are allowed in `spec`, but a statement of this item does not need them.

**Axioms and tactics.** The standard list (`propext`, `Quot.sound`, `Classical.choice`), and the tactics and library names the Software path has introduced by this checkpoint; a name from a later lesson is refused, and the message names the lesson that introduces it. Membership in `e :: rest` is lesson 09-02's `List.mem_cons`; the `.toNat` route is lessons 23-01 and 23-04's. `grind` is refused in this item: after `unfold pages` it closes `pages_toNat` without showing where your guard is used. `bv_decide` cannot read `.toNat`, and its proofs carry an axiom outside the standard list (lesson 23-03).

## What the grader checks

The checkpoint check (`./prove check --checkpoint 3S`, or `./prove check CP3S-spec` for this item alone) grades `Gateway.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_ref`, `pagesNaive_wraps` and `pages_toNat` are locked, and `route` and `pagesNaive` stay unchanged. Your regions are the GAPs and the `helpers` region.
- No `sorry` remains, and every proof stays within the standard axioms.
- Mutation: your `spec` is proved for `route` by you, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed. A statement Lean cannot decide on a concrete pair is reported as such, and no wrong version is tried against it.
- Vocabulary: your `spec` and your `pages` use only the list above, and `spec` does not name `route`.
- Hidden checks evaluate your `pages` on sizes from 0 to the largest `UInt64`, with `#guard`.
- Every tactic is within the CP3-S policy, `grind` is refused, and `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code.

What a pass does not cover: the grader checks the value your `pages` computes, not how it computes it. A repair that lets `n + 4095` wrap and then corrects the result passes too; a repair whose every step stays below `2 ^ 64` (`^` is read "to the power") is the one this item asks for, so check that yourself. `pages_toNat` is about Lean's `UInt64`, a model of the gateway's 64-bit arithmetic. It says nothing about the gateway's real code in another language, about whether the reservation of that many pages succeeds, or about a body longer than its `Content-Length` header says. `spec_ref` is about the supplied `route`, not about how the table is kept up to date, and your statement is tested only against the wrong versions the course tried.

The paper item for the checkpoint is `../paper/README.md`. If this item fails, read which check the report names; most name a lesson to revisit. Retake on the twin (`twin/`) after at least a day.

Before you start, the check reports `Gateway.lean` "in its starter state".

Done when: the checkpoint check prints "goal met: pass" for `Gateway.lean`.

:::deeper
**Which backend wins.** Soundness and completeness say that an answer is a backend listed for the route, and that a listed route gets an answer. A table with two entries for route 7, `[(7, 70), (7, 71)]`, may then be answered with 70 or with 71: both meet the spec, and the supplied `route` returns 70, the newest. A lookup that returns the oldest entry passes your statement too, and the grader's wrong versions do not include one.

That gap is not academic. When two components read the same duplicated header and one takes the first copy while the other takes the last, they disagree about the request: a proxy and a backend that pick different `Content-Length` headers is the HTTP request smuggling family of attacks. A third property that pins the newest entry would need to say "no entry before the chosen one has route `r`", which is a statement about positions in the list. Try writing it with what lesson 22-04 used for the binary search, `xs[i]` and indices, and then ask whether it is still decidable on a concrete table.
:::
