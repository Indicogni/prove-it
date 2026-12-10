<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `distinct` for the dashboard, in `Distinct.lean`.

`distinct` is the length of what the receiver's own `dedup` keeps, so the dashboard can never count an event the receiver dropped, or miss one it kept. `distinct_eq` then holds by definition. `distinct_le` follows from two short inductions: taking every copy of one event out of a log never makes it longer (`length_remove_le`), so neither does `dedup` (`length_dedup_le`).

No `sorry`, no declared axiom; every proof rests on the standard axioms.
