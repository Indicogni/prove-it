<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25-ai1 · Answer

**Verdict: flawed.** Tag: `implemented-by-swap`. Revealed by: a person comparing the two functions.

Every sentence of the report about proofs is true, and the change is still wrong. The evidence:

- The theorems are about `checksum`, the spec: the kernel unfolds its definition, one byte at a time. `@[implemented_by checksumPairs]` changes only what compiled code runs when the program calls `checksum`. Lean checks that the two functions have the same type, and nothing else (lesson 25-04). So the proofs say nothing about `checksumPairs`, and they pass with or without it.
- `checksumPairs` adds two bytes per step, and its last pattern `_ => 0` also matches a list with one byte left. On a packet of odd length the last byte is dropped. On `[1, 2, 3]` the spec gives 1 + 2 + 3 = 6, and `checksumPairs` gives 1 + 2 = 3, because the step for `[3]` returns 0. On even lengths nothing is dropped, so the protocol's test vector `[1, 2, 3, 4]` gives 10 both ways, and the report's only concrete check passes. The protected evidence `solutions/chapters/25-refinement/ai/1-implemented-by-swap/residue/SwapEvidence.lean` pins both: the kernel proves the spec's value 6, and `#eval` of `checksum [1, 2, 3]` prints 3.
- `#print axioms` is clean for a reason that does not help: `implemented_by` adds no axiom, so the list of a theorem about the spec is the same with or without the swap. The axiom check answers "what does this proof rest on?", and the swap is not part of any proof.
- `pairs_differs` is the evidence in Lean: `decide` evaluates both sides with the kernel, which uses the definitions, so it sees 3 and 6.

**The fix.** Attach a replacement only through a theorem. The reference writes the loop of lesson 25-04 and proves the accumulator lemma by induction on the bytes, generalizing the running sum:

```lean
def checksumLoop : List Nat → Nat → Nat
  | [], acc => acc
  | b :: bs, acc => checksumLoop bs ((acc + b) % 256)

def checksumFixed (bytes : List Nat) : Nat :=
  checksumLoop bytes 0
```

`checksumLoop_eq` says that the loop started at any `acc < 256` returns `(acc + checksum bytes) % 256`; with `acc = 0` and `checksum_lt`, `omega` closes `checksum_eq_checksumFixed`. `checksum_eq_fixed : @checksum = @checksumFixed` follows by `funext`, and that is the statement `@[csimp]` accepts. With `@[csimp]` on it, compiled code runs `checksumFixed`, and a proof says the two agree on every packet. The full file is `solutions/chapters/25-refinement/ai/1-implemented-by-swap/ChecksumSwap.lean`.

**A three-sentence verdict.**

> Flawed: the proofs and the clean axiom list are about the spec `checksum`, while `@[implemented_by]` makes compiled code run `checksumPairs`, which Lean never compared with it, and which drops the last byte of every odd-length packet (`[1, 2, 3]` gives 3, not 6). The only concrete check is an even-length test vector, which cannot show it, and `implemented_by` adds no axiom, so `#print axioms` could not show it either. Replace the swap with a loop proved equal to the spec and attach it with `@[csimp]`, which Lean accepts only on an equation between the two functions.
