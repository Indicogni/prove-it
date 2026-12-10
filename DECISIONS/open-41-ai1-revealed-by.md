<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 `41-ai1` (skip-kernel): `revealed_by` is `policy`, not `axioms`

Status: open (owner or integrator: confirm, and update CURRICULUM §4.7). The chapter applied the correction in `chapters/41-under-the-hood/chapter.json` on 2026-12-08. Not blocking. Recorded 2026-12-08 by the chapter 41 lead, as a correctness fix (AUTHORING preamble: a correctness problem is fixed and recorded, not worked around).

## Evidence

- CURRICULUM §4.7, chapter 41, AI segment: "`ai/1-skip-kernel` · review · flawed · `axiom-smuggled` · revealed_by `axioms` (a fixture using `debug.skipKernelTC` …; the learner explains why only kernel replay catches it)".
- A declaration added with the kernel check switched off has an empty axiom list. `chapters/41-under-the-hood/demos/SkipKernelBuilds.lean` pins it: `'SkipKernelBuilds.one_eq_two' does not depend on any axioms`, for a theorem that states `1 = 2` (the same as `chapters/00-the-claim-that-held/demos/KernelBypass.lean`). So the `axioms` rung cannot reveal this flaw; saying it does would teach the misconception the item exists to correct (local tag `clean-axioms-means-checked`).
- What does reveal it: `./prove ai-check` refuses the fixture before it runs (`import Lean`, the `elab` or `run_cmd`, the `set_option`: selftest row 295, check `syntax-lints`), which is `revealed_by: policy` in the vocabulary of AUTHORING §4.11; and, in a graded item that allowed `import Lean`, the kernel replay of check 6 (attack case `tools/selftest/attacks/cases/30-skip-kernel-addDecl`). The §4.11 vocabulary has no value for kernel replay.

## What the chapter does now

- `chapter.json`: `revealed_by: policy`; kind `review`, verdict `flawed` and tag `axiom-smuggled` unchanged (the smuggled declaration is an axiom in all but name: a constant whose proof no kernel checked).
- The item's task asks for the `ai-check` refusal as evidence, and for a written explanation of why `#print axioms` would show nothing if the code ran and why only a replay by the kernel in a clean process catches it, with `demos/SkipKernelBuilds.lean` as the reference.

## Request

1. Confirm `revealed_by: policy` and change the CURRICULUM §4.7 line to match.
2. Optional: add `replay` (kernel replay, check 6) to the `revealed_by` vocabulary (AUTHORING §4.11, `ai/TAXONOMY.md`, `site/site.json`, `scripts/ci/split-check.mjs`), since it is a distinct rung of the trust ladder that 41-05 teaches; the chapter would then use it for this item.

## Integrator resolution (Mastery fixes, 2026-12-09)

1: CURRICULUM §4.7's line now reads `revealed_by` `policy` and says why (owner to confirm). 2 (`replay` as a new value) is not adopted.
