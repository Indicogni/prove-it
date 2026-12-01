---
id: 03-04-ex1
tier: warm-up
minutes: 5
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cite the fact

The file opens with a worked proof: `ten_dvd_ten` proves `10 ∣ 10` by citing `Nat.dvd_refl 10`. Read `∣` as "divides"; it is typed `\mid`, not with the bar key. Then fill both GAPs.

Each proof starts after `by`, so each GAP is one `exact` step: `exact` followed by a value (lesson 03-02). A value written alone after `by` is an error: Lean reads the line as a tactic, and a value is not one.

1. `dvd_self_any`: every natural number `a` divides itself. Write `exact` and the same library fact as the worked proof, at `a`.
2. `dvd_link`: from `hab : a ∣ b` and `hbc : b ∣ c`, prove `a ∣ c`. Write `exact Nat.dvd_trans` with the two links, the link from `a` first.

The theorem `dvd_link_witness` at the end applies `dvd_link` to the numbers 2, 4 and 8; `./prove check` proves it once your proof is done. It shows that the hypotheses of `dvd_link` can all hold at once.

Repo path: `chapters/03-statements-are-types/exercises/04-ex1-cite-the-fact/CiteTheFact.lean`

Done when: `./prove check 03-04-ex1` prints "goal met: pass".
