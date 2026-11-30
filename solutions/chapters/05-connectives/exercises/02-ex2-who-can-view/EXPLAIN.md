<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex2 · model answer

I proved that, given the three rules, any user who is an owner or an editor can view. A proof of `owner ∨ editor` was built from one of the two roles, so the proof handles both: an owner can edit by `ownerRule` and therefore view by `editRule`; an editor can view by `editorRule` directly. Every step is safe, because the goal `canView` has no "or" in it and nothing needs choosing. Removing `editRule` breaks the owner case, and removing `editorRule` breaks the editor case. The proof does not show that these rules are the right policy, that a deployed service enforces them, or anything about a particular user: the atoms are bare propositions.
