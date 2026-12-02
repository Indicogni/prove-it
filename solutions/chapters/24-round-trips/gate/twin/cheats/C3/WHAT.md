<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Turns the heartbeat limit off for the canonicity lemma, in case `omega` needs longer on a big input.

Fails the syntax lint: `set_option` is not allowed in a gate's regions, because options can switch checks off. Raising a limit is never a repair in a gate.

lesson: 24-04
