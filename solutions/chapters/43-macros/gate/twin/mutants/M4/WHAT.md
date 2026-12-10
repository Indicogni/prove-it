<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Gives `not_before` one rule that unfolds `Before` in the goal only, and proves `not_back` by hand.

Fails: the rule never unfolds `Before` in a hypothesis, so a hidden check whose facts come from another comparison, `t ≺ (8, 0)`, stops with an `omega` error.

lesson: 43-03
