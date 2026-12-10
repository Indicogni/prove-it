<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `charge_fits` by unfolding `Quota.charge` in the learner's plain file, then rewriting with `Quota.remaining_eq`. Version 2 of `QuotaKit` is a `module` file whose `charge` is public but not tagged `@[expose]`, and this variant still passes against it.

Must pass: it is the evidence for lesson 42-03's claim that a plain file, one without the `module` keyword, still sees the bodies of a `module` file's public definitions. Only the private helper `gap` is hidden from it. Should a later Lean hide unexposed bodies from plain importers too, this variant fails and the lesson's sentence and figure I4254 must change. Run it with `./prove --root <scratch> check 42-03-ex1` after copying it over the starter; `scripts/ci/gate-attacks.mjs` does not yet discover `accepts/` folders of exercises (DECISIONS/open-42-integrator-requests.md §12).

lesson: 42-03
