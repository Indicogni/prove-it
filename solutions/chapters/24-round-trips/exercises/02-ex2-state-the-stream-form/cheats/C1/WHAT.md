<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Caps the payload at 4 bytes instead of 65536: every sampled pair still fits, so every wrong version is still rejected on the samples.

Refused by the hidden check `streamRoundTrip_full`, which asks the statement for a symbolic payload below 65536 bytes and a symbolic rest (review round 1).

lesson: 24-02
