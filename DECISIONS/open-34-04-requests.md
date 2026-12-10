<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34-04 Requests from lesson 34-04 (double counting)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open; §1 is blocking for chapter release with `open-34-02-requests.md` §1 (fixer round 1). Recorded 2026-12-02 by the 34-04 lesson builder.

## 1. The binders of `∑` are refused in learner regions (same request as open-34-02-requests §1)

### Evidence

The request is `DECISIONS/open-34-02-requests.md` §1; this section adds the 34-04 evidence and restore step only. On a scratch copy, with the reference of `34-04-ex2` changed so that the learner's `have` writes the sum over every vertex:

- `have hle : ∑ v, G.degree v ≤ ∑ _v : V, d := Finset.sum_le_sum (fun v _ => h v)` → `./prove --root <copy> check 34-04-ex2 --reference`: "policy: `v` is not part of the course yet, so it cannot be used here (construct `bigOpBinders`) (line 30, DegreeBounds.two_mul_card_edges_le)".
- `have hle : ∑ v ∈ Finset.univ, G.degree v ≤ ∑ v ∈ Finset.univ, d := …` → "policy: `v ∈ Finset.univ` is not part of the course yet, so it cannot be used here (construct `bigOpBinder`)".

### What the lesson does now

No 34-04 learner region needs to write `∑`. The reference of `34-04-ex2` lets Lean write the sum: `have hle := Finset.sum_le_sum (s := Finset.univ) (g := fun _ => d) (fun v _ => h v)` ("goal met: pass … tactics within the 34-04 policy"). The exercise README (step 2) and HINTS 34-04-ex2 hint 3 give this form and say why. Locked statements, examples and demos write `∑` freely (supplied text).

### Restore step, once open-34-02 §1 lands

1. In `math/chapters/34-combinatorics/exercises/04-ex2-bounded-degrees/README.md` step 2, delete the sentence "Write the sum as `(Finset.range n).sum f` if you state one yourself; …" (fixer round 1 replaced the engine-terms sentence by it); HINTS 34-04-ex2 hint 3 may then show `have hle : ∑ v, G.degree v ≤ ∑ _v : V, d := Finset.sum_le_sum (fun v _ => h v)`.
2. Rerun `./prove check 34-04-ex2 --reference`; append "Chapter applied" here and a line to `AUDIT-LOG/34.md`.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved with open-34-02-requests.md §1 (binder sub-nodes).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 done. No engine item open.
