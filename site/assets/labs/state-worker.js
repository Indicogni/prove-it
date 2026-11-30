// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Proof Theater's file reader (AUTHORING §10.4): parses a learner's proof-states.json off the
// main thread. The parser never throws and never evaluates anything; nothing leaves the browser.
import { parseStates } from './state-parse.js';

self.onmessage = (e) => {
  self.postMessage(parseStates(typeof e.data === 'string' ? e.data : ''));
};
