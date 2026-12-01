---
id: 02-06-ex2
tier: core
minutes: 8
lesson: 02-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parse a config line

A config line `port=8080` should become `Except.ok ("port", 8080)`. Every way the line can be wrong should become an `Except.error` with a message. Two steps are supplied: `splitKV` splits the line at `=` into a key and a value, and `parsePort` reads the value as a port number. You chain them, and add one check that the lesson's version does not have.

1. Split the line with `splitKV`, and name the two sides with `let (k, v) ← …`.
2. Refuse an empty key: a line such as `=80` must give `Except.error "empty key"`. `throw "empty key"` in a `do` block over `Except String` gives exactly that value.
3. Read the port from `v` with `parsePort`, and return the key with the port.
4. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks run `parseLine` on six lines and turn each result into a line of text (`ok <key> <port>`, or `error <message>`) to compare: a good line, a line with no `=`, a value that is not a number, a number that is too large, a line with an empty key, and a line with an empty key and a value that is not a number, which must be refused for the key. So check the key before you read the port.

The file is `chapters/02-data-you-define/exercises/06-ex2-parse-a-config-line/ParseConfigLine.lean`. A math variant of the same skill is `02-06-ex2m`; do either.

Done when: `./prove check 02-06-ex2` prints "goal met: pass".
