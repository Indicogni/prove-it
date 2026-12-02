<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-02-st · model answer

On `ApiKey`, `#synth BEq ApiKey` prints `instBEqApiKey`, the instance `deriving BEq` wrote, and `#synth LawfulBEq ApiKey` fails: deriving `DecidableEq` next to `BEq` does not change which `==` the type uses, and nothing proves the derived one lawful. On `FixedKey`, `==` is `instBEqOfDecidableEq`, which comes with `instLawfulBEq`, so `deriving DecidableEq` alone is the one clause that does both. The proof assumes `hk : k ∈ revoked`, turns it into `revoked.contains k = true` with `List.contains_iff_mem.mpr`, rewrites `h` with it to get `true = false`, and `contradiction` closes the goal. The theorem says the check cannot miss a key that is on the list; it says nothing about whether the list is up to date.
