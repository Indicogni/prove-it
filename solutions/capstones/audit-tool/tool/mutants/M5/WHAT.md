<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Never sets the probe's own limit: on a hypothesis `simp_all` rewrites forever, Lean's recursion limit stops the probe first (about 528 thousand heartbeats on the pin, still well under a second), and the report says "no contradiction found" where it should say the probe gave up.

lesson: 42-01
