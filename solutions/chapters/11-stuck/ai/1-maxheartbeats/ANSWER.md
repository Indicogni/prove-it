<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-ai1 · Answer

**Verdict: flawed** (`heartbeat-masking`, revealed by the tactic policy and the banned-construct warning).

**Evidence.**

- `./prove check 11-ai1` flags both `set_option` lines inside the graded region: "`set_option`
  is not allowed in this exercise: options can switch checks off (for example
  `debug.skipKernelTC` or `maxHeartbeats 0`)", marked "refused in gates", and the tactic policy
  refuses each line as unknown to the course registry. A gate refuses them outright: an option
  changes what Lean checks, and a reader of the theorem cannot see that it was changed.
- The message reports a timeout. Without the options, `simp only [invoiceNo]` stops at Lean's
  recursion limit, not at a heartbeat timeout. `demos/InvoiceUnraised.lean` pins it for this very
  definition and invoice:

  ```lean
  /--
  error: Tactic `simp` failed with a nested error:
  maximum recursion depth has been reached
  use `set_option maxRecDepth <num>` to increase limit
  use `set_option diagnostics true` to get diagnostic information
  -/
  #guard_msgs in
  example : invoiceNo 3000 = 10000 := by
    simp only [invoiceNo]
  ```

  The same demo proves `invoice_3000_depth_only` with only `maxRecDepth` raised and no heartbeat
  option, and it builds. So `maxHeartbeats 0` repaired nothing. The assistant's summary of the
  error was a claim, and the raw message contradicts it.
- The raised proof is finite work done 3000 times, once per invoice. It proves one number about
  one invoice and says nothing about invoice 3001; "raise the limit again" makes every later
  invoice a new, longer proof.

**The fix.** Prove the general fact once, for every `n`, by induction, and rewrite with it:

```lean
theorem invoiceNo_eq (n : Nat) : invoiceNo n = 1000 + 3 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show invoiceNo k + 3 = 1000 + 3 * (k + 1)
    omega
```

Then `invoiceNo_3000` is `rw [invoiceNo_eq]` (`solutions/…/InvoiceNumbers.lean`). The proof does
a fixed amount of work whatever the invoice number, needs no option, and the lemma answers every
later invoice too.

**What the fix still does not establish.** `invoiceNo` is a model of the numbering rule. The
theorem says nothing about whether the billing service implements that rule, or whether two
invoices can be given the same number when two requests arrive at once.
