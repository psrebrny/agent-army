# Agent Army

Agent Army is an [APM](https://microsoft.github.io/apm/) package with two halves: a lite engineering
workflow (`/deliver`) that relies on the repository's own tests, hooks and CI, and `/product`, which runs 15
product stages that keep a product's decisions and evidence in the repository.

## Install once

The skills are generic, so install them once for your user. Every repository you open then has
`/deliver` and `/product`:

```bash
apm install -g psrebrny/agent-army --target claude   # user scope; or claude | cursor | codex | gemini | copilot | windsurf | opencode
```

A per-repository install (`apm install psrebrny/agent-army --target <tool>` in the repo) works the same.
Declare the tool in the repository's `apm.yml` too (`targets: [claude]`): when its folder is gitignored, a
fresh clone has nothing to detect and `apm install` stops with "No harness detected".
In Claude Code a personal skill wins over a project skill with the same name. That is harmless here:
all repo knowledge lives in the repository, not in the skills.

## Deliver

`/deliver "<task, story S-n, work item W-n, milestone M<n> or small fix>"` works in any repository, with no setup:

1. it writes `design-docs/<slug>.md` for the whole task, every part included (goal, when it is done, every place
   the change touches, out of scope, proposed decisions, new folders and conventions) and waits for one reply;
   the doc then holds the decisions in force and why, not the conversation;
2. it implements in the main session and ticks the places off, starting from the simplest version that works;
3. it adds a regression test for each changed behaviour and runs the suite;
4. in Claude Code the built-in `/code-review` hunts correctness bugs; then one fresh `code-reviewer` checks the
   diff against the design doc: holes, security, missed places, scope, conventions, needless complexity, weak
   tests and public API compatibility;
5. it fixes the valid findings, updates the records (work item status, `Proposed` ADRs for decisions worth
   keeping, docs, changelog), and reports: how the app behaves after the change, the change's data flow as
   `file:line` steps, the other places worth your look, what you can skip, and the commits it proposes, each in
   one plain sentence. Nothing is committed, pushed or merged
   without your yes.

Plain `/deliver` resumes the one unfinished design doc. `/deliver M2` builds milestone M2 of the roadmap
one story at a time, each with its own plan check.
A task is one branch and one PR; a large one is built in parts, one design doc with a section per part and a
report after each part.
ADR-003 in this repository records why 0.10.0 replaced the planning and per-task TDD
pipeline with this flow: on the one large measured task
(one run per arm) it passed the same hidden tests as that pipeline and scored higher in blind review at about
a fifth of the cost.

Test and quality commands come from the repository itself (`AGENTS.md`, `package.json`, `pyproject.toml`,
CI), and so do its hooks, pre-commit and CI: Agent Army installs no controls. In tools without slash commands,
invoke the skill file directly (`<skills dir>/deliver/SKILL.md`, and the same for `product`).

## The two skills

| Skill | Use it for |
|---|---|
| `/deliver` | build or resume agreed work: one plan check, regression tests, one fresh review, records |
| `/product` | what is now, what is next, what the next release still needs, the one next step, and running the stage that does the job |

`/product` shows the map whenever it starts or resumes a stage and picks the stage from what you ask for; you
never type a stage name. Its 15 stages: strategy (audience, problem, revenue model), red team (attack a
plan), market research (competitors and prices with dated sources), business case (costs, break-even,
pricing, actuals vs plan), validation (falsifiable experiments, ready-to-send materials), spec (MVP stories
with acceptance), solution architecture (stack per layer as ADRs), delivery plan (the roadmap and the
next work item for `/deliver`), go-to-market (predictions with budget caps), positioning and offer (DRAFT copy
traced to evidence), first customers (send cards you send, debriefs), metrics (decision questions, events,
honest reads), UX review, legal review, launch readiness. The full catalog, with inputs, outputs, examples
and what reaches `/deliver`, is [`.apm/README.md`](.apm/README.md).

Product stages write conversation results to `docs/product/` and decisions that are hard to undo to `docs/adr/` by
default;
`.agent-army/stores.json` can bind a record type to a connected tool instead. They never write product
code: anything that becomes code is a work item you hand to `/deliver`.

### From a per-repository install to the global one

1. In the repository, run `apm uninstall psrebrny/agent-army` (with `targets` declared as above, so APM does
   not write to other tools' folders) and look for leftovers in `.claude/skills/` and `.agents/skills/`
   (gitignored folders do not show in `git status`).
2. In its `AGENTS.md`, delete every pointer to skills or agents inside the repository
   (`grep -nE '\.(claude|agents)/(skills|agents)|/ship|/bootstrap|/adapt-army' AGENTS.md`) unless that file
   is the repository's own. Nothing replaces them: the global skills need no entry there. A repository set up
   by 0.9 or older also needs the steps under "Remove a 0.9 profile by hand".

## Update an installed Army

```bash
apm update -g psrebrny/agent-army    # or without -g for a per-repository install
```

**0.23.1:** the rules added in 0.23.0 no longer assume a web app on Postgres. The performance auditor runs for a schema
or index change, growing data or a path that runs often, not for every query. A milestone gets all three closing
reviews only before a release, otherwise those its work touched. A repository that wants more says so in its
`AGENTS.md`, and that wins. Older reviewer rules tied to React are general too.

**0.23.0:** `/deliver` asks a question that waits for you, PR comments included, before any commit, push or merge, and
never merges over it. The change decides on the auditors, named at the plan check: performance for queries and stored
data, security for sign-in, access rules and personal data. A new code pattern is shown on one place before it is
copied. Every bug a review finds leaves a test seen failing without the fix, also in the sibling places. Server
queries get tests for the number of requests and the query plan; the reviewer also checks repeated code, data access,
target size, contrast and focus. `/product` closes a milestone only after a UX, performance and security review
(`docs/product/milestone-review.md`), gives open technical debt a place in the order, and keeps every product idea as
a `draft` story in `spec.md`, never in the brief (advisor contract v9).

**0.22.0:** `/product` shows a movable roadmap (now, next, along the way, the gates before each release) instead of
stages to finish, and names the model and effort for the next step (ADR-009). `spec.md` is the one product file: it
holds the roadmap, whose later lines are stories without `W-n` numbers; a work item is created, as `proposed`, only
when its turn comes. `/product`'s own state moves to `.agent-army/journey.md`. On its first run in a repository with
`docs/product/delivery-plan.md` or `journey.md` it offers the move and waits for your yes. ADRs are only for decisions
that are hard to undo and lose the `Implementation` line (older ones keep it as history). `/deliver` takes a story
(`/deliver S-8`) and keeps the statuses of all stories current (advisor contract v8).

**0.21.1:** your yes to a merge, or your own request to merge, accepts the task's `Proposed` ADRs without another
question, and `/deliver` also runs when you ask to commit or merge a work item that has a design doc.

**0.21.0:** the design doc names a model and effort for the implementation and for the review (`Models`),
picked at the plan check by the traps the code showed, not by the model the session runs on. When the
implementation model differs, `/deliver` stops after the plan check and suggests `/clear`, the switch and
`/deliver <slug>`. The reviewer runs on the review model, the records step on `sonnet`, and a run stuck on the
same failing test names a stronger model in `Next`. Older design docs without `Models` still resume.

**0.19.0:** a task is one branch and one PR: a large one is built in `## Part <n>` sections whose commits go to
the same PR (older design docs with `## PR <n>` still resume). The task branch is created without an upstream, so a
push never lands on the default branch. In Claude Code `/deliver` runs the built-in `/code-review` for
correctness before its own reviewer. The report opens with how the app behaves after the change and walks the
change's data flow. Story statuses follow the work items (`planned`, `partial`, `delivered`); `/deliver` and
`/product` both check that the records they read are current. The ADR index lists only ADR and decision
(advisor contract v6); remove its status and implementation columns.

**0.18.2:** when `/deliver` marks a work item delivered, it also updates the delivery plan's `Conversation state`
and the ADR index row, not only the ADR and the work item.

**0.18.1:** the number of places `/deliver` asks you to look at depends on how complex the change is, no longer a fixed
limit of three.

**0.18.0:** `/deliver` no longer commits on its own, as it did since 0.16.0: it leaves the work uncommitted, reports,
lists the commits it proposes and waits for your yes, after each PR when there are several. The report names at
most three places worth your look. The plan check also shows new folders, what each layer may import and
conventions set for the first time. The work starts from the simplest version and groups files by topic before a
folder becomes a mix; the reviewer reports needless complexity and misplaced files.

**0.17.0:** the `socrates` skill and the learning switch of `/deliver`, both added in 0.16.0, are removed:
`/deliver` builds, and teaching is not its job (ADR-008). Updating deletes the installed `socrates` folder. To keep
using it, copy it out of the skill directory first and put it back after the update.

**0.16.0:** `/deliver` has one planned pause, the plan check (ADR-008): a milestone goes straight to the next
item's plan check, work is committed locally on the task branch, and push, PR and merge wait for you. A
repository whose `AGENTS.md` forbids commits keeps that rule; allow local commits there if you want them. The
design doc covers every PR from the start, gains `Done when`, and holds the decisions in force instead of
quotes; older design docs still resume.

**0.15.0:** `/product` details only the next milestone; later ones are one line per item plus a `Do not lose`
list, and once the skeleton is `ready` the next step is `/deliver`. The architecture stage first lists every
layer and asks what you know and want to build by hand, says when user data can be lost, takes vendor claims
only from the vendor's own page, covers caching, decides the backend separately from the vendor, and keeps
what you put off under `Later`. An ADR is offered for acceptance only when every option you named is assessed.
A warning you answered does not come back, and a correction of the skill is noted in the same turn (advisor
contract v5). Existing records stay valid.

**0.14.0:** two skills instead of 17 (ADR-007). The 15 product advisors are now stages inside `/product`
(`product/references/<stage>.md`); their slash commands (`/validate-product`, `/legal-review`, …) are gone.
Tell `/product` what you need, or say go to the step it offers; it shows the map whenever it starts or
resumes a stage. Records, stage numbers and the advisor contract are unchanged. After `apm update`, run
`apm install` once (both with `-g` for a global install): it removes the 15 old skill folders (checked for a
per-repository install in `scripts/smoke.sh`).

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

In a repository with an `apm.yml`, third-party skills go through APM as well. Agent Army installs no
`AGENTS.md`, so paste the rule into the repository's own:

```md
Install third-party skills with `apm install <repo>/<path>#<commit>`, never by copying. Read the skill first,
pin the commit, gitignore its folder, and check the lockfile diff.
```

## Development

```bash
scripts/check.sh
scripts/smoke.sh
```

Never commit from this repository without human approval.
