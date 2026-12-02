---
id: 44-05-ex1
tier: core
minutes: 10
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

Selftest item for `meta = "module"`. Code you write here runs while your files are checked: your
modules are compiled as real modules, and the course's fixtures import them with their
initializers enabled.

Register `@[audited]` in `Audit/Attr.lean` and write `#audited` in `Audit/Command.lean`.

Done when: `./prove check 44-05-ex1` prints "goal met: pass" for both files.
