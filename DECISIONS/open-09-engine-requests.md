<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 Engine requests from chapter 09: proof terms inside definition bodies, and six message kinds

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking: the chapter works around both, as described under each request. Recorded 2026-12-01 by the chapter 09 lead.

## 1. A `decreasing_by` GAP fails the definition-body check (check 8)

**Evidence.** Spike item `09-03-ex1` on a scratch copy (`.prove-out/scratch/09-lead/course`). The supplied definition has its termination proof in a GAP:

```lean
def log2 (n : Nat) : Nat :=
  if n < 2 then 0 else 1 + log2 (n / 2)
termination_by n
decreasing_by
  -- >>> GAP g1 (warm-up): show the argument shrinks.
  omega
  -- <<< GAP g1
```

`./prove --root <scratch> check 09-03-ex1 --reference` prints:

```text
definition-bodies: `EuclidSpike.log2` is not the definition the exercise supplied: its body changed. The locked statements use it, so it must stay exactly as given; restore it from the original file (line 9, EuclidSpike.log2)
```

Cause, from `#print` with `set_option pp.proofs true` on the pin: with `sorry` in `decreasing_by` (the challenge) the proof is inlined, `… 1 + a (n / 2) (id sorry)`; with a real proof (the solution) it is abstracted into an auxiliary theorem, `… 1 + a (n / 2) (Q.log2._proof_1 n h)`. Check 8 compares auxiliary theorems by type, but here the two bodies differ in a proof argument, so the honest answer fails. Listing `log2` in `learner_defs` is no way out: the vocabulary check (11) then refuses `dite`, `PSigma` and `WellFounded.Nat.fix`.

**What the chapter does now.** No GAP sits inside a `decreasing_by`. The decrease is a locked lemma of its own, above the definition, and the supplied `decreasing_by` applies it in one line:

```lean
theorem half_lt (n : Nat) (h : ¬n < 2) : n / 2 < n := by
  sorry -- GAP   (the learner's region)

def log2 (n : Nat) : Nat :=
  if n < 2 then 0 else 1 + log2 (n / 2)
termination_by n
decreasing_by exact half_lt n (by assumption)
```

The challenge and the solution then have the same body (both call `half_lt`), the `sorry` reaches every theorem about `log2` through `half_lt`, and the spike passes ("goal met: pass … definitions unchanged … tactics within the 09-03 policy"). The lemma's statement is the goal Lean prints for the `decreasing_by` (`demos/EuclidMeasure.lean` shows both), which is also the lesson's point.

**Request.** In check 8, compare definition values up to proof terms: treat any subterm whose type is a proposition as equal to any other proof of the same proposition (proof irrelevance), as check 8 already does for auxiliary theorems reached only through proofs. Comparator would still see the difference; record that limit beside the existing note on `_proof_1`.

## 2. Message kinds chapter 09 quotes that `generated/lean-kinds.json` lacks

Each message below is pinned under `#guard_msgs` in a chapter 09 demo, so the prose can quote the fence verbatim. None of them can be the `expect` of a demo or exercise (`error <kind>`), because no kind matches its first line, so none can feed `:::read-the-error`. The chapter's `:::read-the-error` blocks use kinds that exist (`termination-failed`, `type-mismatch`, `omega-failed`, `parse-error`).

| Proposed kind | Text prefix on the pin | Demo |
|---|---|---|
| `termination-unproved` | `failed to prove termination, possible solutions:` (a `termination_by` whose decrease Lean cannot prove) | `demos/EuclidMeasure.lean` |
| `decide-stuck` | ``Tactic `decide` failed to reduce`` (a definition by well-founded recursion) | `demos/WfIrreducible.lean` |
| `unfold-failed` | ``Tactic `unfold` failed to unfold`` (a `partial` definition) | `demos/PartialOpaque.lean` |
| `not-monotone` | `Could not prove '` … `' to be monotone in its recursive calls` (`partial_fixpoint`) | `demos/FixpointEquations.lean` |
| `index-unproved` | `failed to prove index is valid, possible solutions:` | `demos/ArrayIndex.lean` |
| `partial-uninhabited` | `failed to compile 'partial' definition` | `demos/PartialLoop.lean` |

**Request.** Probes for these six in `tools/registry/core/Kinds.lean`. When they land, 09-03 may add a `:::read-the-error` on `termination-unproved` (Euclid with `termination_by b` and nothing else) and the review may switch to a wrong-measure flaw.

## 3. Note: `#[…][i]!` out of range prints its panic as a message in the worker

`#eval #[10, 20, 30][5]!` under plain `lake env lean` prints `0` and writes "Error: index out of bounds" to standard error. In the worker the panic text arrives as a message, so a `#guard_msgs` that pins only `info: 0` fails there. `demos/ArrayIndex.lean` therefore leaves that `#eval` unpinned with an anchor; its fact `09-recursion-and-specs/demos/ArrayIndex#bang5` has `eval` = "Error: index out of bounds\n0". No request: recorded so that nobody pins it.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** Check 8 compares a definition's value up to its proofs (proof irrelevance): each subterm that is a proof is replaced by one placeholder in both files (`Grade.eraseProofs`). A `decreasing_by` GAP proved by `omega` now passes (selftest row 237, a planted `log2`).
- **§2:** **Resolved.** Kinds `termination-unproved`, `decide-stuck`, `unfold-failed`, `not-monotone`, `index-unproved` and `partial-uninhabited` are in `generated/lean-kinds.json`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
