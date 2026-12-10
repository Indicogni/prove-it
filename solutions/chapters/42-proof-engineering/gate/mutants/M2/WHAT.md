<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps `Stock.ship_ship` in `two_shipments`: version 2 still accepts it, and a warning is not an error.

Fails: against version 3, which deletes the deprecated alias: unknown constant. Version 2's warning named the replacement, `ship_add`, one release before the name went away.

lesson: 42-04
