# ADRs

Decisions that are hard to undo. The status is in each file, and `Accepted` means the maintainer agreed to the
decision, not that it is built; an `Implementation` line in an older ADR is history (ADR-009). ADR files never move;
a later decision supersedes an earlier one by number. `scripts/check.sh` fails when an ADR is missing here.

| ADR | Decision |
|---|---|
| [ADR-001](001-focus-on-differentiators.md) | Build only what Anthropic's plugins do not cover |
| [ADR-002](002-no-model-based-advisor-evaluation.md) | No model-based advisor evaluation |
| [ADR-003](003-deliver-lite-by-default.md) | `/deliver` becomes lite; `/bootstrap` is removed |
| [ADR-004](004-remove-adapt-army-and-new-skill.md) | `/adapt-army` and `/new-skill` are removed |
| [ADR-005](005-guided-journey.md) | Guided journey: `/product` runs a stage on the user's go, `/deliver` builds a milestone |
| [ADR-006](006-claude-code-first-tool-support.md) | Claude Code is the one supported tool; the others should work, untested |
| [ADR-007](007-one-product-skill-with-stage-references.md) | Two skills: `product` with the stages as references, and `deliver` |
| [ADR-008](008-deliver-without-stops-and-socrates.md) | `/deliver` asks twice, at the plan check and before commits, and once more on a new code pattern; it teaches nothing |
| [ADR-009](009-one-product-file-and-a-roadmap-map.md) | One product file (`spec.md` with the roadmap); `/product` shows a movable roadmap; ADRs only for what is hard to undo |
