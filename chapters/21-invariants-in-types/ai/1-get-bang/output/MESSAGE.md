<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Done: the panic path is gone.**

`backendFor` used `backends[n % backends.size]!`, which panics and returns `""` when the pool is
empty. I replaced it with two functions in `Routing.lean.txt`:

- `backendAt` takes the index as a `Fin backends.size`, so the read `backends[i]` is in range by
  its type.
- `route` checks that the pool is not empty with `if h : 0 < backends.size`, builds the index
  from `Nat.mod_lt n h`, and returns `none` for an empty pool instead of a made-up backend.

No `!` remains, every index obligation is discharged by a proof, there is no `sorry`, and the file
depends only on the standard axioms. Callers now have to handle `none`, which is the point.
