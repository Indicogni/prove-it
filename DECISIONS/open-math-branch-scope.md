<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-math-branch-scope What the Mathematics branch covers, and a backlog item for the owner

Status: backlog, not a release blocker: the owner's backlog decision on the Mathematics branch's scope ("Request (owner, backlog)"). Recorded 2026-12-02 by the integrator for the branch fixes, from the mathematician's review of the Mathematics branch ("branch outcome verdict", accepted for the scope statement).

## Evidence

Chapters 30 to 36 cover elementary number theory (33), finite combinatorics (34), sequence limits and continuity as tools (35) and groups with a blueprint (36), on the base of numbers and casts (31) and sets and functions (32). Linear algebra, polynomials and ideals beyond `ZMod`, derivatives, integrals, series, metric spaces in general and `IsBigO` are absent. Before this change, the path pages for `math` and `math-express` and the branch choice in 12-06 did not say so.

## What the course does now

- `site/site.json` `paths_info` gives `math` and `math-express` a `scope` line, which `site/build.mjs` renders on their path pages: "After chapter 36 you can formalize elementary number theory, finite combinatorics and sequence limits. Linear algebra, polynomials, derivatives, integrals, series and metric spaces are not covered: for linear algebra and calculus, see chapter 46 or *Mathematics in Lean*."
- 12-06, "Choose your branch", says the same in one paragraph under the table.

## Request (owner, backlog)

Consider a short, cut-down lesson on the math paths, modelled on 46-01 ("entering a new Mathlib area"), worked on `HasDerivAt`: how to find the definitions, the basic lemmas and the tactics of an area the course does not teach, so that a learner who stops at 36 has one worked entry into calculus. Not scheduled; it needs a lesson slot and the owner's call on the branch's length.
