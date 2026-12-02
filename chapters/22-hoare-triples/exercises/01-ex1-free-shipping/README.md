---
id: 22-01-ex1
tier: warm-up
minutes: 5
lesson: 22-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Free shipping

A shop charges 499 cents for shipping, and nothing when the subtotal is at least 5000 cents. The total is the subtotal plus shipping. The state of the checkout is a `Cart` with three fields, all in cents: `subtotal`, `shipping` and `total`.

1. Open `chapters/22-hoare-triples/exercises/01-ex1-free-shipping/FreeShipping.lean`. The language of lesson 22-01 (`readAt`, `Cmd`, `exec`) is at the top, as in `demos/TinyLang.lean`.
2. In GAP `s1`, write `checkout` as a `Cmd Cart`: a `Cmd.seq` whose first part is a `Cmd.ite` on the subtotal that sets `shipping` in each branch, and whose second part is a `Cmd.assign` that sets `total`. Write each constructor in full (`Cmd.seq`, not `.seq`), as `charge` does.
3. In GAPs `g1` and `g2`, prove the two locked runs. Each one is a closed claim about one start state, so Lean can run the program inside the proof.
4. Delete each `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

Hidden checks also run `checkout` on carts of exactly 5000 and 4999 cents, and on a cart whose `shipping` field holds a leftover value.

Done when: `./prove check 22-01-ex1` prints "goal met: pass".
