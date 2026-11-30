<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Shared definitions for the math package

The math package never imports the core package (AUTHORING §6: `lake comparator` sees only the `math/` directory). When a math chapter needs a small definition that a core chapter also uses, the definition is copied here, with a comment naming its core original. A CI check diffs each copy against its original.

Chapter files still follow the rule that a learner-facing file imports only the library roots its `check.toml` allows (§4.1): files in `Shared/` are reference copies for the engine and CI, not a library that chapter files import.

The folder is empty until the first math chapter is built.
