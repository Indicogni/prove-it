<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46: how a failed hidden `#lint` is reported (engine owner; not blocking)

Status: resolved 2026-12-09 (engine owner; see the last section). Before: open. Recorded 2026-12-08 by the chapter 46 fixer (round 1). Related: `DECISIONS/open-46-requests.md` §4 (a message kind for a failed `#lint`).

## Evidence

On a scratch copy, the reference solution of `46-02-ex2` with the docstring of `diffs` removed, `./prove --root <copy> check 46-02-ex2` prints:

```text
hidden-checks: a hidden check failed: -- Found 1 error in 4 declarations (plus 4 automatically generated ones) in the current file with 15 linters /- The `docBlame` linter reports: DEFINITIONS ARE MISSING DOCUMENTATION STRINGS: This linter can be disabled with `@[nolint docBlame]`. -/ #check DiffsApi.diffs /- definition missing documentation string -/. Your definitions do not yet behave as the exercise requires
```

Two problems for a learner:

1. The report's line structure is squashed onto one line, so its blocks ("The `docBlame` linter reports: …", then the declarations) are hard to read; with several linters the line is several hundred characters long.
2. The tail "Your definitions do not yet behave as the exercise requires" says the definition computes the wrong thing. A lint report is about names, docstrings and arguments; the definition's behaviour is fine. The same tail follows the gate's and twin's hidden `#lint`, and 46-02-ex1's.

The report also suggests `@[nolint docBlame]`, which the chapter now refuses on purpose (`constructs_deny`, with a reason).

## What the chapter does now

The 46-02-ex2 README explains the one-line report and says that the tail is the course's wrapper, not the linter. The gate and twin READMEs say `@[nolint …]` is refused.

## Request

For a hidden fragment's `#lint` error (text starting `-- Found `): keep the report's line breaks (or print one line per block), and replace the definitions tail with a lint-specific one, for example "Mathlib's declaration linters report the declarations above; answer each report (lesson 46-02)". A `lint-failed` kind (open-46-requests §4) would let the engine recognise the case.

## Round 2 (2026-12-09): the report is truncated

Recorded by the chapter 46 fixer, round 2. When the hidden `#lint` finds more than one problem, the one-line report is cut off with `…` and the later linters' blocks never appear.

- 46-02-ex2, the reference without the docstring of `diffs` and with a helper `theorem diffs_zero_apply (v : Fin 3 → ℚ) (h : v = 0) : diffs 0 = 0` (an unused argument): "hidden-checks: a hidden check failed: -- Found 2 errors in 5 declarations (plus 4 automatically generated ones) in the current file with 15 linters /- The `docBlame` linter reports: … -/ #check DiffsApi.diffs /- definition missing documentation string -/ /- The `unusedArguments` linter reports: UNUSED ARGUMENTS. This linter can be …. Your definitions do not yet behave as the exercise requires". The `unusedArguments` block stops before it names `diffs_zero_apply`.
- Gate mutant M7 (`math/solutions/chapters/46-mathlib-in-depth/gate/mutants/M7`): "… /- The `defsWithUnderscore` linter reports: … -/ #check @nullity_of /- The definition `NullityApi.nullity_of` contains an underscore. This almost surely violates mathlib's …. Your definitions do not yet behave as the exercise requires". The second error (`docBlame` on `nullity_of`) never appears.

**What the chapter does now.** The 46-02-ex2, gate and twin READMEs no longer say the whole report is printed: they say it may be cut short, and that a `#lint` line added at the end of the file in the editor shows the whole report in the Infoview (to be deleted before checking).

**Request (added).** Print a failed hidden `#lint` in full, one line per block, or at least every linter's name and the declarations it names.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Done (`open-46-requests.md` §4): a failed hidden `#lint` is printed in full, one block per line, with a lint-specific last line, and `lint-failed` is a message kind. The 46-02-ex2, gate and twin READMEs can drop "the report may be cut short".
