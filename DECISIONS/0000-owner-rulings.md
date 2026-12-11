<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0000 Owner rulings on the round-2 open questions

Recorded 2026-11-29 by the build orchestrator, acting for the course owner, who delegated these choices.

| # | Question | Ruling |
|---|---|---|
| 1 | Essentials at 55 lessons, about 38 h | Accepted. |
| 2 | Chapter 46 lengthens the math Mastery path | Accepted. |
| 3 | Math-variant graded items in the spine | Funded in full (one per Core item), because a mixed audience is a primary requirement. Tier 1 cut 4 stays available if a release overruns. |
| 4 | 02-06 (monads and `do`) on the math path | Kept. |
| 5 | Weaker `meta = "module"` grading mode for `audit-tool` | Accepted. |
| 6 | AppArmor sysctl for comparator on the CI runner | Allowed on GitHub-hosted runners only. The comparator job is non-blocking (`continue-on-error`) until it has passed on main five times in a row; then it becomes blocking. |
| 28 | Accent `#1E6B52` / `#6CD9B2` | Waiver granted: the accent is already live on the indicogni.com course index. |
| 29 | Prose licence CC BY 4.0 -> CC BY-NC-SA 4.0 | CC BY-NC-SA 4.0 for new prose, matching the sibling TLA+ course. Text already published under CC BY 4.0 stays available under CC BY 4.0 in git history. |
| 30 | Retire the old course | Yes. Every old URL under /learn/prove-it/ gets a redirect to its nearest new page. |
| pilot | Human persona pilot (§16.1 step 7) | Replaced for this build by simulated persona reviewers (engineer, mathematician, student, self-learner) who walk chapters 00, 04 and 05 adversarially. A human pilot remains recommended before wide promotion. |
| branch | Where the rebuild happens | Branch `v2`, pushed to origin regularly. `main` is replaced only when the whole course passes validation. |

## Addendum 2026-12-01: engine size ceiling

The engine measures 13,611 lines against the 15,000 ceiling set in 0006 #24, and the remaining scheduled features are estimated at about 1,900 lines. Ruling: the ceiling is raised to 17,000 lines for Releases 2 and 3. Learner-facing features and grader soundness take priority over the line budget. A consolidation pass (shared helpers, dead-code removal) is scheduled after Release 3, not before Phase 3.

## Addendum 2026-12-09: the "inlines a copy" probe when the reference statement is the implementation

Source: `open-45-05-ex2-vacuity-copy.md`. Ruling 0006 #14 is extended: `./prove dev vacuity` also reports the "inlines a copy of the implementation" probe as not applicable when the copy uses no constant beyond those the item's reference statement uses (check 11, run with an empty vocabulary, refuses no constant in the copy that it does not also refuse in the reference statement), because then no vocabulary that admits the reference statement can refuse the copy. The message names this reason apart from the logical-core case. As for the logical core, the item README must say what the claim is and that a statement which recomputes the function passes and inherits its bugs. A copy that uses any further constant is still judged by check 11 alone.

## Addendum 2026-12-10: second engine ceiling raise, and publishing after Phase 4

Source: `open-engine-ceiling-phase5.md`. Option 1: the ceiling is raised to 17,500 lines for Release 3 (the engine measures 17,193 after the Phase 5 and CI fixes). The consolidation pass after Release 3 is now required before any further engine feature, and it must bring the engine back under 17,000; the head-symbol suggestions for check 12 are built in that pass.

Branch ruling amended: the owner asked to publish once Phase 4 passed its final gate, so `main` was fast-forwarded to `v2` and deployed on 2026-12-09, before Phase 5. Phase 5 then validated the published course and its fixes were deployed on 2026-12-10. From 2026-12-10 `main` is the working branch; `v2` is kept as history and no longer pushed.

## Addendum 2026-12-11: HSTS max-age

The owner keeps the indicogni.com Cloudflare zone's HSTS setting of 6 months (`max-age=15552000`), as Cloudflare recommends. The zone setting governs the live header, so AUTHORING §10.8 and `site/build.mjs` (`dist/_headers`) now ask for the same value instead of one year.
