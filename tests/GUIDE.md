# Test guide

Run the deterministic package checks before every commit:

```bash
scripts/check.sh
scripts/smoke.sh
```

`check.sh` validates the review roles in `deliver/roles/` against `docs/role-standard.md`, skill metadata and
the contracts that must agree with each other:

- `/deliver`'s design doc skeleton and its rules name the same fields; it points at the advisor contract for
  records and carries no ADR template copy;
- `/deliver` names exactly the three shipped review roles;
- `code-reviewer` keeps clean-packet isolation and its public API, places/scope, repeated code and data access checks;
- the skill registry in `check.sh` equals the skill folders and command wrappers.

`smoke.sh` creates scratch Git repositories and verifies:

- `deliver/scripts/removals.py` lists deleted, renamed and rewritten content against a base, including
  uncommitted work;
- `product/scripts/progress.py` draws the map (now, next with the recommended step marked, along the way, the
  gates before each release in order) with the stage names and gates of the `product/SKILL.md` map, shows no
  count, percentage or duration, and rejects a release without all its gates, a map without a next step or a
  release, an unknown release, stage or gate state, a repeated gate and a gate that holds without evidence;
- a real `apm install` into a scratch repo deploys the 2 skills with the review roles, the shared advisor
  contract and every stage file under `product/references/`, and no live agent; an update removes a skill the
  package no longer ships (both skipped with a notice when `apm` is not installed);
- `check.sh` fails on a copy of the repository broken in each way ADR-007 guards against: a stage missing
  from the router or from `product/references/`, frontmatter in a stage file, the old cross-folder contract
  pointer, a skill description over 1024 characters, a stage's file its stage never names, a stage named as
  a slash command, and a stage shipped again as its own skill; on an ADR field that says what is built (ADR-009); and
  on a design doc skeleton without
  `Done when` (ADR-008) or a `/deliver` without the folders rule or the yes before a commit.

The suite is offline apart from the locally installed `apm` executable; it does not call an LLM.

## Contract hygiene

`check.sh` also enforces `AGENTS.md` "Changing a contract": a version in `apm.yml` above main's whenever
`.apm/skills` changed; no retired wording (removed skills, roles, checkpoints, cards, fields) in any shipped
Markdown except the migration notes `PHRASE_OK` lists; every skill `references/`, `scripts/` and `roles/` file
named by its `SKILL.md` and every named one present; and the skill scripts compile, with
`deliver/scripts/removals.py` running. `check.sh` runs under macOS's bash 3.2: Python blocks go through
`py_capture`, never a heredoc inside `"$(...)"`.

## Behaviour

Structural checks do not prove that a model follows `/deliver`. The 2026-11-27 and 2026-11-28 experiments
(ADR-003, `docs/product/archive/deliver-experiment-2026-11-27.md`) measured it with hidden tests and a blind judge;
rerun that protocol, not a new suite, when the flow changes materially.

## Product stages

The navigator and its fifteen stages are prose, so `check.sh` proves their structure only (the pointer to the
shared `product/advisor-contract.md`, a stage, an objective, at most 12 rules, every stage routed in
`product/SKILL.md` and present in `product/references/`, links, the description within 1024 characters).
There is no model-based evaluation (ADR-002). Behavior is checked in real use; fix a repeatable
advisor mistake in its stage file.
