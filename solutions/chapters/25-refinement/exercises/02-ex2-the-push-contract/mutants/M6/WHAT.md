<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
On an empty buffer, writes the item into slot 0 and leaves `head` where it was, as if an empty buffer always started at the front of the array: when `head` is not 0, `view` reads a stale slot instead of the item.
lesson: 25-02
