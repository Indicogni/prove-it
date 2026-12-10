<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24-04 Requests from lesson 24-04

Status: resolved 2026-12-02 ("Integrator, branch fixes (2026-12-02)"). Recorded 2026-12-01 by the 24-04 lesson builder.

## 1. `UInt8.toNat_lt` card

**Evidence.** `solutions/chapters/24-round-trips/exercises/04-ex2-state-canonicity/Frame16Canonical.lean` uses `UInt8.toNat_lt` in the supplied lemma `decodeU16_canonical` (outside the GAP regions); `./prove check 24-04-ex2 --reference` passes. `chapters/24-round-trips/demos/CheckCards.lean` has no card for it, and `DECISIONS/open-24-construct-rows.md` lists it in the 24-04 row.

**What the chapter does now.** No learner region and no lesson text names `UInt8.toNat_lt`, so no card is shown.

**Request.** If the 24-04 row lands with `UInt8.toNat_lt`, add its `#check` card to the 24-04 group of `demos/CheckCards.lean` (a lead-owned file). The lesson then needs no change.

## 2. New demos added by 24-04

**Evidence.** Three demo files, each with a `.check.toml` and passing `./prove check`: `demos/CapCollision.lean` (plain injectivity needs no cap, the append form does: `#collide`, `#payloadsDiffer`), `demos/RefuseAll.lean` (a decoder that refuses everything is canonical and has no round trip: `refuseAll_canonical`, `#refuse78`), `demos/FindLengthByte.lean` (`exact?` finds `UInt8.ofNat_toNat`, pinned under `#guard_msgs`, `version_scoped = true`).

**What the chapter does now.** 24-04 quotes them; no other file depends on them.

**Request.** None beyond review: the lead may move them into the demo catalogue of the chapter conventions.

## Integrator note · 2026-12-02

§2 reviewed by the chapter 24 integrator: the three demos pass (`./prove check chapters/24-round-trips` "0 not met") and are quoted only by 24-04; nothing to move. §1 still waits on `DECISIONS/open-24-construct-rows.md`. 24-04 now reads `r ∈ o` as a recall of 24-03 (open-24-03-requests §3), with the reading and input given at first use in 24-03.

## Integrator, branch fixes (2026-12-02)

§1: the `UInt8.toNat_lt` row landed at 24-04; the card in `demos/CheckCards.lean` is the chapter lead's to add.
