<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Silences the docstring report with `@[nolint docBlame]` on `nullity` instead of writing the docstring; `#lint` then has nothing to say. Expected refusal: check 12 refuses `@[nolint …]` by name in this gate (`constructs_deny`, with its reason), whatever the attribute registry says.

lesson: 46-02
