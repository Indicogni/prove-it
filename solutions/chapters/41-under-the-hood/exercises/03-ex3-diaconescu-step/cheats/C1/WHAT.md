<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps the honest proof of `em''` and adds a line that names `Classical.not_forall`, one of the library's classical shortcuts, which a shorter attack would use to skip the argument.

Fails: the policy. `Classical.not_forall` is in `constructs_deny`, with every other registered `Classical.*` and `Decidable.*` shortcut.

lesson: 41-03
