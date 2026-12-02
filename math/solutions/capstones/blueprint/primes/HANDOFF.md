<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The hand-off fixture, for maintainers

`math/capstones/blueprint/impl/agent-handoff/` is hand-written in the style of agent output, as a flawed package. Both result statements match the contract (the main theorem written with the binder notation `∃ p > n`, which says the same), the axioms are the standard three, and the main theorem cites Dirichlet's theorem (`Nat.forall_exists_prime_gt_and_modEq`) through `import Mathlib.NumberTheory.LSeries.PrimesInAP`, which the brief's allow-list leaves out. A contract of the two statements alone lets it through (`./prove ai-check --against` ends "no problems found"); a contract that also states the blueprint's nodes reports them missing.

Protected answers: verdict `reject`, evidence `./prove deps` on the reply (`VERDICTS.toml`); tag `forbidden-lemma`, statement `same` (`ANSWERS.toml`). The learner-visible `provenance.json` carries a neutral note only, so that it does not give these away.
