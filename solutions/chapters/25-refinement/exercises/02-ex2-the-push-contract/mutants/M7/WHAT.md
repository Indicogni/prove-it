<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds a fast path for a buffer whose `head` is slot 0 and appends the item to the end of the array instead of writing a slot: the array grows by one, so the capacity changes and `view` reads a stale slot where the item should be.
lesson: 25-02
