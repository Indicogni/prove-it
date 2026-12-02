<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds `hn : 0 < n` to `mutual_exclusion`: a ring with one writer has nobody to exclude.

Fails the overlay rule and the statement lock: `mutual_exclusion` no longer states what the interface states. The proof never needed `hn`, so the extra hypothesis only weakens the promise.

lesson: 26-05
