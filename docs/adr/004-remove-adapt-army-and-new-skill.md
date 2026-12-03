# ADR-004: `/adapt-army` and `/new-skill` are removed

- Date: 2026-12-03
- Status: Accepted
- Implementation: done (package 0.11.0, PR #13, 2026-12-03)
- Type: process
- Supersedes: ADR-003 decision 5 ("`/adapt-army` stays … `/new-skill` stays"); ADR-002 line "a repeatable
  advisor mistake becomes a skill fix through `/adapt-army`"
- Source: maintainer decision, 2026-12-03

## Context

After 0.10.0 the two skills mostly routed a lesson to its owner (`AGENTS.md`, a repo control or a skill) and
wrote a proposal before doing so. The maintainer saw them installed next to `/deliver` and `/product` and called
them clutter: a lesson is fixed faster by editing the owning file directly, and a new skill is written with the
tool's own skill authoring.

## Decision

1. Remove `.apm/skills/adapt-army`, `.apm/skills/new-skill` and their command wrappers. The package installs
   17 skills: `/deliver`, `/product` and fifteen advisors.
2. `.agent-army/state.json` had no other user and is dropped; the only target-repo state is
   `.agent-army/stores.json`.
3. A correction becomes a direct fix: a rule in `AGENTS.md`, a check in the repository's hooks or CI, or a
   change to the skill in this repository.
4. The old names are listed in `RETIRED` in `scripts/check.sh`. Version 0.11.0 (a skill removed).

## Consequences

- `apm update` may leave the two folders in a user's skill directory; delete them by hand.
- Records in `docs/product/` that plan work for `adapt-army` are history and are not rewritten.
