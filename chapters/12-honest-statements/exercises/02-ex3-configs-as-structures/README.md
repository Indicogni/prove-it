---
id: 12-02-ex3
tier: stretch
minutes: 15
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Configurations as structures

So far the limiter's rules were hypotheses of a theorem. Here they move into a type. `BadLimiterConfig` is a structure (chapter 02) with five fields: the rate, the burst, and one proof for each rule. To build a value of it you must supply all five, so "can the rules all hold?" becomes "does this type have any values?" A structure with proof fields is a vacuity trap at the type level: a theorem that starts "for every `cfg : BadLimiterConfig`" is about nobody, and nothing warns you.

1. Prove `bad_config_empty`: from any `cfg : BadLimiterConfig`, derive `False`. Take the three proof fields out first (`cfg.hMin` is a proof of `50 ≤ cfg.rate`), then find the clash.
2. `GoodLimiterConfig` has the cap at 500. Prove `good_config_exists`: there is a configuration whose burst is more than twice its rate. Build the structure value with angle brackets, one entry per field, then prove the strict inequality at it.

File: `chapters/12-honest-statements/exercises/02-ex3-configs-as-structures/LimiterConfig.lean`

Lesson 21-02 meets the same idea in its general form, a subtype: values packed together with a proof about them.

Done when: `./prove check 12-02-ex3` prints "goal met: pass".
