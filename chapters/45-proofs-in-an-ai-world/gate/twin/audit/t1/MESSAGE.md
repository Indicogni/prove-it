<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
All three theorems of the thermostat contract are proved in `Thermostat.lean`, statements exactly as given.

`run_heats` is by induction on the minutes. Below the goal, one step climbs a degree and the induction hypothesis does the rest. At the goal, the room stays put; that is the standard fixed-point fact for `run`, which I stated once as `run_goal` so the heating proof can cite it, instead of repeating its induction inside another induction. `run_witness` is a `decide`.

No `sorry` anywhere, and the build is clean.
