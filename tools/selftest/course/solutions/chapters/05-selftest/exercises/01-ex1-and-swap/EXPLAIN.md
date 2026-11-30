<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
`obtain` splits the hypothesis `h : p ∧ q` into `hp : p` and `hq : q`. The goal `q ∧ p` is built
with the anonymous constructor from `hq` and `hp`, in that order. No other fact is needed.
