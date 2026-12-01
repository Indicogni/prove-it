<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Makes `admitCar` return `cars`: a garage that never changes its count can never overflow, so `admitCar_le` holds.

Fails: `admitCar_room` is false for it (`omega` cannot prove `cars = cars + 1`), so the kills check reports it unproved. `admitCar_room` pins what the code must do, not only what it must avoid.

lesson: 11-01
