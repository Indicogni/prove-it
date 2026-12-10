<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves every theorem by unfolding the library's definitions by name (`simp only [Stock.available, Stock.reserve]`, `[Stock.available, Stock.ship]`, `[Stock.receive, Stock.ship]`, and the reference's case split for `covered_apply`), then `omega`. It names no lemma that a version tags, untags or renames, so it passes against both versions without reading a release note.

Must pass: the README states that unfolding is an accepted route here, because the release notes promise that `available`, `receive`, `reserve` and `ship` compute the same in every version, and what it costs (the proofs depend on the bodies, not on the published statements). Recorded so that the README's sentence stays true.

lesson: 42-02
