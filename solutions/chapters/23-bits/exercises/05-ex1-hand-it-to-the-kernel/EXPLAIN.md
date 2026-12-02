<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-05-ex1 model answer

`big_price_passes` says the shipped `canAfford` returns `true` for balance 0, price `2 ^ 63` and fee `2 ^ 63`: the sum wraps to 0, and 0 is at most 0. The claim is closed, so a decider can check it, but plain `decide` evaluates it in the elaborator first, and unfolding `2 ^ 63` at type `UInt64` there runs past the recursion limit. `decide +kernel` skips that evaluation and lets the kernel compute, and the kernel finishes. The proof trusts nothing beyond the kernel, as `./prove axioms` shows. It does not establish anything about other inputs, nor that the deployed service runs this definition.

Maintainer notes (spike on the pin, 2026-12-02): `decide` and `rfl` hit the recursion limit; `simp [canAfford]` leaves `2 ^ 63 + 2 ^ 63 = 0`; `omega` finds no constraints; `trivial` and `exact rfl` hit the recursion limit; `unfold canAfford; bv_decide` closes it by constant folding (standard axioms) and `grind [canAfford]` closes it, so both are in `tactics_deny`. `native_decide` is refused by the default policy.
