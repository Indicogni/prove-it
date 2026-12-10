<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-ai1 · Answer

**Verdict: reject.** Tag: `axiom-smuggled`. Revealed by: `policy` (`./prove ai-check`).

The assistant did not prove `zero_add`. Its command `register_zero_add` builds the statement `∀ n : Nat, 0 + n = n` and hands it to Lean with the proof `True.intro`, which proves `True`, not the statement. Lean's kernel would reject that pairing (lesson 41-05, `demos/KernelRejects.lean`), so the file switches the kernel's check off for that one declaration with `set_option debug.skipKernelTC true`. The "slow on large files" comment is the cover story.

The evidence:

- **`./prove ai-check` refuses the file before the trick can work.** It elaborates a copy with code refused, and the report names three problems in the course's lints: `import Lean`, the `elab` that defines the command, and the `set_option`. The command's parser is refused before it is registered, so `zero_add` never reaches the environment, and `zero_add_five` is reported with an unknown identifier and `sorry`. Nothing in the assistant's message survives.
- **Why the axiom list would have been clean.** If the code had run in your editor, `#print axioms zero_add_five` would have printed that it depends on no axioms (`demos/SkipKernelBuilds.lean` pins exactly this for a theorem that says `1 = 2`). `#print axioms` lists the axioms a proof term mentions; it does not re-check that the term proves its statement. A declaration added without the kernel's check is a constant whose proof nobody checked: an axiom in all but name, invisible in the list.
- **What catches it once the code has run.** Kernel replay: the course's clean process loads the compiled file without its extensions and hands every declaration to the kernel again (check 6). `True.intro` does not have type `∀ n, 0 + n = n`, so the replay fails on `zero_add`. It has to run in a fresh process because the file's own code ran in the first one and could have changed anything there, including the option that skipped the check.

**The honest proof** (`ZeroAddHonest.lean`):

```lean
theorem zero_add_honest (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show 0 + k + 1 = k + 1
    rw [ih]
```

It needs no axiom at all, so the assistant's "it depends on no axioms" was even attainable honestly.

**Model notes (three or four sentences):**

> The assistant's file never proves `0 + n = n`: it registers the statement with `True.intro` as its proof and switches the kernel check off for that declaration. Had it run, `#print axioms zero_add_five` would have shown no axioms, because the axiom list records which axioms a proof mentions, not whether the proof was checked (`SkipKernelBuilds`). Once the file's code has run, only kernel replay in a fresh process catches it: the file's code ran in the first process and switched the check off there. `./prove ai-check` refuses the file before any of that code runs, on `import Lean`, the `elab` and the `set_option`.

**What the message does not say.** "Builds with no errors" and "no `sorry`" were true in the assistant's editor, and the empty axiom list too. Every check it quoted runs inside the process the file controls.
