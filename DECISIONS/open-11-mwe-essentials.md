<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 The minimal working example is invisible on the Essentials path

Status: resolved 2026-12-01 by the owner (DECISIONS/0006 #13). Not blocking for §16.2. Recorded 2026-12-01 by the chapter 11 fixer, round 1.

## Evidence

CURRICULUM.md's note for 11-06 asks for an Essentials MWE card or drill, since 11-06 (where the minimal working example is taught) is on the core paths only. Lessons 11-01 to 11-03, the Essentials part of chapter 11, mention no MWE, and no card in `drills/CARDS.md` from those lessons covers it (reviewer finding, fixer round 1).

## What the chapter does now

- `chapters/11-stuck/CONCEPTS.md`, under 11-03, has "More from the lesson: asking for help with a minimal working example": a four-step recipe and the live link of `demos/RefundMwe.lean` (`{{live 11-stuck/demos/RefundMwe}}`).
- Lesson 11-03's PRACTICE points Essentials learners to that section.

## Request

Either schedule an Essentials MWE card (for example `11-03-c`, if the card rule allows a third card, or a drill row in `drills/`), or move a short MWE section into 11-03 itself, with the 11-03 REASON budget in mind (1,200 core words). The chapter can supply the text from CONCEPTS once the owner picks the place.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #13).** The places CURRICULUM already names stand: the reference page's "how to ask for help" card (§10.1), linked from 11-03's PRACTICE, and the drill rep of §4.13 (Phase 4). No third card (§3.1) and no new 11-03 section. The site owner builds the card from the recipe in `CONCEPTS.md`; until it exists, 11-03's PRACTICE keeps pointing to `CONCEPTS.md`. CURRICULUM's 11-06 note now names the link from 11-03.
