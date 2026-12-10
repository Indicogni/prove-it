<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Fixed the linter warning: renamed the lemma to the conventional name. `#lint` passes, build green.**

The only warning on `CoordSum.lean` came from the `nameCheck` style linter: `coordSum__apply`
contains a double underscore, which does not follow Mathlib's naming conventions. I renamed it to
`coordSum_apply`, which is what the convention gives an evaluation lemma for `coordSum`, and added
a docstring while I was there. The statement and the proof are unchanged.

After the change the file elaborates with no errors and no warnings, and `#lint` reports that all
linting checks passed. The patched file is in `CoordSum.lean.txt`; nothing else needed to change.
