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
   what is out of scope, the decisions it proposes and any new folders or conventions, then waits for your one reply.
2. It implements in the main session, ticking places off, and adds a regression test per changed behaviour.
3. One fresh `code-reviewer` reads the design doc and the diff; valid findings are fixed and retested.
4. It updates the records (work item status, `Proposed` ADRs, docs, changelog) and reports: the places worth your
   look (as many as the change needs), what you can skip and the commits it proposes. Nothing is committed, pushed or merged
   without your yes.

Plain `/deliver` resumes the one unfinished design doc. The plan check names `security-auditor` or
`perf-auditor` when the change touches what they guard; ask for either at any time.

Test commands, hooks, pre-commit and CI are the repository's own; write them down in `AGENTS.md` if they are
not obvious. `/deliver` needs no setup.

## Command cheatsheet

- `/deliver "<task>"` — build or resume agreed work up to human review.
- `/product` — what is now, what is next, what the next release still needs, and the one next step.

## Updating

```bash
apm update -g psrebrny/agent-army
```

Coming from 0.9? See [Remove a 0.9 profile by hand](README.md#remove-a-09-profile-by-hand).
