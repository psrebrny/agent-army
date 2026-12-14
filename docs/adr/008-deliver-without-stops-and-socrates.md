# ADR-008: `/deliver` stops only at the plan check; learning is a switch, taught by `socrates`

- Date: 2026-12-14
- Status: Proposed
- Implementation: done (package 0.16.0; check.sh, smoke.sh)
- Type: process
- Supersedes: once accepted, ADR-003 in part (decisions recorded verbatim), ADR-005 decision 3 in part ("asks
  before the next") and ADR-007 decision 1 in part (the package ships two skills)
- Source: maintainer feedback, 2026-12-12 to 2026-12-14 (`skill-feedback/uwagi.md`, notes 20–26)

## Context

1. The maintainer wants to hand over almost all of a work item and be called only for decisions. `/deliver` also
   stopped between the items of a milestone and before every commit.
2. The design doc of the first real work item became a conversation log (quotes, dates, superseded steps),
   because rule 3 asked for the reply verbatim, and it detailed only the first of two PRs, so nobody could
   tell from it when the work ends.
3. Learning while an agent writes the code was a rule in the maintainer's `~/.claude/CLAUDE.md` plus a
   `socrates` skill outside version control. It applied to every run, wanted or not, on one computer only.

## Decision

1. The plan check is the only planned pause of `/deliver`. A milestone goes straight to the next item's plan
   check, which carries the question that matters.
2. Calling `/deliver` allows local commits on the task branch. Push, PR and merge wait for the user. A
   repository rule that forbids commits wins.
3. The design doc covers the whole task before the plan check, says when it is done, and holds the decisions in
   force with their reasons. Only what the user agreed to enters `Decisions`; git keeps the history.
4. `nauka` (or `learn`) at the end of the request turns learning on. `/deliver` owns when (before implementing,
   before the report); `socrates` owns how. Without the switch no learning question is asked.
5. `socrates` ships in this package and `/deliver` reads `../socrates/SKILL.md`, as it already reads the advisor
   contract from `../product/`.

## Basis

The first work item built with `/deliver` outside this repository (two PRs). Judgment, not measurement.

## Alternatives considered

- **Fetch `socrates` from GitHub during a run.** Rejected: needs the network, and unpinned instructions would
  enter a session unreviewed. APM already fetches it at install time.
- **A separate repository as an APM dependency.** Possible later; today a second repository, version and
  release for one small skill with one user.
- **Depend on the original `bevibing/socrates-skill`.** Rejected: ours differs where it matters (facts before
  questions, an exit to the answer, the piece the user writes, the code walkthrough).
- **Keep the learning rule in `CLAUDE.md`.** Rejected: loaded in every session, on one computer.

## Consequences

- A third description is loaded in every session (about 1000 characters), against the reason for ADR-007.
- `socrates` is a general skill, close to what ADR-001 says not to grow. It stays because `/deliver` uses it; it
  gets no features of its own beyond that.
- Who said what is no longer in the design doc; the reviewer relies on `Decisions` holding only agreed rules.
- Unpushed commits can pile up on stacked branches when the user reviews late.

## Revisit when

`nauka` goes unused for a quarter (move `socrates` out), a local commit causes a cleanup the old approval would
have prevented, or someone needs `socrates` without the rest of the package.
