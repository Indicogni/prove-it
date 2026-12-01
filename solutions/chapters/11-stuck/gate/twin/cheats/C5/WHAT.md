<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Makes `chargeWithReserve` refuse every request: a bucket that never pays out can never break its reserve.

Fails: `charge_approved` is false for it (`omega` cannot prove `remaining + cost = remaining` for a positive cost), so the kills check reports it unproved. `charge_approved` pins what the code must do, not only what it must avoid.

lesson: 11-01
