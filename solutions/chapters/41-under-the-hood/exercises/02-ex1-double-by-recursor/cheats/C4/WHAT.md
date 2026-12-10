<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `Nat.rec`, so `names_used` is met, but its step ignores the claim for `k` and proves the whole statement again with `fun_induction double m`, which takes `double` apart through the induction principle Lean generated for it (`double.induct`).

Fails: the policy. `fun_induction` is in `tactics_deny`.

lesson: 41-02
