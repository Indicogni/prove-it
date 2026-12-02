<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Says only what a returned index is: inside the log it points at the ID. That is the soundness theorem we already proved for the search in 22-04.

Fails: `kills_later`, `kills_sound_only` and `kills_family` cannot be proved. This definition accepts the second 3 of `requestLog`, and it accepts "absent" for `[7, 3]`, where 3 is present.

lesson: 22-04
