<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-00-st · model answer

`obtain ⟨k, hk⟩ := d` removes `d` and adds its two parts: the number `k : Nat` and the proof `hk : 0 < k`. Everywhere the goal mentioned `d`, it now shows the pair `⟨k, hk⟩`, so `d.val` became `⟨k, hk⟩.val`. That is `k` by computation, and the residue's number is `n % k`, so `show n % k + 1 ≤ k` is accepted. `Nat.mod_lt n hk` proves `n % k < k`, which for natural numbers is the same statement, so `exact` closes the goal. The proof used `hk`, the proof part of the divisor; nothing checked positivity again.
