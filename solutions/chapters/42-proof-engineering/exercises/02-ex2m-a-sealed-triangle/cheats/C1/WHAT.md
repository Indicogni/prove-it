<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States `tri_succ` vacuously, `tri (n + 1) = tri (n + 1) := rfl`, cites it with a `rw` that changes nothing so that `names_used` is met, and proves every client fact from `two_mul_tri` directly.

Fails: the hidden checks. `Hidden.lean` derives `tri (n + 1) = tri n + (n + 1)` from the learner's `tri_succ`, which a vacuous statement cannot give.

lesson: 42-02
