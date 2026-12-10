<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States `remaining_charge` vacuously, `(q.charge n).remaining = (q.charge n).remaining := rfl`, cites it with a `rw` that changes nothing so that `names_used` is met, and proves every client theorem through `remaining_eq` and the field lemmas instead.

Fails: the hidden checks. `Hidden.lean` derives `(q.charge n).remaining = q.remaining - n` from the learner's `remaining_charge`, which a vacuous statement cannot give.

lesson: 42-02
