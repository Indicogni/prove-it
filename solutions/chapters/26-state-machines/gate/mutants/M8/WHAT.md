<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Defines `Inv s` as "some run reaches `s`": that is exactly the set of states the protocol can be in, so it has to be the right invariant. Every theorem is proved, with the real invariant hidden in a helper.

Fails only the vocabulary check (`Inv` may not use `Reachable`). The helper shows why the rename buys nothing: `inv_agreement` still needs the stronger statement, proved by its own induction.

lesson: 26-03
