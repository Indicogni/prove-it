---
id: 21-02-ex2
tier: core
minutes: 8
lesson: 21-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parse a port

The edge service reads its listening port from its config with the smart constructor `Port.parse?`, supplied in the file. Prove three facts that make the parser safe to rely on.

1. `port_eq` (GAP `g1`): two ports with the same number are the same port.
2. `parse_roundtrip` (GAP `g2`): parsing a port's own number gives the port back.
3. `parse_injective` (GAP `g3`): two numbers that parse to the same port are equal.

For the last one, a helper lemma helps: state it in the `helpers` region, prove it there, and use it twice. Lesson 21-02's lab proves one that fits.

The file is `chapters/21-invariants-in-types/exercises/02-ex2-parse-a-port/PortRoundTrip.lean`.

Done when: `./prove check 21-02-ex2` prints "goal met: pass".
