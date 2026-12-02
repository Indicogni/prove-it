<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves the compiler correct only on the empty stack, `exec env (compile e) [] = some [eval env e]`, because a rule always starts on an empty stack in production.

lesson: 08-04
