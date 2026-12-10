<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `toList_from_cast` with `exact append_assoc_toList xs ys zs`, the direct route, so the item never measures what a caller of the cast statement pays.

Fails: the policy. `toList_from_cast` must use `append_assoc_cast` and `toList_cast` (`names_used`), and may not use `append_assoc_toList` (`forbid_local`).

lesson: 40-04
