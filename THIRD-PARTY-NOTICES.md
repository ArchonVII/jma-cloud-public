# Adapted engineering practices

Selected concepts in domain-modeling, test-driven-development,
systematic-debugging, code-reviewer and two of the no-skill cases in `open`
section 3 are adapted from
[Matt Pocock's skills](https://github.com/mattpocock/skills), reviewed 2026-10-27.
The local versions preserve repository authority, owner authorization, existing
document homes, automatic selection, and proportional verification. They are
maintained adaptations, not an installed or automatically updated upstream pack.

Relevant upstream sources: [grilling](https://github.com/mattpocock/skills/blob/main/skills/productivity/grilling/SKILL.md),
[domain modeling](https://github.com/mattpocock/skills/blob/main/skills/engineering/domain-modeling/SKILL.md),
[codebase design](https://github.com/mattpocock/skills/blob/main/skills/engineering/codebase-design/SKILL.md),
[planning](https://github.com/mattpocock/skills/blob/main/skills/engineering/wayfinder/SKILL.md),
[TDD](https://github.com/mattpocock/skills/blob/main/skills/engineering/tdd/SKILL.md),
[debugging](https://github.com/mattpocock/skills/blob/main/skills/engineering/diagnosing-bugs/SKILL.md),
and [review](https://github.com/mattpocock/skills/blob/main/skills/engineering/code-review/SKILL.md).
`writing-skills`, adapted from the same pack's writing-for-agents skill, was
retired on 2026-11-12. `brainstorming` (grilling, codebase design) and
`writing-plans` (planning) were retired on 2026-11-19; the lines kept from them
are in `open` section 3.

## Upstream MIT license

Copyright (c) 2026 Matt Pocock

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Design-review item 8 (data and state)

Item 8 of the `design-review` checklist restates, in this repository's own
words, ideas from the pstack principles by Lauren Tan
([cursor/plugins, harness/pstack](https://github.com/cursor/plugins/tree/main/harness/pstack/claude-code),
MIT, Copyright (c) 2026 Lauren Tan), reached through
[unclebob/ub-mode](https://github.com/unclebob/ub-mode) (MIT, Copyright (c)
2026 Robert C. Martin), both reviewed 2026-11-12: boundary discipline, type
system discipline, idempotent operations, one writer for shared state, and
modelling the domain. No upstream text is copied. Both carry the MIT license
text above with their own copyright lines.
