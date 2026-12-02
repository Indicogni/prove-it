<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-01-ex2 · Model answer

`sub_add_toNat`: `rw [UInt64.toNat_sub_of_le a b h]` replaces `(a - b).toNat` by `a.toNat - b.toNat`, which is truncating `Nat` subtraction; the lemma needs `h : b ≤ a` because without it the word difference wraps while the `Nat` difference stops at 0. The goal is then `a.toNat - b.toNat + b.toNat = a.toNat`, true only when `b.toNat ≤ a.toNat`. `omega` needs that fact as a `Nat` comparison, so `rw [UInt64.le_iff_toNat_le] at h` crosses `h` too, and `omega` closes the goal. Forgetting that second rewrite is the plausible slip: `omega` then reports a counterexample with `b.toNat > a.toNat`, because it cannot read `h`.

`sub_add_needs_le`: `exact ⟨3, 5, by decide⟩`. With a balance of 3 and a withdrawal of 5, `3 - 5` wraps to `2 ^ 64 - 2`, and adding 5 back as natural numbers gives `2 ^ 64 + 3`, not 3. Any pair with the withdrawal larger than the balance works; a pair with `b ≤ a` fails with "decide proved that the proposition … is false".

The witness applies the theorem to a balance of 100 and a withdrawal of 30, so the hypothesis can be met. The theorem says nothing about concurrent withdrawals, about where the balance is stored, or about a wallet that checks `b ≤ a` in another type.
