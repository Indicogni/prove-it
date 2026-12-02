<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Refuses the item on a full buffer, as it should, but when `head` is slot 0 it also moves `head` on by a whole lap, to `cap`: every read still wraps back to the right slot, so the queue looks unchanged, but `head` is no longer a slot. A contract that excuses full buffers from keeping `Inv` lets it through.
lesson: 25-02
