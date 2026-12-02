<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 A CI gate for lessons whose exercises fail their own references on policy

Status: open, not blocking. Recorded 2026-12-02 by the chapter 23 fixer (round 1). Owner: CI owner (`scripts/ci/`, `.github/workflows/`).

## Evidence

Chapter 23's lessons were built while `generated/schedule.constructs.json` had no row for chapter 23. Every lesson page built and every lint passed, yet `./prove check <ID> --reference` failed check 12 for thirteen graded items (`DECISIONS/open-23-integrator-requests.md` §1 lists them). A learner who follows a lesson exactly gets "goal not met" on every one of them. Nothing in CI connects a lesson page to the verdicts of the items its PRACTICE section names, so the site could publish lessons whose exercises cannot pass.

## Request

A CI check that, for each lesson in a release, runs `./prove check <ID> --reference` on every item the lesson lists (its `:::exercises` set, plus the gate, twin, review, Mixed and AI items that name the lesson in their README front matter), and fails the release build if any reference is refused on policy (check 12) or on axioms (check 9). Items under an open blocking request may carry an explicit, dated exception in a reviewed file, so that the failure is visible in the release notes instead of silent.
