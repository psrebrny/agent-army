# ADR-003: `/deliver` becomes lite; `/bootstrap` is removed

- Date: 2026-11-28
- Status: Accepted; decision 5 superseded by ADR-004
- Implementation: done (package 0.10.0, 2026-11-29; notes at the end)
- Type: process
- Supersedes: ADR-001 decision 1 in part ("`/deliver` and `bootstrap`" as differentiators)
- Source: maintainer session; experiments of 2026-11-27 and 2026-11-28

## Context

Two experiments compared the full `/deliver` pipeline with a plain prompt, a "lite" prompt, Claude Code
built-ins and an external pack, with hidden tests and blind judges
([deliver-experiment-2026-11-27.md](../product/archive/deliver-experiment-2026-11-27.md),
[deliver-next.md](../product/archive/deliver-next.md) "Round 1, first runs").

1. On the big task, lite (one plan confirmation, regression tests, one final reviewer) scored highest in
   both judgings: 28/30 and 26/30. It cost 2.3× plain.
2. Full `/deliver` with a tailored profile cost 11× plain. It scored 22 both times and was the only arm
   that broke a public API (`getini` raised `UsageError`); none of its 17 agents caught it.
3. Built-ins (plan mode + `/code-review`) scored 23 at about the cost of lite. `obra/superpowers` scored 22
   at 1.5× lite.
4. The tailored profile showed no measurable gain. The maintainer confirmed that it is not a differentiator.
5. Under Sonnet the full pipeline skipped steps and wrote false "done" and "as agreed" claims.
6. Lite as tested kept no state. A run that stops midway cannot resume from anything but `git diff`.

## Decision

1. **`/deliver` runs one lite flow, with no profile required:**
   1. Resolve the input: a task, a `W-n` work item (with its story, ADRs, `solution.md` and `metrics.md`
      when relevant) or an existing design doc to resume.
   2. Write the design doc `design-docs/<slug>.md`: goal, out of scope, the places checklist, test command,
      next step. Show it to the user and wait for one reply. Record the user's decisions in it verbatim.
   3. Implement in the main session and tick the places off as they are done.
   4. Add a regression test for each changed behaviour that fails without the change. Run the relevant
      suite: the repo's own commands (`AGENTS.md`, `package.json`, `pyproject.toml`).
   5. Run one fresh reviewer on the diff and the design doc: holes, security, missed places, scope against
      the design doc, conventions (changelog, docs), weak tests, public API compatibility.
   6. Fix the clearly valid findings and rerun the tests.
   7. Records:
      - Propose an ADR (`Proposed`, shared template) for each decision in the design doc that meets the
        README "When" rule.
      - Update the `Implementation` field of the ADRs the work implemented.
      - Set the work item to `delivered`.
      - Update docs and the changelog.
   8. Report. Nothing is committed without approval.

   Multi-PR work is one design doc with a section per PR; each PR is one lite run.
2. **Removed from `/deliver`:**
   - `planning-analyst`, `architect`, `plan-reviewer`, the per-task `tester` and `coder`;
   - per-task, closure and whole-feature audits;
   - interaction cards, the two modes and the `interaction-pace` block;
   - the Scope Profile, bottleneck routing and the effort policy (a review runs on the session
     model);
   - status tables.

   The loop breaker stays as one rule.
3. **Roles kept:**
   - `code-reviewer` is the final reviewer and its contract carries the checklist above;
   - `security-auditor` and `perf-auditor` run only on request or when the design doc flags the risk.

   `docs-writer` is folded into step 7.
4. **`/bootstrap` is removed** with everything only it installed: the generator and migrations, the runtime,
   hook primitives, the pre-commit shim, the owned CI template, tool descriptors, package manifests and the
   package-local team resolver. Repos keep their own hooks, pre-commit and CI. The three review roles ship in
   `deliver/roles/`; there are no local role overrides (a repo review rule goes in `AGENTS.md`). Old 0.9
   profiles are deleted by hand from a list in the README; there is no migration code. (Maintainer correction,
   2026-11-29, replacing "bootstrap sets up controls only".)
5. **`/new-agent` is retired.** `/adapt-army` stays, with a check per rule and a way to remove rules.
   `/new-skill` stays.
6. **Product skills stay.** References to `architect`, `tester` and audit evidence in `delivery-plan`,
   `solution-architecture`, `product-metrics`, `launch-readiness` and the README are swept to the new flow.

## Basis

The two experiment records above. One run per cell, one judge model per round, a persona instead of a real
user, and multi-PR work was not tested.

## Alternatives considered

- **Keep the full pipeline as an opt-in mode.** Rejected: no run showed it beating lite, it is the largest
  surface to maintain, and Sonnet does not follow it faithfully.
- **Built-ins only (plan mode + `/code-review`).** Rejected as the default:
  - it scored 3 points below lite;
  - it keeps no state and writes no ADRs;
  - it is Claude-only, and the package also targets Codex, Copilot and OpenCode.
- **Adopt `obra/superpowers`.** Rejected: it cost more than lite and did not score higher, and it is a
  third-party pack to track.
- **Adopt `marmicode/skills` Charted Coding.** Rejected as the default because its cycle depends on
  `it.todo` and JSDoc tags, while the maintainer also works outside TypeScript. Taken from it instead:
  - the design doc with non-goals and a places checklist;
  - progress ticked in that file;
  - resume from the doc.
- **Haiku as the default model.** Not tested: every baseline is Sonnet.

## Consequences

- Most of `/deliver` (571 lines plus references) and six role contracts are deleted. Less to maintain, but
  users of a 0.9
  profile clean it up by hand; the version bump is minor and breaking.
- Lite with a state file and the ADR step was not measured as such. After the change, one confirmation run
  on the 2026-11-27 pytest task must reach 22/22 hidden tests and keep the `getini` contract.
- Repos that relied on hooks, pre-commit or CI owned by Agent Army replace them with their own.
- Repos that relied on per-task audits lose them unless they ask for a security or perf pass.

## Revisit when

1. A multi-PR feature delivered with lite misses something a per-PR plan review would have caught.
2. The confirmation run scores below the 2026-11-28 lite result, or its cost exceeds 1.5× that run.
3. Quarterly with ADR-001 (next 2027-01-30): do the Claude Code built-ins now cover the state file and ADR
   step? If so, shrink `/deliver` to a rule set on top of them.

## Implementation notes

done (branch `feat/deliver-lite`, package 0.10.0, 2026-11-29): `/deliver` rewritten; planning and TDD roles,
`/new-agent`, `/bootstrap` (with its tests and fixtures) and the deliver references removed; the three review
roles moved to `deliver/roles/`; `check.sh` 116/0 and `smoke.sh` 15/0. One fresh review of the whole diff was
done and its findings in contracts, scripts and docs were fixed (not reviewed again). The confirmation run on the
pytest task has not been done yet; it is tracked by "Revisit when" item 2.
