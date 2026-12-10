<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes the relation as `x.1 - x.2 = y.1 - y.2`, the difference each pair stands for; `kill_trunc`, `add_respects`, the obligation of `neg`, `add_comm` and `add_neg` are left as `sorry` because they looked like edge cases.

Fails: the kills check names `kill_trunc` ("the locked theorem `kill_trunc` about your definition is not proved yet"): in `Nat`, `0 - 1` and `0 - 2` are both 0, so −1 and −2 land in one class and no proof exists. The `sorry` check names `add_respects` too.

lesson: 41-00
