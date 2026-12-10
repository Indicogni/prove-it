<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Removes only dead `have` bindings (the `letE` whose `nonDep` flag is set), not dead `let` bindings: `let _x : 0 < n := h` still counts as a use of `h`.

lesson: 44-02
