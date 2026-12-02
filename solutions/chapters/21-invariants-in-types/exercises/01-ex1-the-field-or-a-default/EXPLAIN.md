<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-01-ex1 · model answer

`fieldOr` checks `i < fields.size` with an `if` that names its proof, `if h : i < fields.size`, so inside the `then` branch the context holds `h : i < fields.size` and the plain read `fields[i]` finds its proof there. In the `else` branch the read never happens and `fallback` comes back. Unlike the teammate's `fields[i]!`, the compiled read has no second check and no panic path, because Lean refused to compile it without the proof. The three evaluations are proved by `rfl`: each side computes to the same string. They test a few lines only; they say nothing about how the log line was split into fields.
