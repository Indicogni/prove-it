<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which ports are privileged

Adds `privileged`: a port below 1024 needs the administrator's rights to open. Two facts the deployment script relies on: port 22 is privileged, and port 8080 is not, so the test web server can start without them.

Each fact is about one numbered port, so the proofs are the same two steps: unfold the definition, then compute. I put those steps in a tactic, `port_check`, so the next ports on the list are one line each. Builds with no warning.
