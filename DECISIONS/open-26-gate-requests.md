<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-gate Requests from the chapter 26 gate builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1, §2). Not blocking: each section names the workaround the gate
ships with. Recorded 2026-12-01 by the chapter 26 gate builder.

## 1. `dev vacuity`: an object-listing variant when the kills name no object (engine)

**Evidence.** `./prove dev vacuity 26-gate`, with kills `inv_start`, `inv_step` and
`inv_agreement` only (all quantified over every state), printed
"Inv  lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills`
statements)" and exits 1. The same happened for `26-gate-twin`. Neither item has a finite set of
reference objects: the invariant is about every state of a protocol with any number of replicas.

**What the gate does now.** Each gate names one reachable state (`allCommitted`,
`oneAppending`) and adds a locked kills theorem about it (`inv_all_committed`,
`ringInv_one_appending`); `solutions/…/vacuity/ListsObjects.lean` refutes the listing variant
through `inv_start`. The extra theorem is a fair requirement (the invariant must hold in a state
a run reaches), so the workaround can stay.

**Request.** Report the variant as "not applicable" (exit 0), as for objects defined after the
definition, when no non-negated kills statement names an object of the definition's argument type.

## 2. `scripts/ci/gate-attacks.mjs`: concurrent runs share one scratch folder (engine)

**Evidence.** `node scripts/ci/gate-attacks.mjs --only 26-gate` graded every attack (all 16
"ok", each "goal not met") and then crashed in cleanup:
`ENOTEMPTY: directory not empty, rmdir '…/.prove-out/scratch/gate-attacks/course'`. Other
builders ran the script at the same time, and every run uses `.prove-out/scratch/gate-attacks/`.

**What the gate does now.** Every attack was also run one by one on the builder's own scratch
copy (`./prove --root <scratch> check 26-gate`); the AUDIT-LOG entry records each verdict.

**Request.** Give each run its own scratch folder (for example with the process id), or take a
lock file. Not blocking.

## Integrator, branch fixes (2026-12-02)

§2: `gate-attacks.mjs` now runs exercise cheats (`solutions/…/exercises/<item>/cheats/<X>/`, graded under the item's README `id`) and judges an attack refused when any graded file of the part is not met.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved: when no non-negated kills statement names an object of the argument type, the listing variant is "not applicable" (exit 0).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 done (engine), §2 done (each `gate-attacks.mjs` run has its own folder). No engine item open.
