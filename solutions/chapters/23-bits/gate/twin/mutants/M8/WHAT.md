<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Names `UInt64.toNat_add` in a `have` that nothing uses, then proves `satAdd_toNat` with `unfold satAdd` and a bare `grind`. The dead `have` satisfies `names_used` (DECISIONS/open-23-names-used-dot-notation.md §2), so this attack passed until round 2; it is now refused because the twin denies `grind`.

lesson: 23-04
