---
name: deliver
description: Lite executor for agreed engineering work (a task, a story, a work item or a milestone story by story) — one design doc confirmed with the user, implementation with regression tests, one fresh review, then records (work item status, ADRs, docs). After the plan check it works without stopping up to the report, except to switch to the model the design doc picks for the work or to show the first place of a new code pattern; nothing is committed, pushed or merged without the user's yes. Resumable from the design doc; also use it when asked to commit or merge a work item that has one.
---
# /deliver — one plan check, tests, one fresh review, records

`/deliver` builds a task, a story `S-n`, a work item `W-n` or a small fix in the main session. It has two
planned pauses: the plan check, and the report that asks for a yes to commit. A change that introduces a code
pattern has one more, on its first place (rule 4). Between them the user is asked only for a decision the work is
blocked on, or to switch to the model the design doc picks for the work. It proves each changed behaviour with a
regression test, gets one independent review and keeps the product records current.
ADR-003 explains why it has no planning pipeline: on the one large measured task (one run per arm) this flow
scored higher than that pipeline at a fraction of the cost.

<rules>

1. **Repo and commands.** `git rev-parse --show-toplevel`, run in the task directory, is the repo root for
   every path below. Follow root and nested `AGENTS.md`, and take test and quality commands from what the
   repo documents (`AGENTS.md`, `package.json`, `pyproject.toml`, `Makefile`, CI). Code, comments and test
   names use the language `AGENTS.md` sets; when it sets none, propose one at the plan check instead of
   copying the existing code. No setup is needed. A leftover `.agent-army/agents` folder is unused: say so
   once in the report, and that a review rule worth keeping goes into `AGENTS.md`.
2. **Resolve the input.** One of:
   - a task in the request;
   - a work item `W-n`, with its stories, the ADRs it depends on, `solution.md` and, when it names a metric
     or event, `metrics.md`, from the stores the advisor contract names
     ([advisor-contract.md](../product/advisor-contract.md), "Record types"). Read only the sections that
     name this item, its stories or those ADRs: search for the IDs, never print a whole record. When the item
     is still `proposed`, say so at the plan check, with any earlier roadmap line it jumps; the yes there
     confirms the item too;
   - a story `S-n`: build its open work item. When it has none, create one as `proposed` in the bound store
     (contract, "Work item") and, in the same step, name it in the status of every story it covers and on the
     roadmap; then go on as above;
   - a milestone `M<n>`, or `next` for the first milestone with something not delivered: take its lines in
     order from the Roadmap (contract, "Record types") and build the first one not delivered as a story above (a line
     without a story gets its item the same way), with its own design doc and plan check; one `in progress`
     resumes from its design doc (rule 9). Its report (rule 12) carries the milestone's tally, counted
     then (`M2: 2/4 delivered`); after the yes to its commits, go straight to the next line's plan check.
     After the milestone's last line, point to `/product` for the milestone's closing review;
   - an existing design doc or older blueprint to resume (rule 9).

   Without an argument, resume the one unfinished design doc (`Next` is not `done`) or older blueprint;
   when there are none or several, list them and ask.
3. **Design doc before code.** Write `design-docs/<slug>.md` (`<slug>` = the work item ID, or a short
   kebab-case name) with the skeleton below and `Next: plan check`. Read what the code can answer first and
   list every place the change touches. A change across several modules names each place (each option,
   endpoint or screen). Check the records this item reads (its work item, stories, the ADRs it depends on, the
   roadmap) against ADR statuses, work item statuses and `git log`: fix a stale status or next-step line
   those settle and show the rest at the plan check. Never assume `/product` ran before or will run after.
   Copy what the work needs from them (acceptance, limits, each ADR's decision) into the design doc, so
   nobody has to reopen them.
   The first version covers the whole task, every part included (rule 10), and `Done when`
   says in one sentence when it is finished, with the acceptance as a checklist. Then show the user the goal,
   when it is done, the places, the decisions you propose, any security or performance risk, what is out
   of scope and `Models`, in a few lines. `Models` names the model and effort for the implementation and for
   the review: the cheapest that should get it right the first time with margin, judged by the traps the code
   showed. Go higher when an error would be costly or would not show in tests, lower when it is cheap and a
   test catches it at once; never keep a model only because the session runs on it. Name the deciding trap,
   or `none: tests catch it`. In Claude Code the models are `haiku`, `sonnet` and `opus`; elsewhere use the
   tool's own names, or `session` where the tool cannot choose.
   When the change adds folders or a layer, or sets a convention for the first time (state, routing, naming),
   show that too: the folder tree, what each layer may import and the convention you propose.
   For each new piece with its own logic (a module, service, endpoint, screen, command), find the closest existing
   one and say what happens to it: reused, its shared part extracted in this change, or written differently and why.
   Name the auditors the change needs (rule 6).
   Then wait for one reply. Write what was agreed, accepted risks included, into `Decisions` as the rules now
   in force with their reason, grouped by topic: never quote the conversation, and no speakers or dates. Only
   what the user agreed to goes there. When a decision changes, rewrite its line; git keeps the history.
   Then move `Next` past the plan check, which records the agreement, and set a work item `in progress`
   (rule 8). When the implementation model or effort differs from the session's, stop there and suggest
   `/clear`, switching to them and `/deliver <slug>`. Ask again later only when genuinely blocked.
4. **Implement** in the main session from the design doc and the code, inside the agreed places, including
   the docs and changelog the repository's conventions require. Open a record again only when the design doc
   does not answer a question, then add the answer to it. Tick each place `[x]` in the design doc as it is
   done and keep `Next` current, so a stopped run can resume. Anything outside the agreed scope is a question
   to the user, never a silent addition; the exceptions are a grouping move (Folders, below) and the same
   mistake in a sibling place (rule 7).
   - **Simplest first.** Before writing a piece with its own logic, name the simplest version that could work and
     what exactly breaks it, and add only what fixes that. When two problems need two guards, look for one
     design that has neither problem. When rewriting, ask the same of every old guard instead of carrying it
     over; a guard against data loss or a security hole goes only when the new design covers that case. Name
     each dropped guard in the report.
   - **New pattern.** When the change introduces a pattern that several places will follow (how an endpoint
     validates input, how a screen holds its state), build one place first, with its test, set `Next: yes to the
     pattern`, show it as `file:line` with the choices it makes, and wait for one reply before copying it to the
     rest. What was agreed goes into `Decisions`, and a convention that outlives the task into `AGENTS.md` in the
     same part. Only a new pattern has this pause, once.
   - **Folders.** Before adding a file, look at its folder: when it already mixes topics, or would with this
     file, group it by topic first (only paths and imports change). Stage that move and leave later edits
     unstaged, so it can become its own commit (rule 12). A grouping the plan check did not show is
     added to `Places` and named in the report, without a question.
5. **Regression tests.** For each changed behaviour, add or adjust a test that fails without the change.
   Expected values come from the task and `Decisions`, never from the implementation. Reuse an existing
   test that already catches the regression instead of adding a duplicate. Never weaken, skip or delete a
   test to get a pass. When the change adds or alters a query to a server or database, read
   `references/query-tests.md` before the plan check. Run the focused tests while working, then the relevant suite
   once at the end. `Tests` holds the command and its last result only. Tick a `Done when` item only with evidence
   (a test, a check you ran); one that needs the user (a real device, a deployment) stays open and goes in the
   report.
6. **One fresh review.** When the tests pass, review once. In Claude Code, when the Skill tool lists the
   built-in `code-review`, first run it on the change since `Base` (committed and uncommitted) for correctness
   bugs, at its default level (never `max` or `ultra` unless the user asks); then run the reviewer in
   `roles/code-reviewer.md` in a fresh context, its packet opening with `Correctness: reviewed separately`.
   Without `code-review`, the reviewer alone covers both. In Claude Code the reviewer is a general-purpose
   subagent with the review model and effort from `Models` (the session's when the design doc has none),
   whose prompt is that file, then `---`, then the packet. In a tool without subagents, follow the file in
   the main session and label the report `not independent`. The packet holds only:
   - the design doc;
   - the comparison base, so committed, staged, unstaged and untracked changes are all in scope;
   - the removal list `scripts/removals.py` prints for that base (`python3 scripts/removals.py <base>`,
     relative to this file).

   Never pass your own reasoning or a summary of the work. The change itself decides on the
   auditors, which get the same packet: `roles/perf-auditor.md` when it changes a schema or an index, or a query or
   loop over data that grows or on a path that runs often; `roles/security-auditor.md` when it touches sign-in,
   permissions, access rules, personal data or what leaves the app; either one when the user or the repository's
   rules ask. Otherwise the code reviewer's own checks are enough.
7. **Fix and re-verify.** Fix the clearly valid findings. Add a test for each fixed behaviour and see it fail
   without the fix: before writing the fix, or by undoing the fix in a scratch copy. Rewrite a test that passes
   either way; a finding no test can catch says why. Look for the same mistake in the sibling places (the other
   modules, endpoints or screens) and fix it there with a test too, adding them to `Places`. Rerun the tests and
   record every finding of each review once under `Review`, with its current outcome: `fixed` with its test,
   `rejected (why)`, `open (question)` or `deferred (where it went)`.
   The user's PR comments, unsent ones included, are findings too: propose a reply to each with its outcome, and
   post it with the push the user agreed to (an unsent one is answered in the report). Leave the thread of an
   `open` one unresolved. A finding that contradicts a recorded decision is reported, not applied; on
   `NEEDS_DECISION`, ask the user. Review again only after a fix that changed the design; a third round is not allowed.
8. **Records**, always, before every report. Where subagents exist, a general-purpose subagent in a fresh
   context (in Claude Code on `sonnet`) does this step: its prompt is this rule, the design doc's path, the
   comparison base and the evidence (tests, PR). It finds the affected records itself, edits only repo
   records (never code, never a commit, never an external store, never an ADR `Accepted`, never the work
   item's own status) and returns at most ten lines: each file with what changed, the ADRs it proposed, open
   questions. In the last part it writes the records as of delivery; the main session sets the item's status
   (plan check, last commit). Check its result with `git diff --stat`, not by rereading the records. Without
   subagents, do it in the main session. Then set `Records: done`; a later change to code or the design doc
   sets it back to `pending`.
   - a decision in the design doc that is hard to undo (data, privacy, architecture) and has no ADR yet
     becomes an ADR `Proposed` with the advisor contract's template and store rules (`Source: /deliver
     <slug>`; `Basis`: the work item and stories); write `→ ADR-NNN` beside it. Every other decision stays in
     the design doc with its reason. Never mark one `Accepted` yourself;
   - a work item goes `in progress` after the plan check and `delivered (evidence)` once its last
     part is committed, without waiting for the merge (the user often merges outside the
     session); evidence is the PR or commit and the tests. The status goes in the item's bound store
     (advisor contract, "Stores"); if that store is unavailable, write it nowhere else and ask the user in
     the report to set it there;
   - when a work item becomes `delivered`, every record that says what comes next or where the work stands is
     brought up to date in the same step: each story it covers becomes `delivered (W-n)` when the delivered
     items cover its whole acceptance, else `partial (W-n: what works; the rest)`; its settled `Do not lose`
     entries and its open description leave the roadmap; any status or next-step line the delivery makes untrue
     (`solution.md`, a `Conversation state`) is fixed, and for the brief a `proposed` change instead. Then read
     only the ID and status of every story in the spec, and the spec's own status line, and fix what the
     delivered items make untrue. The item's status itself is written only in its bound store; other records
     link the item and never repeat its status or a tally (advisor contract, "Stores");
   - when open acceptance items move to a new work item so this one can be delivered, the new item carries
     over the original's dependencies and deadlines ("before real data", "before M2") and goes on the
     roadmap where that deadline falls.
9. **Resume** from the design doc and `git diff`, never from the conversation. Open with one sentence on
   where the work stands, then do `Next`; while it still says `plan check`, nothing is agreed yet (rule 3). A
   blueprint from an older version (`00_CORE_MANIFEST.md`, `0X_PR_*.md`) is read once: copy its unfinished
   tasks and recorded decisions into a new design doc, run the plan check, then continue here. A `## PR <n>`
   section of an older design doc is a part (rule 10).
10. **One branch, one PR; large tasks in parts.** A task is one branch and one PR; split it into several PRs
    only when the user asks. A task too large for one pass gets one design doc with a `## Part <n>` section
    per part, each holding its own `Base`, `Places`, `Tests` and `Review` (as `###` headings); `Goal`, `Done
    when`, `Out of scope` and `Decisions` stay shared. Before the plan check, every part has its places,
    decisions and planned tests, not only the first; the check covers all of them, and a new part asks again
    only when its places changed. Each part is one pass of rules 4–8 and ends with the report of rule 12 and
    commits on the same branch, pushed to the same PR; the next part starts after the yes to its commits. The
    review packet names the part and uses its `Base`. While the PR of the milestone's previous item is not merged,
    the next item's branch starts from it. In the report of the last part, offer the reviewer's whole-change mode.
11. **Loop breaker.** When the same action returns the same result twice (a command on unchanged files, a
    reread, the same fix), change the approach once. If that also fails, write the obstacle, what was
    tried and the proposed next step into `Next` and ask the user. When the work seems beyond the model (the same
    test still fails after two fixes and the cause is unclear), that step names a stronger model or effort and why.
12. **Report, then commit on a yes.** Nothing is committed, pushed, opened as a PR or merged without the user's
    yes: they see a change before it enters the history. Work on the task branch; when the work starts on the
    default branch, create it without an upstream (`git switch --no-track -c <name> origin/<default>`). Its first
    push is `git push -u origin <name>`; before any push, check that the branch's upstream is `origin/<name>`,
    never the default branch. Leave the changes uncommitted, set `Next: yes to commit` and report in the user's
    language, short enough to read in one go; never report or set `Next: yes to commit` while `Records` is
    `pending`:
    - how the app behaves after the change: what the user will see and do differently, and what stays as it was;
    - what changed, the test command and result, the review findings and what happened to each (for a fixed one,
      the test that guards it, seen failing without the fix), the replies to PR comments, the open `Done when`
      items and the records written (ADRs proposed, work item status);
    - the places worth a human look, as many as the change's complexity needs, never the whole diff. Lead with
      the change's data flow: each path a value takes through the layers this change touches, down and back up
      (for example view → state → API → database and back, or command → service → file), one step per line as
      `file:line` and what to check there, marking the steps this change added or changed; code from before it gets
      one line of context at most. Then the other places (a pattern later code will copy, access to private data,
      something hard to undo), what can be skipped and what guards it (a test, a type, a lint rule). The PR
      description carries the same;
    - the Conventional Commits you propose, in order (a grouping move, the work, the records that cite it),
      each with one plain sentence on what it holds;
    - before a push, PR or merge is asked for (here or later in the session), every `Proposed` ADR the change
      implements, each with its decision in a few lines; say that a yes to the merge accepts them. Then one question.

    Before every commit, push or merge, also when the user asks for it in plain words, read `Next`, the `open`
    findings and the unresolved PR threads. If one waits for the user's decision, ask it first, as the only question:
    whose comment it is, the options, your recommendation. A general yes does not answer it. The user may put it off
    for a commit or push; then `Next` keeps the question and the PR description opens with `Do not merge: <question>`.
    Never merge until it is answered or the user says to merge without it; then record it as `deferred`.

    A yes covers the commits listed, with this work's files only; push and PR only when the question named them.
    The user agreed the design doc, so their yes to the merge, or their own request to merge, accepts those ADRs: set
    each `Accepted` and the decisions it supersedes before the merge, on the same branch, without asking again. One
    whose decision changed after the plan check and was never shown to them, or that they object to, stays `Proposed`.
    The last commit, with the records, also sets `delivered` (rule 8) and `Next: done`, unless `Next` keeps a question.
    Afterwards say in one line what was committed and where. That ends a stage: first write into the design doc
    what exists only in the conversation
    (decisions, the state of manual steps, open questions), then suggest `/clear` (or a new session) and
    `/deliver <slug>` to go on, and picking the model again when the next stage differs in kind. Never suggest it
    mid-stage. A repository rule on commits or branches wins.
    When you stop for a decision or finish, send a push notification if the tool offers one.

</rules>

## Design doc skeleton

```md
# <slug>: <goal in one line>
- **Work item:** W-n | none
- **Base:** <commit the work starts from>
- **Next:** <one next step> | done
- **Records:** pending | done
- **Models:** implement <model>/<effort> · review <model>/<effort> — <the deciding trap> | none: tests catch it

## Goal
<what the user will be able to do or see>

## Done when
<one sentence: when the whole task is finished>
- [ ] <acceptance item>

## Out of scope
- <what this change deliberately does not do>

## Places
- [ ] <place> (`path`)

## Decisions
- <a rule in force and its reason, grouped by topic; no quotes, names or dates>

## Tests
- <command> → <last result>

## Review
- <finding> → fixed (test: <name>, seen failing without the fix) | rejected (why) | open (question) | deferred (where)
```

Keep it short: the design doc is the plan, the state and the review record in one file. It is committed
with the change, so the decisions stay findable after the PR. The single doc with non-goals, a ticked
checklist and resume from it is adapted from `marmicode/skills` Charted Coding (MIT), rewritten here.

## Examples

**EX 1 — A cross-module change.** USER: "/deliver make validation of fixed-choice ini options consistent."
→ Recon finds seven options in five modules. The plan check lists them, proposes rejecting an empty value
and keeping `getini()`'s `ValueError` for plugins, and names the help text as out of scope. The user
corrects one option, so `Decisions` states the corrected rule and why. Implementation ticks the places off,
one regression test per option, the suite passes. The reviewer finds `pytest --help` crashing on a bad value; the fix
gets its own test. No new direction was decided, so no ADR; the report proposes one commit,
`feat(config): …`, says in a sentence what it holds, and asks whether to make it.

**EX 2 — A work item that decides something.** USER: "/deliver W-4." → W-4 (payment webhook retries)
depends on ADR-007 (provider). The plan check proposes storing an idempotency key per event; the user
agrees, and `Decisions` reads "One idempotency key per event, because the provider resends webhooks". Work
item `in progress`; implementation, tests, review. At the end ADR-012 "Idempotency key per webhook event" is
written as `Proposed` (stored data, hard to undo); how many times to retry stays in the design doc, and
W-4 becomes `delivered (tests: test_webhook_retry.py)`. The report opens with what the user notices (a resent
webhook no longer charges twice; refunds work as before), then follows the event's path: `webhooks/handler.py:41`
(new: the key is stored before the event is handled; the other order handles it twice) → the new
`event_keys` table in the migration (hard to undo) → the existing payment update (context only). The rest can
be skipped: the tests cover each retry path.

**EX 3 — Resume.** USER: "/deliver" in a repo with `design-docs/retry-limits.md` at `Next: places 3–4,
then tests`. → "Retry limits: two of four places are done and their tests pass; next are the CLI and the
docs." It continues there without repeating the plan check.
