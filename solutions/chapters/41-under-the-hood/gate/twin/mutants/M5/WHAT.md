<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States an extensionality principle for `Duration` as an `axiom` in the helpers region and proves `add_comm` from it, to skip the two inductions on classes.

Fails: the syntax lint ("`axiom` is not allowed in the helpers region") and the hidden check `add_comm_meaning`, whose proof depends on `Durations.dur_ext`. The axiom is not even true: it relates any two durations.

lesson: 41-05
