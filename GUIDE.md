# Agent Army — quick guide

[README.md](README.md) explains the package; [.apm/README.md](.apm/README.md) is the full skill catalog.
This page is the short path through a working day.

## Requirements

An agentic coding tool with skills (Claude Code, Codex, Cursor, Copilot CLI, Gemini, Windsurf, OpenCode),
`python3`, `git`, and `apm` to install the package.

## Install

```bash
apm install -g psrebrny/agent-army --target claude   # or per repo: apm install psrebrny/agent-army --target <tool>
```

For a per-repository install, also declare `targets: [claude]` (or your tool) in the repository's `apm.yml`.

## Work: `/deliver`

```text
/deliver "add a /health endpoint with a test"
```

1. `/deliver` writes `design-docs/<slug>.md` with the goal, when it is done, every place the change touches,
   what is out of scope and the decisions it proposes, then waits for your one reply.
2. It implements in the main session, ticking places off, and adds a regression test per changed behaviour.
3. One fresh `code-reviewer` reads the design doc and the diff; valid findings are fixed and retested.
4. It updates the records (work item status, `Proposed` ADRs, docs, changelog) and commits locally on the task
   branch. Push, PR and merge wait for your approval.

Add `nauka` (or `learn`) at the end of the request to write one small piece yourself and walk through the
data flow before the report.

Plain `/deliver` resumes the one unfinished design doc. Ask for `security-auditor` or `perf-auditor` when a
change needs that pass.

Test commands, hooks, pre-commit and CI are the repository's own; write them down in `AGENTS.md` if they are
not obvious. `/deliver` needs no setup.

## Command cheatsheet

- `/deliver "<task>"` — build or resume agreed work up to human review.
- `/socrates` — understand something by answering questions instead of reading an explanation.
- `/product` — where you stand on the product journey, and the one next step.

## Updating

```bash
apm update -g psrebrny/agent-army
```

Coming from 0.9? See [Remove a 0.9 profile by hand](README.md#remove-a-09-profile-by-hand).
