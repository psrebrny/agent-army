# Agent Army

Agent Army is an [APM](https://microsoft.github.io/apm/) package with two halves: a lite engineering
workflow (`/deliver`) that relies on the repository's own tests, hooks and CI, and sixteen product skills that keep a
product's decisions and evidence in the repository.

## Install once

The skills are generic, so install them once for your user. Every repository you open then has
`/deliver`, `/product` and the rest:

```bash
apm install -g psrebrny/agent-army --target claude   # user scope; or claude | cursor | codex | gemini | copilot | windsurf | opencode
```

A per-repository install (`apm install psrebrny/agent-army --target <tool>` in the repo) works the same.
In Claude Code a personal skill wins over a project skill with the same name. That is harmless here:
all repo knowledge lives in the repository, not in the skills.

## Deliver

`/deliver "<task, work item W-n, milestone M<n> or small fix>"` works in any repository, with no setup:

1. it writes `design-docs/<slug>.md` (goal, every place the change touches, out of scope, proposed
   decisions) and waits for one reply, which it records verbatim;
2. it implements in the main session and ticks the places off;
3. it adds a regression test for each changed behaviour and runs the suite;
4. one fresh `code-reviewer` checks the diff against the design doc: holes, security, missed places, scope,
   conventions, weak tests and public API compatibility;
5. it fixes the valid findings, updates the records (work item status, `Proposed` ADRs for decisions worth
   keeping, docs, changelog) and reports. It never commits without your approval.

Plain `/deliver` resumes the one unfinished design doc. `/deliver M2` builds milestone M2 of the delivery
plan one work item at a time, each with its own plan check, and asks before the next.
A multi-PR feature is one design doc with a section per PR.
ADR-003 in this repository records why 0.10.0 replaced the planning and per-task TDD
pipeline with this flow: on the one large measured task
(one run per arm) it passed the same hidden tests as that pipeline and scored higher in blind review at about
a fifth of the cost.

Test and quality commands come from the repository itself (`AGENTS.md`, `package.json`, `pyproject.toml`,
CI), and so do its hooks, pre-commit and CI: Agent Army installs no controls. In tools without slash commands,
invoke the skill file directly (`<skills dir>/deliver/SKILL.md`, and the same for the other skills).

## The 17 skills

Every skill is optional and callable on its own. Not sure where to start with a product? Run
`/product`: it shows where you stand and, when you say go, walks you through the next stage with its skill.
The full catalog, with inputs, outputs, examples and what reaches `/deliver`, is [`.apm/README.md`](.apm/README.md).

| Skill | Use it for |
|---|---|
| `/deliver` | build or resume agreed work: one plan check, regression tests, one fresh review, records |
| `/product` | where am I on the 14-stage product journey, the one next step, and a guided start of it on your go |
| `/product-strategy` | audience, problem, advantage, features, revenue model, out of scope |
| `/product-red-team` | attack a plan: "Fails if …", cheapest test, kill criterion |
| `/market-research` | competitors, alternatives and prices with dated sources |
| `/business-case` | costs, scenarios, break-even and pricing you can recheck; actual revenue vs plan |
| `/validate-product` | falsifiable experiments and reading their results, incl. post-launch churn |
| `/product-spec` | MVP goal, stories with acceptance and priority |
| `/solution-architecture` | architecture style and stack per layer, recorded as ADRs |
| `/delivery-plan` | walking skeleton and vertical slices as work items for `/deliver` |
| `/go-to-market` | channels as written predictions with budget caps |
| `/positioning-offer` | positioning, offer, objections and DRAFT page copy traced to evidence |
| `/first-customers` | the first paying customers: send cards you send, anonymised tracker, debriefs |
| `/product-metrics` | decision questions, events, collection checks, honest reads |
| `/ux-review` | heuristic review of the paths that matter |
| `/legal-review` | applicability, dated sources, lawyer and accountant questions |
| `/launch-readiness` | launch verdict per area with evidence |

Product skills write conversation results to `docs/product/` and decisions to `docs/adr/` by default;
`.agent-army/stores.json` can bind a record type to a connected tool instead. They never write product
code: anything that becomes code is a work item you hand to `/deliver`.

## Update an installed Army

```bash
apm update -g psrebrny/agent-army    # or without -g for a per-repository install
```

**0.13.3:** `/validate-product` recruits only in verified groups, forums and communities you can join or
post in (checked in the browser when available, across platforms), with a direct link each, reads each place's
rules in full and fits a ready-to-paste post to them, and records where responses will be collected.

**0.13.2:** `/validate-product` writes an experiment's materials out in full (offer wording with price,
script questions, message text) whenever it proposes or changes one, instead of describing what you will do.

**0.13.1:** `/deliver` sets a work item `delivered` and an ADR's `Implementation` to `done` when the work is
built (PR open or commit made, tests pass), without waiting for the merge. `/product` checks with each map
that those PRs and commits reached the default branch and, after you confirm, sets back the ones that
did not (a PR closed without merge).

**0.13.0:** ADR statuses gain `Rejected (date, reason)` and partial supersession (`Accepted; decision N
superseded by ADR-NNN`), and the ADR directory keeps a `README.md` index of status and implementation
(advisor contract v3). Existing ADRs stay valid; add the index the next time an ADR changes. `/product` keeps
a records index in `docs/product/README.md` (living, stale or closed) and, after you confirm, moves closed notes
into `docs/product/archive/`. `/delivery-plan` gives every accepted ADR not yet built a work item (or says
why it needs no code), and `/deliver` asks before building a work item whose order you have not confirmed.

**0.12.0:** `/product` offers to start the next step and, on your go, follows that stage's skill with you,
then returns to the map (ADR-005). `/deliver M<n>` builds a delivery-plan milestone one work item at a time.
`/product-spec` makes the money path (purchase, trial, cancellation, refund, invoice, seats) must scope, so
the build plan covers what the business case charges for.

**0.11.0:** `/adapt-army` and `/new-skill` are removed (ADR-004). `apm update` may leave their folders in
your skill directory: delete them.

**0.10.0:** `/deliver` is the lite flow above. The planning and TDD roles, `/new-agent` and `/bootstrap` are
retired; the three review roles ship inside the `deliver` skill. An unfinished 0.9 blueprint is continued once
by `/deliver` in the new design doc format. `apm update` may leave the retired skill folders (`bootstrap`,
`new-agent`, `ship`) in your skill directory: delete them.

### Remove a 0.9 profile by hand

There is no migration. In a repository that ran `/bootstrap`, clean up in this order: hooks that call
`.agent-army/runtime.py` fail as soon as the file is gone, and a Claude Code hook that fails this way blocks
every tool call.

1. **Keep what you still need.** Move review rules from `.agent-army/agents/`, and the quality commands and
   test or lint policy from `.agent-army/config.json`, into `AGENTS.md`. If you rely on the installed hooks,
   pre-commit or CI, set up the repository's own first.
2. **Remove everything that calls `runtime.py`:**
   - the agent-turn hooks: `.apm/hooks/agent-army-*.json`, `.claude/apm-hooks.json`, and the entries that
     mention `agent-army` in your tool's hook settings (`.claude/settings.json`, or the hooks folder under
     `.codex`, `.cursor`, `.github`, `.gemini` or `.windsurf`);
   - in the git pre-commit hook (`.git/hooks/pre-commit`, or the folder `core.hooksPath` names, such as
     `.husky/`), the `# agent-army-owned` line, the `# agent-army-package:` line and the `runtime.py precommit`
     line below them; delete the file if nothing else is left;
   - `.github/workflows/agent-army-quality.yml`.
3. **Delete the profile:** `.agent-army/runtime.py`, `.agent-army/config.json` and `.agent-army/agents/`.
   **Keep** `.agent-army/stores.json`: the product skills use it. Delete `.agent-army/state.json`
   (0.11.0 no longer uses it). If bootstrap created `apm.yml` (named `agent-army-profile`), delete it and its `apm.lock.yaml`.
4. **Clean `AGENTS.md`:** the block between `agent-army:feedback-router:start` and `:end`, and the sections
   bootstrap wrote about the agent roster, delegation and review rules, PR execution state and model routing.
   Remove a `CLAUDE.md` that only points to it if you do not want it.
5. **Remove the rest:** the `.agent-army/` entry in `.gitignore` or `.git/info/exclude` if you no longer want
   the folder ignored, and `agent-army-*` native agent copies from 0.4 or earlier (under `.claude/agents`,
   `.codex/agents`, `.cursor/agents`, `.github/agents`, `.gemini/agents`, `.opencode/agents`, `.apm/agents` or
   `.windsurf/skills`).

## Keeping it current

When you correct an agent or find a recurring workflow gap, put the lesson where it will be read: a rule in
`AGENTS.md` (which the reviewer reads), a check in the repository's own hooks or CI, or a local skill. A defect
in an Agent Army skill itself is fixed in this repository. Core skills stay APM-managed.

## Development

```bash
scripts/check.sh
scripts/smoke.sh
```

Never commit from this repository without human approval.
