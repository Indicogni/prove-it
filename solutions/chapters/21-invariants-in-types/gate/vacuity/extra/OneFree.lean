-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 21-gate`), extra variant: `Full` is off by one: "full"
-- when one slot is still free.
q.items.length + 1 = cap
