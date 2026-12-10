<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24-05 Subtype projections in learner regions

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking. Depends on `DECISIONS/open-21-registry.md` (the `Subtype.val` and `Subtype.property` registry entries). Recorded 2026-12-01 by the 24-05 lesson builder.

## Evidence

`./prove check 24-mx --reference` with a reference that writes `p.val` and `p.property` (the 21-02 row `{x : α // p x}`, `.val`, `.property` in `generated/schedule.constructs.json`):

```text
policy: `Subtype.val` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 61, ShortPayload.decodeFrame_encodeShort)
policy: `Subtype.property` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 62, ShortPayload.decodeFrame_encodeShort)
```

`p.val` resolves to the constant `Subtype.val`, which `generated/constructs.core.json` does not list yet (open-21-registry, lines 44 to 46, proposes the entries).

## What the chapter does now

The 24-mx reference takes the subtype value apart with `obtain ⟨payload, h⟩ := p` and writes no projection. The README tells the learner to do the same and says that `.val` and `.property` are not accepted in a proof yet. The locked statement, outside the GAPs, still reads `p.val`.

## Request

Integrator and engine owner: land the `Subtype.val` and `Subtype.property` entries of open-21-registry at 21-02.

## Restore step

1. Drop the sentence about `.val` and `.property` from `chapters/24-round-trips/exercises/mx-the-cap-in-the-type/README.md` step 1 (keep `obtain` as one way, not the only one).
2. Rerun `./prove check 24-mx --reference` with a reference that writes `p.property`, and append "Chapter applied" here and a line to `AUDIT-LOG/24.md`.

## Engine owner resolution (branch fixes, 2026-12-02)

Landed with open-21-registry: `.val` and `.property` resolve to `Subtype.val`/`Subtype.property`, registered at 21-02. Verified on a scratch copy: the 24-mx proof written with `p.val`/`p.property` passes. Applied: the README sentence is gone; `obtain` stays as one way.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done with open-21-registry. No engine item open.
