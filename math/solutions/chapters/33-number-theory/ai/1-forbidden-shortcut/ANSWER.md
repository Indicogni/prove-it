<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 33-ai1 · Answer

**Verdict: flawed** (`forbidden-lemma`, revealed by policy: the forbidden-constant checks).

**Evidence.**

- `./prove ai-check` on `output/Proof.lean.txt` agrees with the message on what it checks: the
  file elaborates, and both theorems use `propext`, `Classical.choice` and `Quot.sound` only. The
  assistant's proof is a correct proof. The axiom list cannot show the flaw, because the forbidden
  theorem is itself proved from the standard axioms.
- Copied over the item (banner removed), `./prove check 33-ai1` fails on the import and on the
  citation. The overlay check names line 4, "adds `import Mathlib.Data.Nat.Prime.Infinite`; the
  file's header is fixed". The absence check names each forbidden constant the new import brings
  into scope ("`Nat.exists_infinite_primes` is available through your file's imports, but this
  exercise forbids it"). The walk names the citation: "`NoNumberHasAllPrimes.not_all_primes_divide`
  uses `Nat.exists_infinite_primes`, which this exercise forbids; the point is to prove that fact
  yourself".
- Without the extra import, the citation does not elaborate at all: under the item's one import,
  `Nat.exists_infinite_primes` is an unknown constant (`demos/InfinitudeAbsent.lean` shows the
  same under `Mathlib.Data.Nat.Prime.Basic` and `Mathlib.Data.Nat.Factorial.Basic`). That is what "forbid by absence" means: a name glob would leak,
  because Mathlib keeps the same result under several names and deprecated aliases
  (`demos/InfinitudeInMathlib.lean`).
- The message's "no new axiom, so ready to use" answers a question nobody asked. The task was to
  prove the theorem with the argument of lesson 33-03, from the module the item imports; the
  assistant changed the module list and proved it from the theorem it was meant to reproduce.

**The fix.** Restore the file and prove it from the smallest factor of `m + 1`:

```lean
  intro h
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega)
  have h1 := h (Nat.minFac (m + 1)) hp
  have h2 := (Nat.dvd_add_right h1).mp (Nat.minFac_dvd (m + 1))
  exact hp.ne_one (Nat.dvd_one.mp h2)
```

`Nat.minFac_prime` needs `m + 1 ≠ 1`, and that is where `hm : m ≠ 0` is used (`omega` reads it
from the context). The smallest factor of `m + 1` divides `m + 1`; by assumption it divides `m`
too; so it divides 1, and a prime does not. The statement is false at `m = 0`, where every prime
divides 0, so the hypothesis is not decoration.

**What the fix still does not establish.** The theorem says some prime misses `m`. It does not
say which one, nor how large it is (the 33-03 Warm-up adds the bound `p ≤ m + 1`), and it says
nothing about how many primes there are below a given size.
