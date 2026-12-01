<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-04-ex2 · Model answer

`spec f` says that for every `s`, `60 * (f s).1 + (f s).2 = s` and `(f s).2 < 60`: the pair puts `s` back together, and the leftover is less than a minute. Division with remainder says exactly one pair of natural numbers does both, so the statement pins down the answer without saying how to compute it. The first clause alone accepts `(0, s)`, which puts every second in the leftover; the bound rejects it at any `s` of 60 or more. Every other wrong version the check tried breaks the first clause. The proof does not establish anything about hours, negative times, or the `Nat` arithmetic of the deployed code.
