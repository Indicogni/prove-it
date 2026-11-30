# R3 — Lean 4 learning and usage landscape (survey as of 2026-11-29)

Scope: what exists, what a one-stop course must teach, where the free resources leave gaps, which facts need careful wording, and what breaks when we pin `leanprover/lean4:v4.36.0`.

Method: web search and fetch of primary pages (lean-lang.org, the reference manual release notes, project repos, arXiv), plus **local probes run on the pinned toolchain** (Lean 4.36.0, Mathlib tag `v4.36.0`). Probe files are in `/tmp/claude-1000/-home-romit-code-prove-it/34b57094-81f8-4cb9-b5b9-9ed5a8ac06c4/scratchpad/r3probe/` (T1–T5.lean). Confidence marks: **[P]** = primary source fetched, **[L]** = verified locally on 4.36.0, **[S]** = secondary or press source only, so check it again before printing it.

---

## 0. Headline findings (read these first)

1. **The program-verification layer is changing under us.** `mvcgen` (Std.Do) is **deprecated as of 4.35**. Its successor `vcgen` lives in `Std.WP` and is still **experimental** (it warns unless you set `set_option experimental.vcgen true`). `def` **contracts** (`requires` / `ensures` / `throws` / `given`, with automatic VC discharge) exist in 4.36, but they are **experimental** too (`experimental.intrinsic`). 4.37.0-rc1 changes `vcgen` again: it simplifies VCs by default, adds `+jp`, renumbers `vcN` case tags, and restructures the `WP` class. [P][L] Any software-verification chapter needs a version firewall (see section 4).
2. **Intrinsic contracts are a new teaching opportunity that no free resource covers yet.** On 4.36 this works [L]:
   ```lean
   import Std.WP
   set_option experimental.intrinsic true
   def maxOf (a b : Nat) : Id Nat
     ensures r => r ≥ a ∧ r ≥ b := do
     if a ≤ b then return b else return a
   -- a wrong `ensures` fails at definition time and lists the unproved VCs (vc1, vc2)
   ```
   `#check @maxOf.spec` gives `⦃ Lean.Order.top ⦄ maxOf a b ⦃ fun r => r ≥ a ∧ r ≥ b ⦄`.
3. **Fermat's Last Theorem now has a complete Lean proof, produced by AI (Anthropic, announced 2026-09-04).** The human-led Imperial project is still running. Word this with care (section 3). [P]
4. **Trust and checking are now first-class tooling.** In 4.35+ there are `lake check` (kernel replay, fails on non-standard axioms, `--paranoid` runs external kernels) and `lake comparator` (checks that a solution proves the challenge statement). The reference manual has a "Validating a Lean Proof" chapter and an "External Kernels" chapter. In an age of AI-written proofs, a course must teach the trust ladder. [P]
5. **The Lean FRO itself says its "field is changing too quickly"** and moved from yearly roadmaps to six-month ones (Y4-1: Sep 2026 to Feb 2027). On that roadmap: the Workbench (a zero-install web environment, in beta), Verso hardening, a formatter, a new `do` notation with intrinsic verification, `lake check` everywhere, lean-beam (an AI-agent interface, shipped in the 4.36 toolchains), and the AI projects Tau Ceti, Hex and Palomar. [P]
6. **Mathlib v4.36.0 works on our pin**: `lake exe cache get` took 46 s wall time, `.lake` is 7.3 GB, `nlinarith` and `Nat.exists_infinite_primes` check fine. Mathlib is now built for the module system, so a plain `import Mathlib` file gets a warning: "designed for use with the module system; consider adding `module`". [L]

---

## (a) Coverage map: zero to independent Lean user

Legend for the "Existing free coverage" column: TPIL = Theorem Proving in Lean 4 (targets 4.33.0, 12 chapters, no grind, no Mathlib, no exercises) [P]; FPIL = Functional Programming in Lean (targets 4.33.0) [P]; MIL = Mathematics in Lean (copyright 2020–2025, no 2026 edition found) [S]; NNG = Natural Number Game; HHG = Hitchhiker's Guide to Logical Verification (2025 edition repo; no 2026 edition found) [P]; MPB = Metaprogramming in Lean 4 book; Ref = Lean Language Reference (has grind, vcgen, mvcgen, Validating Proofs and External Kernels chapters) [P]; MoP = Mechanics of Proof.

### Tier 0: on-ramp (every audience)
| Topic | Must include | Existing free coverage |
|---|---|---|
| What a proof assistant is and why to trust it | the kernel as a small trusted checker, propositions-as-types in plain words, why "it compiles" means "it is proved" | scattered in TPIL ch. 1–3; none of it audience-adaptive |
| Zero-install start | browser (live.lean-lang.org, later the Workbench), then elan/VS Code/`lake new` (templates `std`, `math`, `math-lax` [L]) | NNG (browser only); FPIL/MIL setup pages |
| Reading the Infoview | goal, hypotheses, `⊢`, multiple goals, error squiggles; **real** states, not hand-drawn ones | NNG (custom dialect); MIL partly |
| Two on-ramps that meet in the middle | programmer path (functions, types, `#eval`) and math path (statements, tactic proofs); both reach "a proof is a program" | FPIL, or NNG/MIL; nothing bridges both |

### Tier 1: core logic and tactics (essentials)
- Propositional and predicate logic in Lean: `→ ∧ ∨ ¬ ↔ ∀ ∃`, `intro/exact/apply/constructor/cases/rcases/obtain/use/left/right/exfalso/by_contra`.
- Equality and rewriting: `rfl`, `rw`, `calc`, `simp` (what a simp set is, `simp?`, `simp only`), `conv` (brief).
- Induction and recursion: structural recursion, `induction`, `fun_induction` [L], well-founded recursion with `termination_by` / `decreasing_by`, `partial` and its limits.
- Inductive types and structures, pattern matching, type classes (as an everyday tool, not theory).
- Decision procedures and automation, taught as **a ladder**: `decide` → `omega` / `lia` [L] → `simp` → `grind` [L] → `try?` [L] → `bv_decide` [L]. Teach *when each one applies and how it fails* (the 4.37 `grind` defaults point users to `+verbose`).
- The trust ladder: `sorry`, `#print axioms` (the three standard axioms; `sorryAx`; `_native` axioms from `decide +native` [L]), `lake check`, `comparator`, external kernels. [P]

### Tier 2a: math formalization track
- Numbers in Lean: `ℕ ℤ ℚ ℝ`, coercions (`↑`, `push_cast`, `norm_cast`), truncated subtraction and division (classic traps).
- Mathlib navigation: naming conventions, Loogle (pattern search), LeanSearch / LeanExplore / Lean Finder (natural language), `exact?` / `apply?` / `rw?`, the doc site. [P]
- Mathlib tactics: `ring`, `field_simp`, `linarith`, `nlinarith`, `positivity`, `gcongr`, `norm_num`, `aesop`, `fin_cases`, `interval_cases`, plus `hammer` (LeanHammer, external, ICLR 2026). [S]
- Sets, functions, relations, order; algebraic hierarchy (`Group`, `Ring`, `Field`) and how type-class inheritance works; `Finset` and big operators; limits/filters at an intro level; a taste of topology or analysis.
- How a real project works: blueprints (PFR, FLT, Equational Theories), `sorry`-driven top-down development, contributing to Mathlib (style, linters, review).

### Tier 2b: software verification track
- Lean as a programming language: `def`, `structure`, `inductive`, `Option`/`Except`, `IO`, `do` notation, `for`/`while`/`mut`, arrays, hash maps, `#eval`, compiling an executable with Lake.
- Specification styles: (1) extrinsic theorems about pure functions; (2) subtypes and dependent types for invariants; (3) Hoare triples over monadic code (`Std.Do` today); (4) **intrinsic contracts** on `def` (`requires`/`ensures`, experimental) [L]; (5) model-plus-differential-testing (Cedar's "verification-guided development") [P].
- VC generation: loop invariants, frames, `vcgen` / `mvcgen` (version-firewalled), `grind` as the VC discharger.
- Bit-level reasoning: `BitVec`, fixed-width ints, `bv_decide` (SAT plus LRAT; kernel-checked on 4.36, axioms standard [L]), `bv_decide +uf` (4.36) [P].
- Termination and partiality: `termination_by`, `partial_fixpoint`, why strict termination checking is a cost in industry (the Cedar team reports this) [S].
- Real-world bridges: Aeneas (Rust to Lean; SymCrypt SHA-3/ML-KEM) [P], Cedar (Lean model plus Rust implementation plus differential random testing) [P], SampCert (trust base includes a custom extractor) [S], Veil (distributed protocols), ArkLib/Clean (ZK). [P]

### Tier 3: mastery
- Metaprogramming: `macro`, `syntax`, `notation`, `elab`, `MetaM`/`TacticM`, writing a custom tactic, simprocs, `grind` attributes and patterns (`grind_pattern`, user-defined grind attributes in 4.28) [P]. Existing coverage: MPB (no 2026 edition found [S]), Ref ch. "Notations and Macros".
- Type theory under the hood: universes, `Prop` vs `Type`, definitional vs propositional equality, `Quot`, the three axioms, `Decidable` (now a **structure** since 4.35) [P].
- Engineering: the module system (`module`, `public import`, `import all`; Mathlib uses it [L]), Lake (`lakefile.toml`, `lake test`, `lake lint`, `lake shake`), CI, version bumps.
- **AI-assisted proving**: how LLM provers work (search plus RL with Lean as the verifier: AlphaProof [P]; subgoal decomposition: DeepSeek-Prover-V2 [P]); agentic workflows (an LLM agent plus an LSP/MCP server such as lean-lsp-mcp; Numina-Lean-Agent [P]); **the specification problem** (an AI can prove the wrong statement; comparator challenge files; review of definitions); benchmarks and their flaws (VeriBench found bugs in benchmark specs [S]).

### Capstone families (one per track, plus a joint one)
- Math: formalize a short known paper-level result with a blueprint (for example a lemma chain from elementary number theory or combinatorics) and get it past `lake check`.
- Software: a verified data structure or parser with executable code, contracts or triples, and a differential test against the Lean model.
- Joint: write the spec yourself, have an AI agent produce the proof, then audit it with `#print axioms`, `comparator` and statement review.

---

## (b) Gaps the free resources leave (our differentiation)

1. **No single path serves both mathematicians and programmers.** TPIL is dense type theory, FPIL is programming-first, MIL assumes Mathlib and math maturity, NNG is a closed dialect. Nothing lets a learner start from either side and then cross over.
2. **Modern automation is missing from the books.** TPIL and FPIL target 4.33.0 but do not teach `grind`, `try?`, `fun_induction`, `lia` or `bv_decide` [P]. Only the reference manual covers them, and it is a reference, not a lesson.
3. **No teaching material exists for program verification in core Lean** (Std.Do → vcgen → contracts). HHG covers Hoare logic with its own embedding, not the shipped tooling. Because the tooling moves every month, a version-pinned, test-backed course can own this.
4. **Trust and audit are not taught.** No textbook teaches the ladder `#print axioms` → `lean4checker` → `lake check` → `comparator` → external kernels, or the malicious-code threat model [P]. In an AI era this is the key skill.
5. **AI-assisted proving is taught nowhere.** There are papers and tools (Lean Copilot, lean-lsp-mcp, Aristotle, Numina agent) but no free curriculum on using them well, checking their output, or writing specs they cannot game.
6. **Real Infoview states.** Most text resources show goals as static text. A course that generates every displayed goal state from the real toolchain (as the TLA+ sibling generates facts) is a clear gain.
7. **Active learning.** Only NNG and the game server use active practice. None of the books has commit blocks (predict first), misconception tags, gates or checkpoints.
8. **Illustrations.** Proof trees, goal-state transitions, type-class hierarchies, the VC pipeline and the trust ladder are almost never drawn.
9. **Search skills.** Loogle syntax and natural-language search are mentioned in blog posts [P], not drilled as exercises.
10. **Version honesty.** Every resource silently rots (MIL pins older Mathlib; the TPIL page states its version). One-command checks over every snippet on a pinned toolchain, plus an upgrade checklist, are a selling point.

---

## (c) Facts that must be stated carefully (with sources)

| Claim | Careful wording | Source |
|---|---|---|
| Latest stable Lean | "4.36.0 (2026-11-16); 4.37.0-rc1 (2026-11-18) is a release candidate". Always generate this, never hand-type it. | https://lean-lang.org/doc/reference/latest/releases/ [P] |
| mvcgen status | "Deprecated since 4.35 in favour of `vcgen`, which is experimental and requires `set_option experimental.vcgen true`." On 4.36, using `mvcgen` warns: "use `vcgen` instead". | https://lean-lang.org/doc/reference/4.36.0/releases/v4.35.0/ [P][L] |
| vcgen import | On 4.36 it needs `import Std.WP` ("to use `vcgen`, please include `import Std.WP`"). It **cannot** be dropped onto an `Std.Do` triple goal ("could not determine the program type"). | [L]; 4.37 notes #16261 |
| Contracts | "Experimental intrinsic verification syntax (`requires`/`ensures`/`throws`/`given`), acknowledged with `set_option experimental.intrinsic true`." Do not call it stable. | 4.34/4.35/4.36 notes [P][L] |
| `Decidable` | "Since 4.35, `Decidable` is a structure (a Bool plus a proof)." Older texts describe it as an inductive type. | v4.35.0 notes [P] |
| bv_decide trust | On 4.36 a `bv_decide` proof shows only the standard axioms (kernel-checked LRAT). `decide +native` creates a per-proof `_native` axiom (since 4.29; `Lean.trustCompiler` was removed in 4.35). | [L]; https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/ [P] |
| Standard axioms | `propext`, `Classical.choice`, `Quot.sound`. Note that well-founded definitions show `[propext, Quot.sound]` on 4.36, and **4.37 adds `Classical.choice`** (#14892). | [L]; v4.37.0 notes [P] |
| FLT | "In September 2026 Anthropic announced a complete Lean proof of Fermat's Last Theorem, produced largely autonomously by Claude over about 11 days (root goal proved 2026-08-18). It follows Darmon–Diamond–Taylor's exposition of Wiles's proof, is about 13 million lines, uses only the three standard axioms, and was checked with comparator and the independent nanoda kernel. It targets Lean 4.33.1 and Mathlib v4.33.0. The authors say it is much longer than necessary. Kevin Buzzard's human-led Imperial project (EPSRC-funded, started 2024) continues with different goals." Do not say "AI proved FLT"; Wiles proved it, and this is a formalization. Buzzard's blog wording is reported only second-hand [S], so do not quote it. | https://www.anthropic.com/news/formalizing-fermats-last-theorem [P]; https://github.com/anthropics/fermats-last-theorem [P]; https://lean-lang.org/use-cases/flt [P] |
| PFR | "Formalized in about three weeks, finished 2023-12-05, by roughly 30 contributors led by Terence Tao; only minor typos were found." | https://teorth.github.io/pfr ; Quanta 2023-12-06 [P/S] |
| Equational Theories | "All 22,028,942 implications between 4,694 magma laws were settled (primary goal reached 2025-04-14) and fully checked in Lean. Final report on arXiv, December 2025. Tao: modern AI played no major role." | https://arxiv.org/abs/2512.07087 ; https://teorth.github.io/equational_theories [P] |
| AlphaProof | "Nature, 2025-11-12 (doi 10.1038/s41586-025-09833-y). At IMO 2024, with AlphaGeometry 2, it scored 28/42 (silver-medal level). It searches for proofs in Lean." Do not say "gold". | https://research.google/pubs/olympiad-level-formal-mathematical-reasoning-with-reinforcement-learning/ [P] |
| Aristotle (Harmonic) | "Formal Lean solutions to 5 of 6 IMO 2025 problems (gold-medal level)." Availability claims (web/CLI/API) are company claims [S]. | https://arxiv.org/abs/2510.01346 [P] |
| DeepSeek-Prover-V2 | "88.9% on miniF2F-test at pass@8192 (82.4% at pass@32). On PutnamBench the paper says 49/658 in the abstract and 47 in the intro." Always state the sample budget. | https://arxiv.org/abs/2504.21801 [P] |
| Kimina-Prover | Numbers vary by protocol (77.9–83.4% on miniF2F depending on the source). Cite one paper and its budget, or leave the numbers out. | DeepSeek V2 paper; OProver arXiv 2605.17283 [S] |
| Putnam 2025 | "AxiomProver and Numina-Lean-Agent (Claude Opus 4.5 based) report 12/12 in Lean; Seed-Prover 1.5 reports 11/12." All self-reported. AxiomProver's live-contest score was reportedly 8/12 [S]. | https://arxiv.org/abs/2601.14027 [P]; others [S] |
| Cedar | "AWS writes executable Lean models of Cedar's core components, proves properties about them, and checks the Rust implementation against them with differential random testing. Cedar was migrated from Dafny to Lean." | https://lean-lang.org/use-cases/cedar/ ; https://arxiv.org/abs/2407.01688 ; https://aws.amazon.com/blogs/opensource/lean-into-verified-software-development [P] |
| SampCert | "Verified differential-privacy sampler used in AWS Clean Rooms Differential Privacy." Its trusted base includes a custom extractor [S]. | AWS blog above; de Moura ETAPS 2026 slides https://leodemoura.github.io/static/etaps-industry-2026/ [S] |
| SymCrypt / Aeneas | "Microsoft released verified Rust SHA-3 and ML-KEM in SymCrypt: Aeneas translates Rust to Lean, and the proofs are written in Lean (blog 2026-07-13)." | https://www.microsoft.com/en-us/research/blog/verifying-rust-cryptography-in-symcrypt-from-standards-to-code/ [P]; arXiv 2609.15648 |
| Mathlib size | Do **not** hard-code it. Figures range from about 220k to 285k theorems depending on the snapshot. Generate from the pinned Mathlib (count declarations) or link https://leanprover-community.github.io/mathlib_stats.html | [S] |
| Workbench | "In beta with external users (FRO roadmap, Sep 2026)." There is no public release date, so do not depend on it. | https://lean-lang.org/fro/roadmap/y4-1 [P] |
| Tau Ceti | "An AI-authored Lean math library, downstream of Mathlib, built from human roadmaps with adversarial AI review; incubated by the Lean FRO and the Mathlib Initiative." | https://lean-lang.org/use-cases/tau-ceti [P] |
| Lean Copilot | "Reported automating 74.2% of proof steps on average" (paper claim). There is no 2026 status, so present it as history. | https://arxiv.org/abs/2404.12534 [P] |
| Debugger | The FRO roadmap explicitly says debugger infrastructure is **not planned** ("AI agents are reducing the need"). Do not promise one. | y4-1 roadmap [P] |
| Search tools | Loogle (pattern search, run by the FRO), LeanSearch, LeanExplore and Lean Finder (natural language). Lean Finder's benchmark wins are the authors' own numbers. | https://lean-lang.org/learn/ ; arXiv 2510.15940 [P] |

General rules: never write "AI proved X" when X was already proved by people; always give the sample budget with a benchmark score; call self-reported numbers self-reported; generate every Lean or Mathlib version number and count from the pinned build.

---

## (d) Pinned-version risks (`leanprover/lean4:v4.36.0` + Mathlib `v4.36.0`)

| Risk | Severity | Evidence | Mitigation |
|---|---|---|---|
| **Std.Do / mvcgen deprecation**: every `mvcgen` use warns on 4.36 and will disappear | High | 4.35 notes; [L] warning | Teach `vcgen` (Std.WP) as the primary path with `set_option experimental.vcgen true` stated openly. Keep mvcgen only as "legacy you will meet". Lint: fail the build on deprecation warnings in lesson code. |
| **vcgen and contracts churn in 4.37** (default simp, `+jp`, renumbered `case vcN` tags, `WP` class change, `finally` rule) | High | 4.37.0-rc1 notes [P] | Never refer to VCs by `vc3`-style tags in prose; use `all_goals grind` or structured names. Put verification chapters behind a single `experimental` gate. Re-run the whole corpus on every rc in CI. |
| **Intrinsic syntax experimental** (`ensures` match-arm form already removed in 4.35) | High | 4.35 notes #14858 | Use only the `ensures r => P` form; keep contract lessons small; the generated-facts system records exact option names. |
| **Module-system warning with Mathlib** | Medium | [L] warning on `import Mathlib` | Decide early: either start lesson files with `module` + `public import Mathlib` (more to explain), or silence with a documented option. Recommend teaching `module` in the mastery tier only and suppressing the warning in essentials. |
| **Axiom output changes** (wf recursion gains `Classical.choice` in 4.37; native axioms renamed in 4.29) | Medium | [L]; 4.37 notes | Generate every `#print axioms` output shown in the text. |
| **Tactic behaviour changes** (`rwa` redesign and `constructor` warning in 4.35; `grind` option `splits`→`branches` and `verbose` default off in 4.37; `fun_induction` hypothesis count changes in 4.37) | Medium | notes [P] | Avoid positional hypothesis naming after `fun_induction`; never document grind option names in prose without a generated check. |
| **Renamed lemmas** (`if_pos`/`if_neg` → `ite_eq_left`/`ite_eq_right` in 4.34; `Nat.div_eq` and others) | Medium | 4.34 notes | The lint must flag deprecated names; teach "deprecation warnings are a migration guide". |
| **Browser lab version skew**: live.lean-lang.org offers "Latest" and "stable" Mathlib, not our pin | Medium | lean4web docs/Zulip [S] | Labs must be self-contained on core Lean, or say in the UI "runs on the playground's current Lean". Prefer core-only snippets in browser labs; full checks run locally with the one-command engine. |
| **Mathlib footprint** 7.3 GB / about 46 s cache fetch; the cache can fail on corporate networks | Medium | [L] | Split the engine: core-Lean exercises need no Mathlib; the Mathlib track has its own `lake exe cache get` step with a troubleshooting page. |
| **Book cross-references drift** (TPIL/FPIL target 4.33.0, our pin is 4.36) | Low | [P] | Link versioned reference-manual URLs (`/doc/reference/4.36.0/...`), not `latest`. |
| **`Decidable` is now a structure** (4.35): older explanations and instance styles are wrong | Low | 4.35 notes | Teach `decidable_of_iff`; do not show hand-written `isTrue`/`isFalse` instance internals. |
| **AI tooling churn** (lean-beam, MCP servers, provers) changes monthly | Medium | FRO roadmap; PyPI lean-lsp-mcp 0.26 | Teach workflow principles and the audit discipline. Name tools as "examples as of <generated date>" and avoid step-by-step installs of third-party AI tools in core lessons. |

**Recommendation on the pin:** stay on 4.36.0 for the build (stable, with a Mathlib tag), but add a CI job against the latest rc that reports, without failing the build, so upgrades are planned, not forced. Bump at most once per stable release, after re-generating every fact.

---

## Probe log (local, Lean 4.36.0)
- `grind`, `omega`, `lia`, `bv_decide`, `fun_induction sumTo n <;> grind`, `try?` (suggested `(fun_induction sumTo) <;> grind`): all pass. [T1]
- `mvcgen`: deprecation warning; a naive invariant leaves `s = pref.sum + cur`, which needs `simp_all`/`grind`. [T1]
- `vcgen` without `import Std.WP`: error. With it, on an `Std.Do`-style triple: "could not determine the program type". [T2, T3]
- Contracts: a correct `ensures` is accepted with zero axioms; a wrong one is rejected with per-branch VCs and a hint to use `where finally | spec => ...`. [T4]
- Axioms: `bv_decide` → standard three; `decide +native` → `t2._native.decide.ax_1_1`; plain `decide` → none; a wf-recursive def → `[propext, Quot.sound]`. [T5]
- `lake new` templates: `std`, `exe`, `lib`, `math-lax`, `math`.
- Mathlib v4.36.0 probe: builds; module-system warning on `import Mathlib`.

## Key URLs
- Learn hub: https://lean-lang.org/learn/
- Reference 4.36.0: https://lean-lang.org/doc/reference/4.36.0/ (chapters: grind, vcgen, mvcgen, Validating a Lean Proof, External Kernels)
- Release notes: https://lean-lang.org/doc/reference/4.36.0/releases/v4.36.0/ , v4.35.0, v4.34.0, v4.33.0; rc: https://lean-lang.org/doc/reference/latest/releases/v4.37.0/
- FRO roadmaps: https://lean-lang.org/fro/roadmap/y3 , https://lean-lang.org/fro/roadmap/y4-1
- TPIL https://lean-lang.org/theorem_proving_in_lean4/ ; FPIL https://lean-lang.org/functional_programming_in_lean/ ; MIL https://leanprover-community.github.io/mathematics_in_lean/ ; HHG https://github.com/lean-forward/logical_verification_2025 ; MPB https://leanprover-community.github.io/lean4-metaprogramming-book ; NNG https://adam.math.hhu.de/#/g/leanprover-community/NNG4
- Search: https://loogle.lean-lang.org/ , https://leansearch.net/ , https://www.leanexplore.com/ , Lean Finder arXiv 2510.15940; LeanHammer https://cmu-l3.github.io/lean-hammer
- Use cases: https://lean-lang.org/use-cases/ (Cedar, Aeneas, Veil, ArkLib, Mathlib, FLT, Tau Ceti)
- AI: AlphaProof (Nature 2025) ; DeepSeek-Prover-V2 arXiv 2504.21801 ; Aristotle arXiv 2510.01346 ; Numina-Lean-Agent arXiv 2601.14027 ; lean-lsp-mcp https://github.com/oOo0oOo/lean-lsp-mcp ; Lean Copilot arXiv 2404.12534 ; CLEVER arXiv 2505.13938 ; VERINA arXiv 2505.23135
- FLT: https://www.anthropic.com/news/formalizing-fermats-last-theorem ; https://github.com/anthropics/fermats-last-theorem
