-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Cmd.MyProofs
The own-work thread (AUTHORING §5.4, §8.2): `my-proofs init` copies my-proofs-template/ into the
gitignored my-proofs/ (lands before chapters 00 and 01); `my-proofs export` writes a standalone
Lake project pinned to the course toolchain (before 09-06).
Owner: CLI builder.
-/

namespace Prove
open Common

/-- `./prove my-proofs init [--math] | export [--math] <dir>`: own-work project. -/
def cmdMyProofs (_c : Ctx) (_args : List String) : IO UInt32 :=
  notImplementedIO "Prove.cmdMyProofs"

end Prove
