<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Stores event IDs as 64-bit integers: two IDs that agree modulo 2 ^ 64 are taken for one event, so an event with a large ID is dropped as a redelivery of another.

lesson: 12-03
