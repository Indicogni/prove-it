<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22-02 Requests from lesson 22-02

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §1 applied by the integrator on 2026-12-02 (see the end of this file); §2 and §3 for the engine owner; §4 for the site owner; §5 for the lead. None of the open parts is blocking. Recorded 2026-12-02 by the 22-02 lesson builder.

## 1. Placement of M20 at 22-02 (blocking for the build, one line)

**Evidence.** `node site/build.mjs`:

```text
error    chapters/22-hoare-triples/lessons/02-hoare-triples-and-weakest-preconditions.md:45  misc=M20 is tested here, but site/misconceptions/M20.json has no placement for 22-02; add { "lesson": "22-02", "note": "revisit" } (or "preview") there and in chapter.json
```

**What the lesson does now.** Commit a's distractor "That Lean has a bug: the postcondition is false for real payments" carries `misc=M20`, as the brief asks. 22-03 reports the same error for M20 (and M96).

**Request.** Add `{ "lesson": "22-02", "note": "revisit" }` to `site/misconceptions/M20.json` and `{ "id": "M20", "note": "revisit" }` to the 22-02 entry of `chapter.json` `misconceptions`. If the placement is refused, the lesson switches the distractor to a new local tag; say so here.

**Also applied (tell the lead).** One local tag appended to `chapter.json` `local_tags`, as the shared notes allow: `nat-total-negative` (22-02), used by commit b's distractor "None: a subtraction in the program could take the total below zero". It replaces `M51`, which would have needed a placement too. The 22-02 tags `wp-forward` and `wp-strongest` are not used by a commit: both commit slots are taken by the brief's M60 and M75 commits. The fold "why does wp run backward" and the paragraph on "Weakest means largest" teach their truths.

## 2. `witness_applies` through a structure projection (engine, not blocking)

Same gap as `DECISIONS/open-22-witness-applies-projection.md` (gate builder); one more item for its list. `22-02-ex2`'s witness `checkout_bound_witness` starts with the supplied line `apply checkout_bound.holds 10 order receipt`, so its head constant is `ShippingTotal.Triple.holds`. `./prove dev gen --check` also refuses the projection as a value:

```text
problem: chapters/22-hoare-triples/exercises/02-ex2-shipping-total/check.toml: `witness_applies.checkout_bound_witness` must name a theorem in `locked`, found `Triple.holds`
```

The item ships without `witness_applies` (its `check.toml` comment says why); the supplied `apply` line, outside the GAPs, ties the witness to the theorem. Restore: add `witness_applies = { checkout_bound_witness = "checkout_bound" }` when the request lands. (`22-02-ex2m`'s witness applies `wp_assign_weakest` directly and keeps its `witness_applies`.)

## 3. Browser versions of chapter 22 starters exceed the link limit (engine or integrator, not blocking for the lesson)

**Evidence.** `./prove dev gen --check`:

```text
problem: chapters/22-hoare-triples/exercises/02-ex2-shipping-total/ShippingTotal.lean: the browser version is 6152 characters, over the 6000 a link carries
```

22-03's starters report the same (6613 to 7255 characters). Blocks L and H of `demos/TinyLang.lean`, which every file must copy verbatim, are 4380 characters before a line of the exercise; block W adds more. `ShippingTotal.lean`'s own part is already cut to bare doc comments; `RefundCap.lean` and `Preimage.lean` fit.

**Request.** One of: raise `Live.maxCode` for items whose supplied text is a chapter's canonical block; or leave chapter 22 out of `browserVersions` (no 22 lesson is on Essentials; the software path lists them); or let the browser version replace the proofs of supplied theorems with `sorry` (they are supplied text, and the link is ungraded).

## 4. Proof Theater on one declaration (site, not blocking)

**Evidence.** `:::lab proof-theater model=22-hoare-triples/examples/ChargeCapped` shows every declaration of the file: `wp_sound`, `triple_of_wp` and `seq_rule` from the copied blocks come before `charge_capped`, the proof the lesson is about; the build warns that ten steps of `wp_sound` show goals longer than 12 lines.

**What the lesson does now.** The lab caption and intro say to scroll to `charge_capped`, the last proof.

**Request.** Accept `model=<key>#<decl>` in `:::lab proof-theater` (as `:::tree` already does through `statesDecl`), showing only that declaration's steps.

## 5. Observation: a single-line GAP answer that keeps its marker (engine, for information)

In the learner walk of `22-02-ex2m`, leaving ` -- GAP` on a one-line answer (`exact h.holds 1 s (f s) hP rfl -- GAP`, or `decide -- GAP`) prints "starter state not as expected: expected sorry wp_assign_weakest wp_assign_weakest_witness, got pass", while the same marker on one line of a multi-line answer prints "g1 still has its GAP marker; delete it when you have written your answer." Both refuse the item; the first message may puzzle a learner.

**Chapter applied (§1), 2026-12-02, chapter 22 integrator.** `{ "lesson": "22-02", "note": "revisit" }` added to `site/misconceptions/M20.json` and `{ "id": "M20", "note": "revisit" }` to 22-02's `misconceptions` in `chapter.json`; the build reports no 22-02 error. §2 to §4 are still open. Until §4 lands, the lab text of 22-02, 22-03 and 22-04 tells the reader to pick the lesson's proof in the theater's declaration menu (the live theater opens at the first declaration with steps: `wp_sound` in 22-02 and 22-03, `bsearch` in 22-04). **Observation for §4 (site):** in 22-04 the menu also lists `_eval`, the `(by decide)` arguments of the `#eval` lines anchored `r1` and `u1` in `examples/BsearchComplete.lean`; a theater could leave out `#eval` declarations.

## Site owner, 2026-12-02 (branch round): resolution

§4 landed: `:::lab proof-theater model=<key>#<decl>` (and `lab_model` with `#<decl>`); the lab opens on that declaration and scrolls the source pane to it when the menu changes. 22-02 uses `#charge_capped`, 22-03 `#retry_exact`, 22-04 `#bsearch_complete`; the "pick the last entry" sentences are gone. The declaration menu and counter keep Lean names in their case.

## Engine owner resolution (branch fixes, 2026-12-02)

- §3: `./prove dev gen` no longer reports a browser version over 6,000 characters as a problem: the entry in `generated/live.json` loads the raw file with `#url=` from `site.json` `repo_raw` (AUTHORING §10.6), or is skipped with a note when there is none.
- §2: see open-22-witness-applies-projection.md. §5: see open-21-02-one-line-marker.md.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 and §3 done (2026-12-02). No engine item open (§4 is the site's, §5 the lead's).
