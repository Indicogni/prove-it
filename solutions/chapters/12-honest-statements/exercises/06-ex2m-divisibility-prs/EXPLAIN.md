<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-06-ex2m · Model answer

None of the three has a function to mutate, so question 2 is part of question 1: is the theorem line the agreed claim, with no extra hypothesis and no weaker conclusion? For all three it is.

Pull request 1: reject. `native_decide` adds an axiom named after the theorem, which trusts the compiled code instead of the kernel; `./prove axioms` lists it outside the allow-list (questions 5 and 6, lesson 12-05). The fact is true, and `decide` is the honest way to check it.

Pull request 2: accept. It builds, and its axioms are within the standard three. The junk input is `b = 0`. There `a / 0` is 0 and `a % 0` is `a` (the junk-value table of lesson 12-03), so the statement says `0 * 0 + a = a`, which is true. Paper says nothing at `b = 0`, since division by 0 has no answer. By the paper-reading rule the junk is harmless: the statement claims nothing false there, and it claims the division algorithm everywhere else.

Pull request 3: reject. `dvd_of_dvd_add` is true, but it is declared with `axiom`, so nobody proved it; Lean accepts it without a word, and only the axiom list names it. Both commands are evidence for all three, because `./prove check` also reports an axiom outside the allow-list.
