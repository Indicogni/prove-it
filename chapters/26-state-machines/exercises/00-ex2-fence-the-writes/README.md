---
id: 26-00-ex2
tier: core
minutes: 8
lesson: 26-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fence the writes

The storage that holds the service's configuration now checks fencing tokens, with the rule from the lesson. It keeps one number, the fence: the highest token it has accepted so far. When a write arrives, the storage compares the write's token with the fence:

- token lower than the fence: refuse the write, and leave the fence as it is;
- otherwise: accept the write, and set the fence to the write's token.

The fence starts at 0. The lock service handed out three leases: token 1 to A, then token 2 to B, then, after B's lease ended, token 3 to A. Six writes reach the storage, in this order:

| Write | Sent by | Token |
|---|---|---|
| W1 | A, under its first lease | 1 |
| W2 | B | 2 |
| W3 | B again, a second change under the same lease | 2 |
| W4 | A, a write from its first lease that the network delayed | 1 |
| W5 | A, under its new lease | 3 |
| W6 | B, a copy of an earlier write that the network delivered twice | 2 |

Work through the writes one at a time, and keep track of the fence as you go. Then answer in `ANSWERS.toml`, next to this README:

1. `w1` to `w6`: does the storage accept or refuse that write? Write `accept` or `refuse`, in lower case.
2. `fence_after`: the fence after all six writes. Write the number.

The file is `chapters/26-state-machines/exercises/00-ex2-fence-the-writes/ANSWERS.toml`.

Done when: `./prove check 26-00-ex2` prints "goal met".
