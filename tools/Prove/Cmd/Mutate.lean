-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Cmd.Mutate
Later features (AUTHORING §8.2, §8.8, §16.1 table): `mutate` (systematic mutants and a kill report,
before chapter 11) and `ai-check` (scratch elaboration of an AI fixture against a contract, before
26-05).
Owner: CLI builder.
-/

namespace Prove
open Common

/-- `./prove mutate <file> --spec S --impl I`: systematic mutants and a kill report. -/
def cmdMutate (_c : Ctx) (_args : List String) : IO UInt32 :=
  notImplementedIO "Prove.cmdMutate"

/-- `./prove ai-check <file> [--against CONTRACT.lean]`: judge an AI fixture. -/
def cmdAiCheck (_c : Ctx) (_args : List String) : IO UInt32 :=
  notImplementedIO "Prove.cmdAiCheck"

end Prove
