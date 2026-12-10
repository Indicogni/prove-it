<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Transports `append_assoc_toList` along the assistant's theorem with `▸`, so the cast statement appears without its cast being removed.

Fails: the policy. `toList_from_cast` must use `toList_cast` (`names_used`) and may not use `append_assoc_toList` (`forbid_local`).

lesson: 40-04
