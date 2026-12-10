<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22-03 Requests from lesson 22-03 (loop invariants)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1 and §3; site owner: §2; chapter 22 lead: informed). None is blocking for 22-03's definition of done except §1, which makes `./prove dev gen --check` report problems for every 22-02 and 22-03 practice file. Recorded 2026-12-02 by the 22-03 lesson builder.

## 1. Browser versions over 6000 characters (engine)

**Evidence.** `./prove dev gen --check`:

```text
problem: chapters/22-hoare-triples/exercises/03-ex1-drain-the-queue/DrainQueue.lean: the browser version is 7255 characters, over the 6000 a link carries
problem: chapters/22-hoare-triples/exercises/03-ex2-count-sla-breaches/SlaBreaches.lean: the browser version is 6989 characters, over the 6000 a link carries
problem: chapters/22-hoare-triples/exercises/03-ex2m-triangular-numbers/Triangular.lean: the browser version is 6613 characters, over the 6000 a link carries
```

(22-02's `ShippingTotal.lean` and `Preimage.lean` report the same.) The chapter's rule copies blocks L, H and W of `demos/TinyLang.lean` verbatim into every file that needs them; those three blocks alone are 5616 characters, so no 22-03 item can fit under 6000 (`LiveLink.maxCode`).

**What the chapter does now.** Nothing: the blocks may not be trimmed, and the items are core practice on the software path, so `dev gen` must build a browser version for them.

**Request.** AUTHORING §10.6 already says "For long files, `#url=` points at the raw file in the course repository". Make `browserVersions` fall back to a `#url=` link (or skip with a note) above `maxCode` instead of reporting a problem.

## 2. Proof Theater opens at the first declaration (site)

**Evidence.** `generated/states/22-hoare-triples/examples/SearchSound.json` has `decl = SearchSound.wp_sound`: the file begins with the copied blocks, so the lab opens on `wp_sound`, and the learner must pick `SearchSound.search_sound` from the declaration menu (`site/assets/labs/proof-theater.js`, `decls[0]`). The build also warns about goals longer than 12 lines, all from the copied proofs and the first steps of `search_sound`.

**What the chapter does now.** The lab caption and intro tell the learner to pick `search_sound` in the menu.

**Request.** Accept `lab_model: <key>#<decl>` (and `:::lab proof-theater model=<key>#<decl>`, as `theaterData` resolution already allows elsewhere) and open the theater at that declaration; or open at the last declaration of an `examples/` file. 22-02 (`ChargeCapped`) has the same need.

## 3. `witness_applies` and `Triple.holds` (engine)

**Evidence.** With `witness_applies = { drain_done_witness = "drain_done" }` on `22-03-ex1`, `./prove check 22-03-ex1 --reference`:

```text
  witnesses: the witness `drain_done_witness` must apply `drain_done` to values and to proofs of its hypotheses, so that it shows those hypotheses can hold together (it is built from `DrainQueue.Triple.holds`); write it as `drain_done …` (line 177, drain_done_witness)
```

A witness for a triple is naturally `drain_done.holds fuel s s' hP hrun`: the head constant is the projection `Triple.holds`, applied to the theorem.

**What the chapter does now.** `22-03-ex1` and `22-03-st` keep the witness as supplied text outside the GAPs (the overlay rule locks it) and leave `witness_applies` unset. 22-02's `ShippingTotal` check.toml hits the same rule in `dev gen --check`.

**Request.** Let `witness_applies` accept a structure projection whose major argument is the named theorem (`Triple.holds thm …`).

## Site owner, 2026-12-02 (branch round): resolution

§2 landed with `open-22-02-requests.md` §4: 22-03's lab opens on `RetryInvariant.retry_exact`.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: see open-22-02-requests.md §3 (a `#url=` link above 6,000 characters). §3: see open-22-witness-applies-projection.md.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 and §3 done. No engine item open.
