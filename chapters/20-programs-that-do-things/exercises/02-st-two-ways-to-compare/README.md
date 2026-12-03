---
id: 20-02-st
tier: read-state
minutes: 6
lesson: 20-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two ways to compare

An API gateway, the service that receives every request first and passes it on, refuses any request whose key is on a revocation list. A teammate's key type, `ApiKey`, says `deriving BEq, DecidableEq`, and their proof that a key the check lets through is not revoked would not build. Before you change anything, ask Lean what each key type's `==` is.

1. Open `chapters/20-programs-that-do-things/exercises/02-st-two-ways-to-compare/TwoWaysToCompare.lean`. Under the definition of `FixedKey`, add three lines of your own:

   ```lean
   #synth BEq ApiKey
   #synth LawfulBEq ApiKey
   #synth BEq FixedKey
   ```

   Put the cursor on each line and read what the Infoview prints: the name of the instance Lean found, or a message that it found none.
2. Answer the four questions in `ANSWERS.toml`, in the same folder. `#synth` prints instance names without the namespace; write them as printed.
3. Delete the three lines: outside the GAP region, the file must stay as shipped.
4. Prove `not_mem_of_not_revoked` about `FixedKey`: if the check says `false`, the key is not on the list. Assume it is on the list, and show that the check would then say `true`, which clashes with `h`. The lemma of lesson 20-02 that states `contains` and `∈` as an `↔` gives the `true`.

A witness, supplied, applies the theorem to a list that revokes key 3.

Done when: `./prove check 20-02-st` prints "goal met: pass".
