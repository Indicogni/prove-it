<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex3 · Model answer

A value of `BadLimiterConfig` carries proofs of all three rules, and the rules clash, so no such value exists: from any `cfg`, the three proof fields give `omega` the contradiction. Every theorem of the form "for every `cfg : BadLimiterConfig`, …" is therefore vacuous, and nothing in the definition of the structure warns about it. `good_config_exists` is the witness for `GoodLimiterConfig`: the value with rate 50 and burst 120, whose three proof fields `decide` checks, and whose burst is more than twice its rate. It shows the type has at least one value; it does not show the cap of 500 is the right cap.
