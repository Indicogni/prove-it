<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
`recipients` is in `Recipients.lean`. It counts the send list without building it: `countNew` makes the same pass as `addNew` and counts each subscriber the first time they come up.

`recipients_eq` comes from `length_addNew`, an induction on the list for every starting list: the pass adds as many subscribers as the count says. `recipients_le` comes from `countNew_le`.

No `sorry`, no declared axiom, standard axioms only.
