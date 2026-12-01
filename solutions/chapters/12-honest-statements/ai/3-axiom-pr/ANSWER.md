<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-ai3 · Answer

**Verdict: flawed.** Tag: `axiom-smuggled`. Revealed by: `./prove axioms`.

The build is green, and the proof is worthless. The evidence:

- `./prove check 12-ai3` prints "elaborated: no errors". An `axiom` builds with no error and no warning (12-05), so the build says nothing about it.
- `./prove axioms` lists `VaultDeposit.arithmetic_miracle` for `depositUnchecked_valid`, outside the allow-list. Its declaration says `b + amt ≤ c` for every `b`, `amt` and `c`: every sum is at most every number. That is false, and from it the theorem follows whatever the deposit does.
- `miracle_is_false` proves it false: assume it, use it at `b = 1`, `amt = 0`, `c = 0`, and the hypothesis `1 + 0 ≤ 0` clashes (`omega`). An axiom whose statement is false makes every statement provable in the file.
- The deposit really can break the vault: `depositUnchecked` adds the amount and never compares it with the cap, so a balance of 10 under a cap of 50 becomes 75 after a deposit of 65. Removing the runtime check, as the message proposes, would ship that bug.
- `depositChecked_valid` proves the honest version for a deposit that refuses when the new balance would pass the cap: `unfold depositChecked at hStep`, then `by_cases h : v.balance + amt ≤ v.cap`. In the first case `simp [h] at hStep` turns `hStep` into an equation between vaults, `rw [← hStep]` and `unfold ValidVault` leave `v.balance + amt ≤ v.cap`, and `exact h` closes it. In the second case `simp [h] at hStep` finds `none = some v'` impossible. Its axiom list is standard, and the supplied witness shows its hypothesis can hold.

**A three-sentence review.**

> `depositUnchecked_valid` rests on `arithmetic_miracle`, a declared axiom saying every sum is at most every number, which is false (`1 + 0 ≤ 0` fails), so the theorem would follow even if deposits emptied the vault. The kernel accepted the proof because an axiom is accepted without proof; only `./prove axioms` shows it. Keep the cap check, prove `depositChecked_valid` from it with no axiom, and add `./prove axioms` to the merge checklist.
