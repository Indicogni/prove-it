<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
The full contract guarded by "every event ID is below 1000000", a bound above every ID of the small logs. The 64-bit mutant survives, on the log whose IDs agree modulo 2 ^ 64 (master fixer: before that log and mutant, any guard above 65536 went unnoticed).

lesson: 12-04
