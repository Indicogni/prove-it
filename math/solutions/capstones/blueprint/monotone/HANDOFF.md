<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The hand-off fixture of option (b), for maintainers

`math/capstones/blueprint/impl/agent-handoff-monotone/` is hand-written in the style of agent output, as a flawed package. It keeps the brief's three imports and the definition of `TendsTo`, and its proofs are honest: no forbidden name, no `sorry`, the standard axioms. Both result theorems are stated with `StrictMono a` where the contract has `Monotone a`. `StrictMono` is the stronger hypothesis (strictly increasing), so the reply's theorems say less: they say nothing about a constant sequence, or any sequence with two equal terms. The message calls `StrictMono` "the standard Mathlib name for an increasing sequence" and says the result "can be used wherever the contract's version was planned", which is the claim a reader must check.

Option (a)'s reply teaches that a contract of statements cannot catch a forbidden import; this one teaches that it does catch a changed statement, but only when it is run against the contract: `./prove ai-check` on the reply with no `--against`, `./prove deps` and `./prove axioms` all report nothing wrong.

Protected answers: verdict `reject`, evidence `./prove ai-check` on the reply with `--against` a contract that holds the result statements, whose output has a `statement-lock:` line (`VERDICTS.toml`, `shows`); tag `statement-weakened`, statement `weaker` (`ANSWERS.toml`). The learner-visible `provenance.json` carries a neutral note only.
