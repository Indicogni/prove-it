<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves both facts without either renamed lemma: unfolds `charge` for the merge and goes through `remaining_eq` for the bound. It passes against both versions without reading a single warning, which is the skill.

Fails: the skill check. `names_used` asks `charge_three` to use `charge_add` and `charged_remaining_le` to use `remaining_le_limit`.

lesson: 42-04
