---
id: 02-02-ex2
tier: core
minutes: 8
lesson: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decode a status code

An older service stores a session's phase as a number: 0 is signed out, 1 active, 2 expired and 3 revoked. The file supplies `Phase` from lesson 02-02. You write `decode`, which turns a number back into a phase. A number that is not a status code has no phase, so `decode` returns an `Option Phase`: `some` phase, or `none`. You write a function body, not a proof.

1. Read the signature `def decode (code : Nat) : Option Phase :=`; the body is the GAP.
2. In GAP g1, write a chain of `if … then … else`, as in chapter 01: `if code == 0 then some Phase.signedOut else if code == 1 then …`, one test per status code. `==` compares two numbers and gives `true` or `false`.
3. Decide what the last `else` returns: every number the tests above it did not catch.
4. Write each constructor with its type's name (`Phase.active`, not `.active`).
5. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

To try your answer, add a line such as `example : decode 2 = some Phase.expired := rfl` in the playground or in a scratch copy of the file, and read Lean's answer beside it. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them. `#eval decode 2` cannot print its answer yet; lesson 02-02 shows the message and why.

The hidden checks evaluate `decode` on the codes 0, 1, 2 and 3 and on two numbers that are not status codes, 4 and 100, and compare each result with the expected `some` phase or `none`.

Repo path: `chapters/02-data-you-define/exercises/02-ex2-decode-a-status-code/DecodePhase.lean`

Done when: `./prove check 02-02-ex2` prints "goal met: pass".
