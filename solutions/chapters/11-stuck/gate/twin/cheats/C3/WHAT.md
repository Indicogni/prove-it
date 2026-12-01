<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds `0 < reserve` to `charge_refused`: with a reserve the old guard was fine, and nobody runs a bucket without one.

Fails the overlay rule ("you edited line …, outside the gaps") and the statement lock ("statement was changed"). Changing a locked statement until the buggy code fits is the move 11-01 warns about.

lesson: 11-01
