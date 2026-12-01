<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-st · model answer

The step that loses the proof is the first one, `exists guest`. After it the goal is `canEdit guest`, a statement about one particular user. The box `h` still has to be opened, and when it is, it gives a user `u` with `owner u`, about whom nothing links to `guest`; the rule then proves `canEdit u`, not `canEdit guest`. A theorem about every type of users must also hold when `guest` is not an owner and cannot edit, so no tactic can recover. The repair opens the box first, `obtain ⟨u, hu⟩ := h`, and then uses the user it holds as the witness, `exact ⟨u, rule u hu⟩`: the witness is chosen after the information it needs is in the context.
