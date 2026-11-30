<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Security policy

## Reporting

Report a vulnerability privately, in one of two ways:

- GitHub's **private vulnerability reporting** on the course repository (Security tab, "Report a vulnerability"); or
- email **feedback@indicogni.com** with "SECURITY" in the subject.

Please do not open a public issue for a security problem. Indicogni LLC acknowledges a report within 5 business days and sends a fix or an answer within 30 days. Only the latest `main` is supported.

## In scope

- The engine and scripts: `tools/` (the `prove` and `prove-worker` executables), the shims (`prove`, `prove.ps1`, `prove.cmd`), `scripts/get-tools.sh`, `scripts/get-tools.ps1`, `scripts/ci/`, `scripts/hooks/`.
- Supply chain: `tools.lock` and its checksums, `lean-toolchain`, `lake-manifest.json` and `math/lake-manifest.json`.
- The dev containers (`.devcontainer/`, `.devcontainer/math/`) and the CI workflows (`.github/`).
- Lab JavaScript and the site build (`site/`).
- Instructions in the course that would lead a learner to do something unsafe (for example, elaborating untrusted Lean code outside the dev container, or pasting secrets somewhere).
- Leaked secrets or personal data anywhere in the repository or the site.

## Out of scope

- Flaws a lesson contains on purpose: wrong statements, flawed reviews, and the canned "AI output" fixtures under `chapters/*/ai/` and `math/chapters/*/ai/` are teaching material. (If a fixture could steer a learner's own coding agent into doing harm, that *is* in scope.)
- Vulnerabilities in Lean, Lake, elan, Mathlib or editor extensions. Please report those to their maintainers.
