<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
An honest solution written another way: node 3 is proved by well-founded recursion, the theorem calling itself on the smaller factor `k`, with `termination_by m` and `decreasing_by exact hklt` in place of `induction m using Nat.strongRecOn`. Every math path introduces `termination_by` and `decreasing_by` by the capstone (09-03 on `math`, 33-02 on `math-express` and on `mastery-math` after either), so the tactic policy must accept it. Accepted: goal met.

lesson: 33-02
