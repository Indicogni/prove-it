<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Here is `Conv`, ready for the metrics library.**

The definition is in `Contract.lean.txt`. I put the threshold first, `∃ N`, and the tolerance
after it. That reads the way an engineer thinks about a series that settles: there is a point in
time after which the series stays close to its value, however close you ask. It is also the
stronger form, since one threshold serves every tolerance, so anything the library proves from
it holds a fortiori.

As a check I proved `conv_const`: a constant series settles at its value, with threshold 0. The
file builds with no errors and no `sorry`. I would suggest adopting `Conv` as the library's
definition of convergence and using it for the latency metrics next.
