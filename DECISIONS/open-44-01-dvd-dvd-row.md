<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44-01 `Dvd.dvd` needs a construct row at 44-01

Status: open, not blocking on its own (the 44-01 items are refused by check 12 until `DECISIONS/open-44-requests.md` §1 lands anyway); it joins §1 when that row is promoted. Recorded 2026-12-08 by the 44-01 lesson builder.

## Evidence

`./prove check 44-01-ex2m --reference` on the repository, after `./prove dev facts --only 44`:

```text
goal not met: expected pass, got 4 failed checks
  policy: `Dvd.dvd` is a real library name, but it is not introduced in the course yet, so it cannot be used here; write it from what the course has introduced (line 20, DvdHyps.dvdHyps)
```

The reference (`solutions/chapters/44-writing-tactics/exercises/01-ex2m-count-the-divisibility-hypotheses/DvdHyps.lean`) tests each binder type with `t.isAppOfArity ``Dvd.dvd 4`. The name quotation counts as a use of the constant `Dvd.dvd` (as `And.left` does at 44-02, §1 of the chapter request). No row of `generated/schedule.constructs.json` lists `Dvd.dvd`: the spine teaches `∣` as notation (03-04), and 43-01 shows `Dvd.dvd` only in a pinned `#check` card (`chapters/43-macros/demos/CheckCards.lean`), with no row.

On a scratch copy with `search = true` and a row for ``` ``n ```, the same reference passes every check ("goal met: pass … constructs within the 44-01 policy").

## What the chapter does now

44-01's front matter equals `chapter.json` and does not list `Dvd.dvd` (the lead owns `chapter.json`). The lesson shows `Dvd.dvd` in pinned output only (`demos/DvdAsData.lean`) and in prose as a code span. The item ships unchanged; its check-12 refusal is recorded in `AUDIT-LOG/44.md` with the §1 refusals.

## Request (integrator)

Add `Dvd.dvd` to the 44-01 row of §1 (and to 44-01's `constructs` in `chapter.json` and the lesson front matter, in one change), with a registry entry whose `#check` card can be `chapters/43-macros/demos/CheckCards.lean` (it pins `Dvd.dvd.{u_1} {α : Type u_1} [self : Dvd α] : α → α → Prop`). If 43-01 prefers to own the row (it introduces the name in its `#check` card), a 43-01 row serves 44-01 as well.

## Integrator resolution (Mastery fixes, 2026-12-09)

Landed: `Dvd.dvd` at 44-01 (registry entry with a `#check` demo); 44-01's `constructs` lists it. `44-01-ex2m --reference`: goal met.
