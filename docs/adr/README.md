# ADRs

`Accepted` means the maintainer agreed to the decision, not that it is built. Whether it is built is the
Implementation column, the same as the `- Implementation:` line at the top of each ADR. ADR files never move;
a later decision supersedes an earlier one by number. `scripts/check.sh` keeps this table equal to each file's
`Status` and `Implementation` lines.

| ADR | Decision | Status | Implementation |
|---|---|---|---|
| [ADR-001](001-focus-on-differentiators.md) | Build only what Anthropic's plugins do not cover | Accepted; decision 1 superseded in part by ADR-003 | ongoing (a working rule, no single delivery) |
| [ADR-002](002-no-model-based-advisor-evaluation.md) | No model-based advisor evaluation | Accepted; the `/adapt-army` route superseded by ADR-004 | done (2026-10-30, branch `feat/first-revenue`) |
| [ADR-003](003-deliver-lite-by-default.md) | `/deliver` becomes lite; `/bootstrap` is removed | Accepted; decision 5 superseded by ADR-004 | done (package 0.10.0, 2026-11-29; notes at the end) |
| [ADR-004](004-remove-adapt-army-and-new-skill.md) | `/adapt-army` and `/new-skill` are removed | Accepted | done (package 0.11.0, PR #13, 2026-12-03) |
| [ADR-005](005-guided-journey.md) | Guided journey: `/product` runs a stage on the user's go, `/deliver` builds a milestone | Accepted (maintainer, 2026-12-03) | done (package 0.12.0, PR #14, merged 2026-12-03) |
| [ADR-006](006-claude-code-first-tool-support.md) | Claude Code is the one supported tool; the others should work, untested | Accepted (maintainer, 2026-12-03) | not started |
| [ADR-007](007-one-product-skill-with-stage-references.md) | Two skills: `product` with the stages as references, and `deliver` | Accepted (maintainer, 2026-12-08) | done (package 0.14.0, `design-docs/adr-007-product-stage-references.md`; check.sh 64/0, smoke.sh 43/0) |
| [ADR-008](008-deliver-without-stops-and-socrates.md) | `/deliver` asks twice: at the plan check and before commits, once per PR; it teaches nothing | Proposed | done (package 0.16.0, learning removed in 0.17.0, commits on a yes in 0.18.0; check.sh, smoke.sh) |

None `Needs review`, `Superseded` or `Rejected` today.
