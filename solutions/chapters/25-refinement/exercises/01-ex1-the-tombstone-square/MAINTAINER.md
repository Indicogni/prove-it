<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25-01-ex1 · Maintainer notes

`view_put_delete` composes `view_delete` and `view_put`; `rfl` alone also closes it (both sides unfold to the same function), so `tactics_require` asks for `rw`. `view_modify` is not closed by `rfl` (the `match` on the read does not move through `view` by unfolding), and `split` on that `match` is the move it practises, so `tactics_require` asks for `split`. The check cannot require that the `rw` names `view_put` and `view_delete`; `rw [view_delete]; rfl` also passes, and the README says "start with `rw` and a square".
