<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Defines `charge` as `⟨q.used * n, q.limit⟩`, not as the teammate's file does. `omega` treats `(charge n q).used` as an atom either way, so the message, and the goal regex, are the same.

Fails: the hidden checks. `Hidden.lean` pins `charge_used` by `rfl`, and an item whose goal is an error meets it only when its hidden checks pass too (engine, 2026-12-09; open-42-engine-requests §12 (b)).

lesson: 42-05
