# ADR-009: One product file, a movable roadmap instead of stages to finish, fewer ADRs

- Date: 2026-12-26
- Status: Accepted (maintainer, 2026-12-26)
- Type: product
- Supersedes: ADR-005 in part (decision 1: the map re-judged stage by stage as done; decision 3: milestones list
  work items)
- Source: maintainer feedback from a real product repository, 2026-12-23 to 2026-12-26

## Context

1. The map showed "plan: done" and "build: done" while `must` stories were undelivered and the next milestone was
   being detailed. Product work runs in a loop, and the whole of it cannot be planned.
2. Three files (`spec.md`, `delivery-plan.md`, `journey.md`) overlapped; the maintainer could not tell which was for
   what. The plan only ever grew, and later items had `W-n` numbers that repeated their stories.
3. In under a month one repository collected 40 ADRs, many about screens and measurement that the design doc already
   held, and the `Implementation` line changed with every task: a third of the commits touched `docs/adr/`.

## Decision

1. Stages are areas the work returns to, never "done". Each has a gate for a named release (`first use`, `other
   users`, `selling`). The map shows now, next, along the way and the gates before each release.
2. `spec.md` holds the stories and the roadmap. A later line of the roadmap is a story without a number; a work item
   `W-n` is created with its acceptance, as `proposed`, when its turn comes.
3. The navigator's own state (skips, last snapshot, settled points) lives in `.agent-army/journey.md`.
4. An ADR is only for a decision that is hard to undo: data, privacy, architecture, revenue model. After acceptance
   only its `Status` changes; it never says what is built.
5. Existing repositories move only after the user agrees; until then the old files stay in use.

## Basis

One product repository in daily use, judged by its owner. No other user has tried either layout.

## Alternatives considered

- **Keep `delivery-plan.md` with pruning only.** Once the roadmap lists stories, nothing separates it from the spec.
- **An archive file for delivered items.** The work item store, design docs and git already hold them.

## Consequences

- Records in user repositories change shape, so going back needs a second migration.
- `progress.py` takes new arguments and refuses a map without the gates a release needs.
- Stage numbers stay, so `skip` records remain valid; stage names lose their "done" wording.

## Revisit when

- `spec.md` gets too long to read in one sitting, or the map lets a release go out with a gate nobody saw.
