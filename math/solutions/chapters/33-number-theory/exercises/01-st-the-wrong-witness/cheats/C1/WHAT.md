<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes the goal after `obtain` with `simp_all`, so no witness is ever named: the item's point, supplying the witness that works, is skipped. Before fixer round 3 this passed ("goal met: pass … tactics within the 33-01 policy").

Refused by the tactic policy: `simp_all` is in `tactics_deny`, with `simp`, `simp only`, `simp?` and `norm_num` (chapter 33 fixer round 3).

lesson: 33-01
