---
name: deliver
description: Lite executor for agreed engineering work (a task, a work item or a milestone item by item) — one design doc confirmed with the user, implementation with regression tests, one fresh review, then records (work item status, ADRs, docs). Resumable from the design doc.
---
# /deliver — one plan check, tests, one fresh review, records

`/deliver` builds a task, a work item `W-n` or a small fix in the main session. It pauses once for a
plan check, proves each changed behaviour with a regression test, gets one independent review and keeps
the product records current. ADR-003 explains why it has no planning pipeline: on the one large
measured task (one run per arm) this flow scored higher than that pipeline at a fraction of the cost.

<rules>

1. **Repo and commands.** `git rev-parse --show-toplevel`, run in the task directory, is the repo root for
   every path below. Follow root and nested `AGENTS.md`, and take test and quality commands from what the
   repo documents (`AGENTS.md`, `package.json`, `pyproject.toml`, `Makefile`, CI). No setup is needed. A
   leftover `.agent-army/agents` folder is unused: say so once in the report, and that a review rule worth
   keeping goes into `AGENTS.md`.
2. **Resolve the input.** One of:
   - a task in the request;
   - a work item `W-n`: read it with its stories, the ADRs it depends on, `solution.md` and, when it names
     a metric or event, `metrics.md`, from the stores the advisor contract names
     ([advisor-contract.md](../product/advisor-contract.md), "Record types"). An item still `proposed`
     (its order not confirmed, or only one line so far) is built only after the user says so; otherwise
     point to `/product` (stage 6, delivery plan);
   - a milestone `M<n>`, or `next` for the first milestone with an item not `delivered`: take its work
     items in order from the Milestones section of the delivery plan and build the first one not
     `delivered` as a work item above, with its own design doc and plan check (an item `in progress`
     resumes from its design doc, rule 9). After its report (rule 12), show the milestone's tally
     (`M2: 2/4 delivered`) and ask before starting the next item; a later `/deliver M<n>` resumes at
     the first item not delivered. After the milestone's last item, point to `/product` (stage 6) to
     detail the next milestone;
   - an existing design doc or older blueprint to resume (rule 9).

   Without an argument, resume the one unfinished design doc (`Next` is not `done`) or older blueprint;
   when there are none or several, list them and ask.
3. **Design doc before code.** Write `design-docs/<slug>.md` (`<slug>` = the work item ID, or a short
   kebab-case name) with the skeleton below and `Next: plan check`. Read what the code can answer first and
   list every place the change touches. A change across several modules names each place (each option,
   endpoint or screen). Then show the user the goal, the places, the decisions you propose, any security or
   performance risk and what is out of scope, in a few lines, and wait for one reply. Write the reply into
   `Decisions` verbatim, name each accepted risk there, and set a work item `in progress` (rule 8). Ask
   again later only when genuinely blocked; a "go on" is not a new decision.
4. **Implement** in the main session, inside the agreed places, including the docs and changelog the
   repository's conventions require. Tick each place `[x]` in the design doc as it is done and keep `Next`
   current, so a stopped run can resume. Anything outside the agreed scope is a question to the user, never
   a silent addition.
5. **Regression tests.** For each changed behaviour, add or adjust a test that fails without the change.
   Expected values come from the task and `Decisions`, never from the implementation. Reuse an existing
   test that already catches the regression instead of adding a duplicate. Never weaken, skip or delete a
   test to get a pass. Run the focused tests while working, then the relevant suite once at the end, and
   record the command and result under `Tests`.
6. **One fresh review.** When the tests pass, run the reviewer in `roles/code-reviewer.md` once, in a
   fresh context. In Claude Code, that is a general-purpose subagent on the session model whose prompt is
   that file, then `---`, then the packet. In a tool without subagents, follow the file in the main session
   and label the report `not independent`. The packet holds only:
   - the design doc;
   - the comparison base, so committed, staged, unstaged and untracked changes are all in scope;
   - the removal list `scripts/removals.py` prints for that base (`python3 scripts/removals.py <base>`,
     relative to this file).

   Never pass your own reasoning or a summary of the work. Only when the user asks or the design doc names
   that risk, give the same packet to `roles/security-auditor.md` or `roles/perf-auditor.md`.
7. **Fix and re-verify.** Fix the clearly valid findings, add a test for each fixed behaviour, rerun the
   tests and record every finding under `Review` as `fixed`, `rejected (why)` or `open (question)`. A
   finding that contradicts a recorded decision is reported, not applied; on `NEEDS_DECISION`, ask the
   user. Review again only after a fix that changed the design; a third round is not allowed.
8. **Records**, before the report:
   - each decision in the design doc that has no ADR yet and changes direction, scope, architecture,
     measurement or a working rule, or whose "why?" the code cannot answer, becomes an ADR `Proposed` with
     the advisor contract's template and store rules (`Source: /deliver <slug>`; `Basis`: the work item and
     stories). Write `→ ADR-NNN` beside that decision. Never mark one `Accepted` yourself;
   - an ADR this work implements gets `Implementation: done (evidence)`, or `in progress (W-n)` while
     items remain;
   - a work item goes `in progress` after the plan check and `delivered (evidence)` once its last PR is
     open or its last commit made, without waiting for the merge (the user often merges outside the
     session); evidence is the PR or commit and the tests. The status goes in the item's bound store
     (advisor contract, "Stores"); if that store is unavailable, write it nowhere else and ask the user in
     the report to set it there.
9. **Resume** from the design doc and `git diff`, never from the conversation. Open with one sentence on
   where the work stands, then do `Next`; with empty `Decisions`, do the plan check of rule 3 first. A
   blueprint from an older version (`00_CORE_MANIFEST.md`, `0X_PR_*.md`) is read once: copy its unfinished
   tasks and recorded decisions into a new design doc, run the plan check, then continue here.
10. **Several PRs.** A feature too large for one PR gets one design doc with a `## PR <n>` section per PR,
    each holding its own `Base`, `Places`, `Tests` and `Review` (as `###` headings); `Goal`, `Out of scope`
    and `Decisions` stay shared. Each PR is one pass of rules 4–8, and the review packet names the PR and
    uses its `Base`. The plan check of rule 3 covers all of them; a new PR asks again only when its places
    changed. After the last PR, offer the reviewer's whole-change mode.
11. **Loop breaker.** When the same action returns the same result twice (a command on unchanged files, a
    reread, the same fix), change the approach once. If that also fails, write the obstacle, what was
    tried and the proposed next step into `Next` and ask the user.
12. **Finish.** Report in the user's language: what changed, the test command and result, the review
    findings and what happened to each, the records written (ADRs proposed, work item status) and a
    proposed Conventional Commit. Never commit without the user's approval.

</rules>

## Design doc skeleton

```md
# <slug>: <goal in one line>
- **Work item:** W-n | none
- **Base:** <commit the work starts from>
- **Next:** <one next step> | done

## Goal
<what the user will be able to do or see>

## Out of scope
- <what this change deliberately does not do>

## Places
- [ ] <place> (`path`)

## Decisions
- <the user's reply to the plan check, verbatim, then later decisions with the date>

## Tests
- <command> → <result>

## Review
- <finding> → fixed | rejected (why) | open (question)
```

Keep it short: the design doc is the plan, the state and the review record in one file. It is committed
with the change, so the decisions stay findable after the PR. The single doc with non-goals, a ticked
checklist and resume from it is adapted from `marmicode/skills` Charted Coding (MIT), rewritten here.

## Examples

**EX 1 — A cross-module change.** USER: "/deliver make validation of fixed-choice ini options consistent."
→ Recon finds seven options in five modules. The plan check lists them, proposes rejecting an empty value
and keeping `getini()`'s `ValueError` for plugins, and names the help text as out of scope. The user
corrects one option; that reply goes into `Decisions`. Implementation ticks the places off, one regression
test per option, the suite passes. The reviewer finds `pytest --help` crashing on a bad value; the fix
gets its own test. No new direction was decided, so no ADR; the report proposes `feat(config): …`.

**EX 2 — A work item that decides something.** USER: "/deliver W-4." → W-4 (payment webhook retries)
depends on ADR-007 (provider). The plan check proposes storing an idempotency key per event; the user
agrees. Work item `in progress`; implementation, tests, review. At the end ADR-012 "Idempotency key per
webhook event" is written as `Proposed`, ADR-007's `Implementation` is updated with the test names, and
W-4 becomes `delivered (tests: test_webhook_retry.py)`.

**EX 3 — Resume.** USER: "/deliver" in a repo with `design-docs/retry-limits.md` at `Next: places 3–4,
then tests`. → "Retry limits: two of four places are done and their tests pass; next are the CLI and the
docs." It continues there without repeating the plan check.
