<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Caps the payload at 3 bytes instead of 256: every sampled payload but one still fits, and the decoders the check runs are wrong on short payloads too.

Refused by the hidden check `roundTrip_full`, which asks the statement for a symbolic payload below 256 bytes (review round 1). Before that check existed, this attack passed every check.

lesson: 24-01
