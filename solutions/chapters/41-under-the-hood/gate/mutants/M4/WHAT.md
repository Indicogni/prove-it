<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the obligation of `add` as `sorry`: addition of pairs respects the relation anyway, and every theorem about `add` is proved.

Fails: the `sorry` check ("a proof that still has `sorry` (add, add_comm, add_mk, add_neg, add_zero)"): every theorem that uses `add` inherits `sorryAx`.

lesson: 41-03
