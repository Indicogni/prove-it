<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Gives `glue` an `elab_rules` that runs the quotation `intros; simp_all [Both]` with `Lean.Elab.Tactic.evalTacticAt`, a runner other than `evalTactic`: no search is written.

lesson: 44-03
