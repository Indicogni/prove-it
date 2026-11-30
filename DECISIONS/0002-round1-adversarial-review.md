<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0002 Adversarial review of the specification, round 1 (former §17)

Status: record (history). Superseded in places by the round-2 rulings in `0004-round2-red-team-rulings.md`; the rules in `AUTHORING.md` are current.

Moved unchanged from `DECISIONS/AUTHORING.full-design.md` by the Phase 0 split (2026-11-29). Section numbers in the text refer to `AUTHORING.md` and `CURRICULUM.md`, which keep the original numbering.

---

## 17. Adversarial review of this specification (round 1)  [DECISIONS]

This section is the round-1 history and is kept unchanged except for this note: some texts it quotes (for example the essentials capstone's `introduces: [split, by_cases]` patch in A10, the 22-04/22-05 split, `:::first-time` folds) were superseded by the round-2 rulings in §18.2, and the body above carries the current rules.

The owner asked for adversarial review at every level. The three proposals each carried their own review; the three judges attacked all three. This section attacks the *merged* document, after the grafts, and records what changed. "Changed" means the text above was altered because of the attack; the ruling number points into §18.

### L1 — Promise and identity

- **A1. "33 chapters and about 170 lessons is twice the TLA course. It will not be built to that standard."** Changed: three releases, with Release 1 (the spine, about 70 lessons) at TLA scale and valuable alone; hard lesson caps (§4.1); an explicit item-then-chapter cut order (§16.3); the reference chapter and BUILDER-NOTES before parallel work. Residual risk accepted: the one-stop goal needs both branches. (#4, #5)
- **A2. "The short tagline drops the Curry–Howard half."** Changed: the tagline and the long sentence are used together, everywhere the sentence appears (§2.2). (#3)
- **A3. "The specified accent is 10° from a sibling accent (`#0B6B5C`), below the 35° rule the TLA CI enforces."** Found while writing this spec (computed hues: 160.5° versus 170.6°). Changed: the accent ships with a recorded owner waiver, and a pre-validated fallback `#2D6A2F` / `#8AD98C` (hue 122°, at least 48° from every sibling, contrast 6.16:1 and 11.15:1) is a one-line swap. (#28)
- **A4. "'Hands-On Mastery' overpromises."** Kept: Mastery has tool-graded criteria (30 gates, CP4, drills, two capstones).

### L2 — Architecture

- **A5. "The math branch lost its end-to-end formalization chapter."** Ruled: 36-05 (blueprint lesson with Blueprint Viewer), 42-05 (community scale) and the `blueprint` capstone carry it; combinatorics got its own chapter instead (34). (#6)
- **A6. "Math-express skips 09 and 11; mathematicians lose termination and triage."** Accepted for the express path; 33-01 introduces `split`; triage reappears in math gate hints; the pilot measures it. The default math path keeps both chapters. (#19)
- **A7. "Mastery cannot assume a branch, so its examples are thin."** The `requires` lint and per-lesson software-lens and math-lens practice items (§4.1). (#46)
- **A8. "Math learners still need the core package to build the engine."** True and intended: the engine is built once from the core package (seconds), then run under the math package's environment, exactly as the R5 prototype graded a Mathlib exercise. (#18)

### L3 — Sequencing within the spine

- **A9. "`omega` at 07-05 breaks 'understand before automating'."** Ruled: it is a declared black box with a named territory, required because induction needs a linear closer; its failure on nonlinear goals is taught at once (I47); it is opened in 10-02. The judges recommended exactly this. (#10)
- **A10. "The Essentials path does not contain 09-01 (`split`), 05-06 (`by_cases`) or 10-03 (`grind`), yet 10-05 and the essentials capstone used them."** Found by checking path closure. Changed: 10-05's required content uses only Essentials-path tactics (`grind` only in a `:::preview`); the 09-05 callback became a core-path item; the essentials capstone declares `introduces: [split, by_cases]` in its worked example. (#12)
- **A11. "Gate 03 asks for two refutations, but `intro` arrives in 04."** Changed: the false statements are closed and decidable, so `decide` (01-05) proves each negation. (#12)
- **A12. "Two definitions of `Sorted` (inductive in 09-02, `Pairwise` in the 12 hook) will confuse."** Ruled: kept on purpose. The 12 hook must be self-contained for the math-express path, which skips 09; 12-01 adds a `:::deeper` note that the two are equivalent. (#26)
- **A13. "09-05 (insertion sort) cannot be proved before automation."** Ruled: 09-05 proves only that `insert` preserves the inductive `Sorted` (with `split`, `cases`, `constructor`, `omega`), under the spike rule with a fallback to 10-05; the permutation half moves to 10-05 (core path) and the essentials capstone. (#11)

### L4 — Lesson and exercise design

- **A14. "Folds, paper blocks and error blocks push lessons past 45 minutes."** The cap is binding on measured time; folds are off the clock; core prose is capped at 2,400 words; over-long lessons split (§3.4). (#24)
- **A15. "Lens folds double authoring cost."** Only the pairing rule binds (a `:::from-code` needs a `:::from-math`), plus one live-link math item per spine chapter. (#19)
- **A16. "Paper items are self-graded, so they measure nothing."** Kept and labelled as self-graded; the Massot evidence says transfer must be practised; CP paper tasks add a delayed check. (#38)

### L5 — Assessment and grader

- **A17. "Kills can be fitted: a learner definition `fun a => a = refSeq` proves `holds_ref`, every `kills_m*` and the witness."** Found while writing §5.1. Changed: every kills item needs family theorems on both sides, at least two reference objects and three mutants, and sandwich theorems where they exist; the CI vacuity guard tries the list-the-objects definition; the selftest plants it. (#56)
- **A18. "Decidable mutation can be gamed by writing 'f equals the reference' or by inlining a copy of the reference."** Found while writing §5.1. Changed: a `vocabulary` allow-list for statement and definition bodies, with the reference, mutants and objects always forbidden (§8.5 check 11); the selftest plants both. (#57)
- **A19. "The E1 check will flag compiler-generated declarations."** Ruled: auxiliary declarations reached through values are compared (they are identical when the text is identical); equation lemmas the learner's proof realizes on demand are not reachable from statements and are ignored (§8.5 check 8). (#14)
- **A20. "The tactic policy will reject `termination_by` because the default `decreasing_by` runs `omega` and `simp` internally."** Ruled: only tactics written in the source are checked (§3.7). (#13)
- **A21. "A learner can edit `solutions/` locally and change the reconstructed challenge."** True: locally the learner owns the clone, and the course says so (§8.6). CI and agents are bound by CODEOWNERS and branch protection. (#48)
- **A22. "Comparator cannot judge items where the learner writes a definition."** Stated in §8.3; those items are graded by Layer A plus kills or mutation, and gate READMEs say so. (#17)

### L6 — Engine and infrastructure

- **A23. "Chapter folders like `05-connectives` cannot be Lean module names."** Ruled: chapter files are never library modules; graded items compile in a scratch workspace with fresh module names (§8.3). (#54)
- **A24. "Mathlib memory will blow up CI."** The pool size comes from a measured PSS fact (§9.6), never a guess; the math devcontainer's machine size likewise. (#43)
- **A25. "The extractor depends on internal APIs."** Golden tests, the pinned toolchain, and the rc-canary job watching them first. (#35)

### L7 — Labs and site

- **A26. "Live links drift to the next Lean release."** Links only, captioned, never quoted, sampled weekly (§10.6). (#33)
- **A27. "Tier B labs could disagree with Lean."** Every shipped item is checked by Lean in CI (§7.13). (#32)
- **A28. "Hooks quote messages that are not what Lean prints."** Found by probing: the `x - 1 + 1 = x` hook prints "No usable constraints found", not a counterexample; `decide` on `isPrime 1681` hits the recursion limit. Changed: every hook is a demo under `#guard_msgs`; the 10 hook's prose quotes the real message; the 00 hook uses `#eval`, and `decide +kernel` appears only in 23-05. (#26)

### L8 — Production and maintenance

- **A29. "25 builder agents will write in 25 voices and verify by hand."** The reference chapter, BUILDER-NOTES, the lints, generated facts only, the learner walk in the definition of done, and three human-review roles per chapter (§12.13). (#53)
- **A30. "Upgrading Lean will break everything at once."** Bump at most once per stable release after the rc-canary report; version-scoped facts flagged; the experimental firewall. (#22)

### L9 — Personas

- **A31. Software engineer:** the cliff is 03 (programmer column first, `:::from-code` folds); payoff at 01-05 (a theorem about their own function) and 09-06 (a verified function in a running program). Pilot target: 70 % finish 03. (#21)
- **A32. Mathematician:** the fast lane, live-link ℝ items from 03, the express lane (target ≤ 30 h to 30-01), the calculation lesson 07-05, and a full math branch. (#19)
- **A33. Student:** browser-first 00, SAFE/CHOICE badges, the Quantifier Game, paper items, a student-level reviewer per chapter. (#38, #53)
- **A34. Curious self-learner:** a 15-minute install-free win, the generated map with hours, the hint ladder, Essentials ending in a real capstone with an audit, and 45-05 teased from 00-04. (#20)
