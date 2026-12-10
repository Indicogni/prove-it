<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 Gate 35: `constructs_deny_by_name` does not follow learner helpers

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: the gate ships a file-wide stopgap, below. Recorded 2026-12-02 by the chapter 35 fixer (round 1).

## Evidence

Mutant `math/solutions/chapters/35-limits/gate/mutants/M7/OwnLimit.lean`: the learner's `helpers` region holds `toMathlib`, a copy of the bridge under another name, and `sumByLibrary`, which proves the sum law as `(toMathlib _ _).mpr (((toMathlib a A).mp ha).add ((toMathlib b B).mp hb))`. `sum_law` itself is `exact sumByLibrary ha hb`. With the gate's `check.toml` of round 0 (`forbid_local = { sum_law = ["bridge"] }`, `constructs_deny_by_name = { sum_law = ["Filter.Tendsto.add", "Metric.tendsto_atTop", "Metric.tendsto_nhds"] }`), copied over the starter on a scratch copy:

```
./prove --root <copy> check --gate 35
goal met: pass, checked by the kernel against the locked statement  (… hidden checks pass; tactics within the 35-05 policy)
```

`forbid_local` follows helpers, but it names `bridge`, and the helper is a copy, not a citation. `constructs_deny_by_name` reads only the identifiers written in the learner's part of `sum_law`, so `Filter.Tendsto.add`, written inside `sumByLibrary`, is not seen. The twin's `product_law` has the same gap (`gate/twin/mutants/M7`, through `Filter.Tendsto.mul`).

## What the chapter does now

Both gates add a file-wide `constructs_deny` for the library's limit-algebra routes that the references do not need: `Filter.Tendsto.add`, `.mul`, `.sub`, `.const_mul`, `.mul_const`, `.add_const`, `.const_add`, `tendsto_add`, `tendsto_mul`, `continuous_add`, `continuous_mul`, `Continuous.tendsto`, `Continuous.add`, `Continuous.mul`, `Filter.Tendsto.prodMk_nhds`, `Filter.Tendsto.comp`. Item-wide `constructs_deny` reads helpers (checked on a scratch copy of 35-01-ex2: "`Metric.tendsto_atTop` is not allowed in this exercise (line 24, PickTheThreshold.myBridge)"). With it, M7 is refused on the gate ("`Filter.Tendsto.add` is not allowed in this exercise … (line 60, OwnLimit.sumByLibrary)") and on the twin ("`Filter.Tendsto.mul` … (line 63, OwnLimitAtInfinity.productByLibrary)"); `--reference` still passes both. M7 is a normal mutant, not a known survivor. The gate README names the gap that remains: a helper that reaches the law through a library result the list does not name.

## Request

`constructs_deny_by_name = { thm = [...] }` should follow the learner helpers that `thm` cites, as `forbid_local` does, and should check the constants of the elaborated proof of `thm` and of those helpers, not only the identifiers written in `thm`'s own learner part. Then the gate can drop the file-wide stopgap, whose list will never be complete.

Restore step, once this lands: remove the file-wide `constructs_deny` and `constructs_deny_reason` from `math/chapters/35-limits/gate/check.toml` and `gate/twin/check.toml`, keep M7 (it must then fail through `constructs_deny_by_name`), rerun `--reference` and the mutants, and shorten the README trust paragraphs.

## Round 2 (2026-12-02, chapter 35 fixer): the stopgap does not hold; blocking the certificate claim

**Evidence.** The arbiter reproduced, and the fixer re-ran, a helper attack that names nothing on the round-1 list. Mutant `math/solutions/chapters/35-limits/gate/mutants/M8/OwnLimit.lean`: the `helpers` region holds `myBridge` (the reference bridge, copied) and `mySum`, which applies `tendsto_finsetSum` to `Finset.univ : Finset Bool` with the summands `cond i (a n) (b n)` and unfolds the two-term sum with `Fintype.sum_bool`; `sum_law` is `exact mySum ha hb`. With the round-1 `check.toml`, on a scratch copy:

```
./prove --root <copy> check --gate 35
goal met: pass, checked by the kernel against the locked statement  (… vocabulary respected; hidden checks pass; tactics within the 35-05 policy)
```

The twin falls the same way through `tendsto_finsetProd` and `Fintype.prod_bool` (`gate/twin/mutants/M8`).

**What the chapter does now.** Both `constructs_deny` lists also name `Filter.Tendsto.neg`, `Filter.Tendsto.add_add`, `tendsto_finsetSum`, `tendsto_finsetProd`, `tendsto_multiset_sum`, `tendsto_multiset_prod`, `tendsto_list_sum`, `tendsto_list_prod`, `Fintype.sum_bool` and `Fintype.prod_bool` (each checked on the pin; `tendsto_finset_sum`, `tendsto_finset_prod`, `Filter.Tendsto.op`, `Filter.Tendsto.sum` and `Filter.Tendsto.prod` do not exist there). M8 is now refused on both ("`tendsto_finsetSum` is not allowed in this exercise (line 60, OwnLimit.mySum)"; twin: `tendsto_finsetProd`, line 63), M1–M7 are still refused, and `--reference` passes both. The READMEs say in one learner sentence that the grader cannot fully check that the law is done by hand; the mechanism is in an HTML comment.

**Request (blocking the certificate claim, not the build).** A name list will never be complete: Mathlib has hundreds of lemmas whose statement concludes a `Filter.Tendsto`. Add a check on the elaborated proof term: no constant whose type mentions `Filter.Tendsto` or `nhds` may be reachable from the proofs of `sum_law` (gate) and `product_law` (twin), following the learner helpers they cite, as `forbid_local` already follows them. A possible key: `forbid_reachable_types = { sum_law = ["Filter.Tendsto", "nhds"] }`. Until it lands, a gate pass does not certify that the law was proved by hand, and AUDIT-LOG/35 says so.

## Engine owner resolution (branch fixes, 2026-12-02)

Not resolved in this round: `constructs_deny` still reads the written identifiers of the theorem's own learner part; the type-based deny (`constructs_deny_types`) and the walk of the elaborated proof term through cited helpers remain open.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08**: `constructs_deny_by_name = { thm = [...] }` now also refuses a denied name written in a learner helper that `thm` cites, directly or through other helpers (`Grade.skillProblems`), with the message "`X` is not allowed in this exercise (in `helper`, which `thm` uses)"; and the statement-based deny `constructs_deny_types` (open-35-type-based-deny) refuses any constant the learner's declarations use, tactic-found ones included, whose type mentions a listed constant.
- Restore step (chapter 35, owner's call): try `constructs_deny_types = ["Filter.Tendsto", "nhds"]` on the gate and twin on a scratch copy (the supplied `bridge` is course text and is not counted); if the references pass and M7, M8 are refused through it, drop the file-wide name list, keep M7 and M8, rerun the attacks.
