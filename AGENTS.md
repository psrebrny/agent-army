# AGENTS.md — Agent Army source repo

> Universal entry point readable by Claude Code, Cursor, GitHub Copilot, Codex, Gemini, and
> other agentic tools. **This is the SOURCE repo** — you're working on the toolkit itself,
> not a repo where it's already installed.

## What this repo is

**Agent Army** is a deployable toolkit: a lite engineering workflow (`/deliver`) that relies on the target
repository's own tests, hooks and CI, plus product skills that keep decisions and evidence in the repo. This
repo is the source, distributed as an **apm package**. `apm install` deploys only skills (globally with `-g`,
or per repo). There is no setup step, no per-repo profile and no native agent copy: skills take the repo root
from `git rev-parse --show-toplevel` and commands from the repo's own files. The only state in a target repo is
`.agent-army/` (`stores.json` and the navigator's `journey.md`).
ADR-003 (`docs/adr/`) records why 0.10.0 replaced the planning and per-task TDD pipeline with the lite flow
and removed `/bootstrap`.

No build step, no test suite, no installer script — apm is the install mechanism.

## Key files

- `apm.yml` — apm manifest (name, version, `includes`, deps).
- `.apm/skills/` — the 2 skills apm deploys (ADR-007; registry: `CORE_SKILLS` plus `product` in `check.sh`, kept
  equal to the skill dirs and wrappers):
  - one engineering workflow: `/deliver`;
  - `/product`: the navigator (`product/SKILL.md`, with the stage map and the `## Stages` router) and fifteen
    stages in `product/references/<stage>.md` (`product-strategy`, `product-red-team`, `market-research`,
    `business-case`, `validate-product`, `product-spec`, `solution-architecture`, `delivery-plan`, `go-to-market`,
    `positioning-offer`, `first-customers`, `product-metrics`, `ux-review`, `legal-review`, `launch-readiness`;
    list `PRODUCT_STAGES` in `check.sh`), a stage's own files in `product/references/<stage>/`. Stage files have
    no frontmatter, point at the shared contract `../advisor-contract.md` (`advisor-contract:v9`) and name their
    stage. A semantic change to the contract bumps the tag. Stages follow the Prompt Architect shape: purpose,
    `<objective>`, at most 12 `<rules>` (conditional where judgment is needed), `<output_format>`, optional
    `<escalation>`, `<examples>`; `check.sh` enforces the pointer, stage, objective, rule cap and routing.
- `.apm/README.md` — the user-facing catalog:
  stage model, record stores, every skill, the `/deliver` boundary table, ADRs.
- `.apm/SOURCES.md` — attribution for borrowed methods (repo · file · commit · license). Source repo only: APM installs just the skill folders, so each skill also names its source and license inline.
- `.apm/commands/` — thin command wrappers for tools that surface a `command/` dir rather than `skills/`; each just
  points at the matching `.agents/skills/<skill>/SKILL.md`. Claude does not use them: there the skills are native in
  `.claude/skills`. The skills may be installed globally or per repo. (apm's own placement varies by tool/version;
  when a native command isn't registered, invoke the skill directly by its `.agents/skills/…/SKILL.md` path.)
- `.apm/skills/deliver/` — `SKILL.md` (the whole lite flow and the design doc skeleton), `roles/` (the three
  review roles: `code-reviewer`, `security-auditor`, `perf-auditor`), `references/query-tests.md` (read when a
  change touches a query) and `scripts/removals.py` (the removal list for the reviewer's packet).
- `.apm/skills/product/milestone-review.md` — the closing review of a milestone (UX, performance, security), run by
  the navigator; it uses the auditors in `deliver/roles/`.
- `.apm/skills/product/scripts/progress.py` — draws the `/product` map (now, next, along the way, the gates before
  each release) from what the model judged from the records; it reads stage names and which release needs which
  gate from the `product/SKILL.md` map, so there is one copy.
- `docs/role-standard.md` — the quality bar for a review role (source repo only, not shipped).

## Agent architecture

**LLM layer (judgment, can be wrong):** the main session runs `/deliver` (plan check, implementation,
regression tests, records); one fresh review role checks the result:

- `code-reviewer` — once per change; verdict: `APPROVED` / `CHANGES_REQUESTED` / `NEEDS_DECISION`
- `security-auditor` — read-only, secrets + injection scan, when the change touches what it guards
- `perf-auditor` — read-only, measure-first performance audit, when the change touches a schema, growing
  data or a path that runs often; `/product` runs both auditors in the closing review of a milestone before a release

**Control layer:** the target repository's own hooks, pre-commit and CI. Agent Army installs none.

## Working in this repo

No build step. All changes go in `.apm/` (the single source of truth).

**Local "unit" checks (deterministic, zero-LLM) — `scripts/check.sh`.** Validate one piece or everything; it
checks frontmatter, the `docs/role-standard.md` sections, no string `tools:` field (it breaks OpenCode), ≥2
prompt examples and that each role's Output section embeds a fenced skeleton:

```bash
scripts/check.sh code-reviewer    # one role (piece by piece)
scripts/check.sh auditor          # a few (substring match)
scripts/check.sh --skills         # the skills only
scripts/check.sh                  # everything (roles + skills)
scripts/check.sh --pack           # also `apm pack` if apm is installed
```

**Product stages are checked structurally only** (`check.sh`: pointer, stage, objective, rule cap, routing,
links, description length). There is no model-based advisor evaluation; a repeatable advisor mistake found in
use becomes a stage fix in this repo (ADR-004).

**Decisions and roadmap:** Agent Army is run as a product with its own skills: ADRs in `docs/adr/` (read ADR-001 before adding or growing a skill), product records in `docs/product/`.
Each folder has a `README.md` index (ADRs with their decision; living records, experiments with a `Status:`
line, `archive/` for closed notes) that `check.sh` keeps equal to the files: update it in the same change.

**Markdown:** `.markdownlint-cli2.jsonc` sets the structure rules; `scripts/md-hook.sh` (pre-commit) fixes them in staged files and rejects added lines over 120 columns. Wrap by hand at a sentence or clause boundary: an automatic rewrap would split phrases `check.sh` matches on one line.

**Releasing a new version:** bump `version` in `apm.yml` and the version named in `.apm/README.md`. When to
bump: see "Changing a contract" rule 1.

**Smoke test — `scripts/smoke.sh`.** Deterministic gates cover `removals.py` in a scratch repository and a real
APM install of the 2 skills with their bundled files (all stage files included), and that an update
removes a skill the package dropped. See `tests/GUIDE.md` for the full testing guide.

**End-to-end (the real apm path):**

```bash
apm install psrebrny/agent-army --dry-run --target opencode   # preview placement, no writes
```

## Agent quality bar

Every review role must conform to `docs/role-standard.md`. Required sections:
frontmatter (no hardcoded model), Role & Purpose, Principles (BAD/GOOD contrasts),
Scope, Workflow, Output, Edge cases, ≥2 concrete `<prompt_examples>` with real paths.

## Changing a contract

A contract is any shipped file under `.apm/skills/` that tells an agent what to do: a role in
`deliver/roles/`, a skill's `SKILL.md`, the design doc skeleton. These rules
exist because each was broken once and reached `main` unnoticed.

1. **Every merge that changes shipped content bumps the version.** Users learn what changed from it. Bump
   minor when a skill is added or removed or a design doc shape, status or pause changes, patch otherwise.
   `check.sh` fails when `.apm/skills` changed since main and the version in `apm.yml` did not move.
2. **One owner per rule.** A rule lives in the contract of the role or skill that performs it: what a review
   checks lives in `code-reviewer`, the ADR template and store rules in the advisor contract, and `deliver`
   points to them instead of restating them. Before adding a rule, grep whether it already
   exists elsewhere; change that copy instead of adding a second one. A skeleton holds each fact in one field.
3. **Removing or narrowing is a sweep, not an edit.** When a field, status, checkpoint, section or role is
   removed or renamed, or a step becomes conditional (an audit selected by risk), grep `.apm/`, `tests/`
   and `scripts/` for the old name and for wording that assumes the old behavior (`both audits`, `always`,
   the old card name), and fix every hit, including other roles, examples, fixtures and frontmatter
   `description`. Then add the old wording to `RETIRED` in `check.sh` (contract hygiene), which scans every
   shipped Markdown file; only the files `PHRASE_OK` lists there (migration notes) may name it.
4. **Walk the lifecycle before committing a flow change.** A change to statuses, pauses, stage order or
   records is checked on paper against one scenario: a work item `W-n` built in two parts, the plan check, a review
   finding that is fixed and one that contradicts a recorded decision, a stopped run resumed from the design
   doc, the records step (work item `delivered`, one ADR `Proposed`) and the report of each part that asks for a
   yes to its commits. Each status transition and each pause must happen exactly once, in an order every
   contract agrees on. Name the scenario result in the PR body.
5. **Checks run, or the gap is fixed.** Run `scripts/check.sh` and `scripts/smoke.sh` before every commit.
   `check.sh` must parse with macOS's default bash 3.2: run a Python block through `py_capture`, never as a
   heredoc inside `"$(...)"`. If a check cannot run, fix the runner in the same
   change; never work around it silently, and say in the PR body which checks ran.
6. **Keep `SKILL.md` to what every run needs.** A skill folder is installed whole, so put content needed only
   in some runs (a rare fallback, migration of old formats, long tables) in `references/<topic>.md`, and a
   step a program can do exactly (listing removals) in `scripts/<name>.py` (stdlib only,
   read-only unless the skill says otherwise). `SKILL.md` names each file with the condition for reading or
   running it, e.g. "run `scripts/removals.py <base>` for the review packet"; `check.sh` fails on an
   unnamed or missing file. A role contract stays one file: a subagent receives only that file's text.
7. **Shipped text stays general.** A rule must make sense for a library, a CLI, a backend and an app with a screen; one
   that fits only some of them names its condition ("when the change has a visible UI"). A framework, database or
   vendor appears only as an example. A note from one repository is generalised before it lands here; what is true
   only there goes into that repository's `AGENTS.md`.
8. **Review the whole diff against the base before merge**, including removed lines (`git diff
   <base>...HEAD`, or `python3 .apm/skills/deliver/scripts/removals.py <base>`), against rules 1–7. Report what
   was found and fixed in the PR body.

## Hard rules

- Never commit without human approval.
- Never weaken or skip tests/hooks to make something pass.
- Never paste secrets into code or prompts.
- When unsure: ask, don't guess.
