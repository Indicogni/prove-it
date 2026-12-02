<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Agrees with the model only on byte strings shorter than 4: the wrong decoders already differ from the model on short inputs, so the samples cannot tell.

Refused twice: the vocabulary no longer offers `List.length` or `Nat`, and the hidden check `agrees_full` asks the statement for a symbolic byte string (review round 1). Before both changes, this attack, proved by case analysis on short byte strings without the helper, passed every check.

lesson: 24-05
