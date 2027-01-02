# ADR-008: `/deliver` asks twice, at the plan check and before commits, and teaches nothing

- Date: 2026-12-14
- Status: Proposed
- Implementation: done (package 0.16.0, learning removed in 0.17.0, commits on a yes in 0.18.0; check.sh, smoke.sh)
- Type: process
- Supersedes: once accepted, ADR-003 in part (decisions recorded verbatim) and ADR-005 decision 3 in part ("asks
  before the next")
- Source: maintainer feedback, 2026-12-12 to 2026-12-14 (skill feedback notes 20–32, removed once applied; see git history)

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

1. `/deliver` has two planned pauses: the plan check, and the report that asks for a yes to commit, once per PR.
   After that yes a milestone goes straight to the next item's plan check. A change that introduces a code pattern
   several places will follow has one more pause, on its first place: a code layout can only be judged by seeing code
   (0.23.0).
2. Nothing is committed, pushed, opened as a PR or merged without the user's yes. The report lists the proposed
   commits, each with one plain sentence on what it holds.
3. The design doc covers the whole task before the plan check, says when it is done, and holds the decisions in
   force with their reasons. Only what the user agreed to enters `Decisions`; git keeps the history.
4. Learning is not part of this package. `/deliver` has no learning switch and asks no learning question; a
   teaching skill lives outside, with its own rules.

## Basis

The first work item built with `/deliver` outside this repository (two PRs). Judgment, not measurement.

## Alternatives considered

- **Local commits without asking.** Shipped in 0.16.0, removed in 0.18.0: the maintainer lost track of what was
  happening while commits appeared, and one uninterrupted run of several PRs was too much to follow.
- **`socrates` as a third skill, switched on by `/deliver … nauka`.** Shipped in 0.16.0, removed in 0.17.0:
  `/deliver` is not responsible for teaching, and a general skill is what ADR-001 says not to grow.
- **`socrates` as an APM dependency of this package.** Rejected: it would still install with `/deliver` for
  everyone, though `/deliver` no longer uses it.

## Consequences

- The package is back to two skills (ADR-007). Someone who wants to learn from a change installs and calls a
  teaching skill separately.
- Who said what is no longer in the design doc; the reviewer relies on `Decisions` holding only agreed rules.
- A task of several PRs waits after each PR until the user has looked; that is slower, on purpose.

## Revisit when

The user says yes to commits without looking for a quarter, so the second pause only costs time.
