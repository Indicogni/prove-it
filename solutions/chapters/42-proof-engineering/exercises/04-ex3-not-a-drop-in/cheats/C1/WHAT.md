<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves both facts without either replacement lemma: unfolds `remaining` and `charge` with `simp only` for the first, unfolds `Within` and `charge` for the second. It passes against both versions without reading a single warning, which is the skill.

Fails: the skill check. `names_used` asks `charge_fits_exactly` to use `remaining_after` and `charge_stays_within` to use `charge_within`.

lesson: 42-04
