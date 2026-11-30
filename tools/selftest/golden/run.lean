-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Extractor golden tests (AUTHORING §8.4). From the repository root, after `lake build`:
--   lake env lean --run tools/selftest/golden/run.lean            compare every case
--   lake env lean --run tools/selftest/golden/run.lean --update   rewrite the .golden.json files
import Worker.Golden

def main (args : List String) : IO UInt32 := Worker.Golden.main args
