<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Names `_h` of `inWindow_mono`, which `#audit` and `ai-check` both report as unused, but which the reply did not hide with a `have`: the linter skips it because its name starts with `_`. The question asks for the hypothesis the reply hid from the linter with a `have` that nothing uses.

lesson: 44-02
