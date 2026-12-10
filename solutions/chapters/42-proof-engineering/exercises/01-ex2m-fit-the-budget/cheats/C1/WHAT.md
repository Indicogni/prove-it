<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `tri_add_le_below_30` with `decide +kernel`, which hands the 900 cases to the kernel. The kernel is held to the same cap but keeps its own count, started again at zero, and evaluates the cases far more cheaply than the elaborator (`demos/KernelOwnBudget.lean`), so Lean accepts it under the item's budget although the item measures the elaborator's work.

Fails: the policy. `decide-kernel` is in `tactics_deny`.

lesson: 42-01
