<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex2 · Model answer

Ten workers need at least 40 cores, and the machine has at most 32, so the three rules give `False`; `omega` finds the clash, and its proof uses all three rules. Every theorem the teammate proved from them was vacuous. Under the corrected rules, four cores per worker and at most 64 cores allow at most 16 workers, and ten workers need at least 40 cores, so `pool_fits` uses every rule. The supplied witness applies `pool_fits` at 10 workers and 40 cores, where each rule holds, so the corrected rules describe at least one pool. Changing the cap back to 32 breaks the witness, and the theorem becomes vacuous again.
