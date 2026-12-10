// SPDX-License-Identifier: MIT
// Blocking, tiny: apply the saved theme, lens and input-hint preference before first paint.
(function () {
  // "js": the lab fallbacks wait hidden until their lab mounts (labs.css), so anchors resolve against the final layout.
  document.documentElement.classList.add('js');
  try {
    var s = JSON.parse(localStorage.getItem('prove-it:v1') || '{}') || {};
    var d = document.documentElement;
    if (s.theme === 'light' || s.theme === 'dark') d.setAttribute('data-theme', s.theme);
    if (s.lens === 'code' || s.lens === 'math') d.setAttribute('data-lens', s.lens);
    if (s.inputHints === true) d.setAttribute('data-input-hints', '');
  } catch (e) { /* storage blocked: defaults apply */ }
})();
