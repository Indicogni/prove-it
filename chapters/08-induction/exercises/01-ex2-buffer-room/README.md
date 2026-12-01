---
id: 08-01-ex2
tier: core
minutes: 8
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Room in a growing buffer

A growable buffer starts with room for one item and doubles its room each time it grows. `capacity n` is its room after `n` growths: `capacity 0 = 1`, and each growth doubles it. The claim is that after `n` growths it has room for at least `n + 1` items: `n + 1 ≤ capacity n`, where `≤` is read "at most" and typed `\le`. Prove it for every `n`.

1. Read the worked proof `double_eq` at the top of the file. It is complete, and it is the model.
2. Prove `capacity_ge` in the GAP. Start with induction on `n`, and name the alternatives after the constructors of `Nat`, as `double_eq` does.
3. In the zero case, the claim is about particular numbers only. In the step case, open the definition as the model does, then read `ih` and the goal in the Infoview before you choose the next move: `ih` is not an equation this time.
4. Delete the `-- GAP` marker.

File: `chapters/08-induction/exercises/01-ex2-buffer-room/Capacity.lean`

Done when: `./prove check 08-01-ex2` prints "goal met: pass".
