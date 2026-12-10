<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
ACCEPTED VARIANT (must pass). `alerts` tests `101 ≤ x` instead of `100 < x`, and the no-missed-alarm half of `spec` is written with `↔` inside a bounded `∀` (`∀ x ∈ xs, x ∈ f xs ↔ 100 < x`), the form the README allows. Neither uses arithmetic, so `vocabulary_deny` (DECISIONS/open-CP2-requests.md §12, fixer round 2026-12-09) must not refuse it.
