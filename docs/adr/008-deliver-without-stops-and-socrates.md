# ADR-008: `/deliver` stops only at the plan check and teaches nothing

- Date: 2026-12-14
- Status: Proposed
- Implementation: done (package 0.16.0, learning removed in 0.17.0; check.sh, smoke.sh)
- Type: process
- Supersedes: once accepted, ADR-003 in part (decisions recorded verbatim) and ADR-005 decision 3 in part ("asks
  before the next")
- Source: maintainer feedback, 2026-12-12 to 2026-12-14 (`skill-feedback/uwagi.md`, notes 20–27)

## Context

1. The maintainer wants to hand over almost all of a work item and be called only for decisions. `/deliver` also
   stopped between the items of a milestone and before every commit.
2. The design doc of the first real work item became a conversation log (quotes, dates, superseded steps),
   because rule 3 asked for the reply verbatim, and it detailed only the first of two PRs, so nobody could
   tell from it when the work ends.
3. Learning while an agent writes the code was a rule in the maintainer's `~/.claude/CLAUDE.md` plus a
   `socrates` skill outside version control. It applied to every run, wanted or not, on one computer only.
   Package 0.16.0 moved both here, as a third skill and a switch in `/deliver`; that mixed two jobs.

## Decision

1. The plan check is the only planned pause of `/deliver`. A milestone goes straight to the next item's plan
   check, which carries the question that matters.
2. Calling `/deliver` allows local commits on the task branch. Push, PR and merge wait for the user. A
   repository rule that forbids commits wins.
3. The design doc covers the whole task before the plan check, says when it is done, and holds the decisions in
   force with their reasons. Only what the user agreed to enters `Decisions`; git keeps the history.
4. Learning is not part of this package. `/deliver` has no learning switch and asks no learning question; a
   teaching skill lives outside, with its own rules.

## Basis

The first work item built with `/deliver` outside this repository (two PRs). Judgment, not measurement.

## Alternatives considered

- **`socrates` as a third skill, switched on by `/deliver … nauka`.** Shipped in 0.16.0, removed in 0.17.0:
  `/deliver` is not responsible for teaching, and a general skill is what ADR-001 says not to grow.
- **`socrates` as an APM dependency of this package.** Rejected: it would still install with `/deliver` for
  everyone, though `/deliver` no longer uses it.

## Consequences

- The package is back to two skills (ADR-007). Someone who wants to learn from a change installs and calls a
  teaching skill separately.
- Who said what is no longer in the design doc; the reviewer relies on `Decisions` holding only agreed rules.
- Unpushed commits can pile up on stacked branches when the user reviews late.

## Revisit when

A local commit causes a cleanup the old approval would have prevented.
