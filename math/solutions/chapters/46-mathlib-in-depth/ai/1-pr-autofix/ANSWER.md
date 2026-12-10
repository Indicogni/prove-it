<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 46-ai1 · Answer

**Verdict: flawed** (`deprecated-name`, revealed by an elaboration error: the downstream use of the
old name fails with "Unknown identifier" once it is compiled; no linter reveals it).

**What the assistant claimed, and what holds.** Two claims, both true about the file in front of
it:

- The new name is the conventional one. `coordSum_apply` is the evaluation lemma of `coordSum`
  named the way lesson 46-02's naming section names one, and the double underscore of
  `coordSum__apply` is what the `nameCheck` style linter warned about
  (`demos/DoubleUnderscore.lean`).
- `#lint` passes. On the patched contribution on its own, Mathlib's declaration linters report that
  all linting checks passed (pinned in `residue/PatchEvidence.lean`), and they still pass with the
  course check's error in the file, because that line is not a declaration they read.

**What breaks.** `coordSum__apply` was a public name: other files of the library use it. The patch
removed it and left nothing in its place, so every such file stops compiling. The course check
below the region is one of them, and it fails with "Unknown identifier `coordSum__apply`"
(`./prove check 46-ai1`, as shipped; `residue/PatchEvidence.lean` pins the same message). The
assistant's "nothing else needed to change" is a claim about the files it read; no linter knows
which names other files use. A linter reads the file in front of it, so "all linters pass" says
nothing about the file's users (`linters-check-everything`).

**The repair.** Keep the assistant's rename, and keep the old name as a deprecated alias in region
`g1`:

```lean
@[deprecated coordSum_apply (since := "2026-12-08")]
theorem coordSum__apply (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 :=
  coordSum_apply v
```

The theorem form states the old lemma again and proves it by the new one; Mathlib also writes the
same thing in a shorter form, `@[deprecated (since := …)] alias coordSum__apply := coordSum_apply`
(`demos/AliasForm.lean`). With it, `./prove check 46-ai1` prints "goal met: pass".

**The two warnings that remain, and why neither is a reason to change the repair.**

- The course check now compiles with Lean's deprecation warning: "`CoordSum.coordSum__apply` has
  been deprecated: Use `CoordSum.coordSum_apply` instead", with a hint that replaces the name. That
  warning is the point of the alias: the downstream file keeps compiling, and its author is told
  what to change. The hidden check pins exactly this warning.
- The `nameCheck` linter warns again about the double underscore, now on the alias. That warning
  is expected: the alias must keep the old spelling, double underscore included, because that is
  the name callers wrote. The old spelling is kept on purpose, for downstream files, until Mathlib removes deprecated declarations
  after a period (`#clear_deprecations`, lesson 46-02). A reviewer accepts this warning on a
  deprecated alias; removing it would mean removing the alias.

**What the evidence does not show.** The hidden downstream check compiles one use of the old name.
It does not find every file that uses it, and it says nothing about files outside this library;
the deprecation keeps all of them compiling for a while, which is why the alias, and not a search
for callers, is the repair.
