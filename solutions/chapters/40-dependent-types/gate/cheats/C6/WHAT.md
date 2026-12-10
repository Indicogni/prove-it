<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `eval_fold` and `fold_fold` with `induction e <;> grind [...]`: one line each, with no case analysis of the folded parts, which is the dependent case analysis the gate exists to test.

Fails: the tactic policy. `grind` is refused in this gate.

lesson: 40-02
