<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 02: model answer

**The flaw.** Lean tries the rows of a `match` from the top and takes the first one that matches. For an auditor who asks to deploy a service, the first row needs `readMetrics`, the second a deployer, the third `deleteCluster`; none matches. The fourth row, `| Role.auditor, _ => true`, matches an auditor with any action, so `canDo Role.auditor Action.deployService` is `true`. The ticket is an allow-list: it names what each role may do, and denies the rest. The teammate turned the auditor's part into a deny-list: they wrote down the one thing an auditor must never do, and let the wildcard grant everything else. The evidence is the acceptance test Lean refuses, `canDo Role.auditor Action.deployService = false`, and the evaluation of the auditor's four pairs, where deploying is the one answer the ticket does not give.

**The second wrong pair.** Evaluating the whole table, not only the pair the failing test names, finds one more answer the ticket does not give: `canDo Role.deployer Action.readAuditLog` is `true`, from the row `| Role.deployer, Action.readAuditLog => true`. No acceptance test asks about it, so the check's visible part stays silent; the PR's reasoning ("the auditor sentence is really about anyone who checks the log") rewrites the ticket instead of following it. The ticket grants the audit log to auditors only. That row goes too.

**Why Lean accepted the table.** Lean's missing-case check (lesson 02-03) asks only whether every pair is covered by some row, and a wildcard covers everything after it. The table is complete and no row is redundant, so there was nothing to report. It stays silent later as well: lesson 02-03's `demos/WildcardSwallows.lean` adds a fifth constructor to a type, and the function that ends in a wildcard grants the new case with no message, while the function that lists every case stops with "Missing cases". Add a fifth action to this console, say rotating keys, and the auditor wildcard grants it too.

**The fix.** Delete the deployer's audit-log row, write the auditor row the ticket grants, and let the last row deny the rest:

```lean
  match r, a with
  | _, Action.readMetrics => true
  | Role.deployer, Action.deployService => true
  | Role.auditor, Action.readAuditLog => true
  | Role.admin, _ => true
  | _, _ => false
```

The wildcards that remain each match a sentence of the ticket that says "any" or "everything": anyone may read metrics, an admin may do anything, everything else is denied. A new action is then denied to everyone but admins until someone writes its row, which is the safe default. Listing all sixteen pairs with no wildcard also passes, and it has one more strength: a fifth action makes Lean stop at `canDo` with "Missing cases" until someone decides each role's answer.

A narrow patch that also deletes the deployer's audit-log row passes the check too: one row `| Role.auditor, Action.deployService => false` above the auditor wildcard. The hidden checks cannot tell it apart, because they evaluate today's sixteen pairs. A patch that fixes only the auditor and keeps the deployer row fails the hidden check `canDo Role.deployer Action.readAuditLog == false`. It still leaves the trap in place for every action added later, so a reviewer should ask for the allow-list form.

**The review comment (three sentences).**

> The row `| Role.auditor, _ => true` grants an auditor every action the rows above it do not catch, so `canDo Role.auditor Action.deployService` is `true`: the ticket's acceptance test refuses it, and evaluating the four auditor pairs shows deploying is the answer the ticket does not give. Lean accepted the table because a wildcard makes a `match` complete, so its missing-case check has nothing to report, now or when we add a fifth action, which auditors would then get as well. Write the one auditor row the ticket grants, `| Role.auditor, Action.readAuditLog => true`, drop the deployer's audit-log row (the ticket gives the log to auditors only, and evaluating all sixteen pairs shows that row is the only other answer that differs from it), let the final `| _, _ => false` deny the rest, and keep a wildcard only where the ticket says "any" or "everything".

**Why the PR description did not help.** "I ran `#eval` on every pair I changed" tested the pairs the teammate was thinking about; a wildcard answers for the pairs nobody listed. "The same logic, only shorter" explains away a red build without reading it. Only the check, and an evaluation of every pair, describe the table they wrote.
