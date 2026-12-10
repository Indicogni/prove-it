<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-05-st · Model answer

After `n3` (`revert hassoc`) the goal is `Assoc Bool nand → False`: it mentions no variable, yet `decide` cannot evaluate it, because instance search does not look inside the definitions `Assoc` and `nand`; `MagmaStatesEvidence.lean` in the protected mirror pins the "failed to synthesize" message. After `n4` (`unfold Assoc nand`) the goal is a statement about all triples of `Bool` built from `!` and `&&`, which `decide` evaluates, so the answer is `n4`. After `n2` one goal is open: `have` adds the hypothesis `hassoc : Assoc Bool nand` and keeps the goal `False`.

`nand_not_assoc` is the negation of the claim in `demos/NandRefutes.lean`: `unfold Assoc nand` and `decide`, which now evaluates the negated statement to true. Another proof names a counterexample: `intro h`, `have := h true true false`, `revert this`, `decide` (on `true, true, false` the left side is `true` and the right side `false`).
