<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 The term `rfl` is refused with a message that does not point to `by rfl`

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner for the message; integrator for a registry row). Not blocking. Recorded 2026-12-01 by the chapter 09 fixer, round 1.

## Evidence

In `09-02-ex2m` (`exercises/02-ex2m-the-finder-that-always-answers/`), a learner who writes `have h1 := h 4 1 rfl` gets a policy line saying that `rfl` is not introduced in the course yet, while `have h1 := h 4 1 (by rfl)` passes: the tactic `rfl` is registered, the term `rfl` (the constant `rfl`) is not. The message names the constant and gives no hint that the tactic form is available.

## What the chapter does now

`HINTS.md`, 09-02-ex2m hint 2, tells the learner to write `(by rfl)` and says why the bare term is refused.

## Request

Either register the constant `rfl` at 01-05 with the tactic (integrator), or make check 12 add "write `by rfl`" when it refuses the constant `rfl` (engine).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved (message).** When check 12 refuses the term `rfl` (or `trivial`) and the tactic of that name is available, the line ends "; write `by rfl`, the tactic". The integrator's row for the term is separate.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
