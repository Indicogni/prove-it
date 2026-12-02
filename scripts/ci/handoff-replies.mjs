#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The canned agent replies of the capstones' AI hand-off step still say what the course says they
// say (AUTHORING §12 rule 1; policy-engine capstone review). `./prove check --all` checks each
// reply on its own against its sidecar, and reruns the protected verdict's `ai-check` against
// the reference contract (`reference_against`, `shows`). What it does not run is the reply against
// the first draft the learner is handed in `templates/`, which the hand-off READMEs describe: this
// step runs `./prove ai-check <reply> --against <template>` and requires the line below in its
// output. The reply is untrusted: CI elaborates it, as `./prove ai-check` does, as a copy with code
// that does IO refused.
//
//   node scripts/ci/handoff-replies.mjs

import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { ROOT, Findings } from './lib.mjs';

/** Each run: the reply, the contract, and a string one line of the output must hold. */
const RUNS = [
  // handoff/README.md step 6 and README.md: the reply meets every statement of the first draft.
  { reply: 'capstones/policy-engine/impl/agent-handoff/PolicySlice.lean', against: 'capstones/policy-engine/templates/CONTRACT.lean',
    line: 'ai-check: no problems found' },
  // handoff mutant M8 of the stack-VM capstone: against the unfilled template, `size` is not
  // reported (definition-bodies passes); only the two placeholders are.
  { reply: 'capstones/stack-vm/impl/agent-handoff/RuleVM.lean', against: 'capstones/stack-vm/templates/CONTRACT.lean',
    line: 'passed: imports, kernel-replay, definition-bodies' },
];

const f = new Findings('handoff-replies');
for (const x of RUNS) {
  const r = spawnSync(join(ROOT, 'prove'), ['ai-check', x.reply, '--against', x.against], { cwd: ROOT, encoding: 'utf8', env: { ...process.env, NO_COLOR: '1' }, maxBuffer: 1 << 26 });
  const out = `${r.stdout || ''}${r.stderr || ''}`;
  if (out.split('\n').some((l) => l.includes(x.line))) console.log(`ok      ${x.reply} against ${x.against}`);
  else f.error(x.reply, 0, `ai-check against ${x.against} no longer prints "${x.line}"; last line: ${out.trim().split('\n').pop()}`);
}
console.log(`handoff-replies: ${RUNS.length} runs`);
process.exit(f.finish());
