<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
On an empty buffer, writes the item and then moves `head` on by a whole lap, to `head + cap`: every read still wraps back to the right slot, so the queue looks right, but `head` is no longer a slot, and the next operation's square no longer applies.
lesson: 25-02
