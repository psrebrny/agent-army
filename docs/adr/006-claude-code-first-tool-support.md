# ADR-006: Claude Code is the one supported tool; the others should work, untested

- Date: 2026-12-03
- Status: Accepted (maintainer, 2026-12-03)
- Implementation: not started
- Type: product
- Supersedes: none
- Source: `/product-strategy`, brief refit 2026-12-03 (Change proposal from `/product-red-team` R-5)

## Context

1. `apm.yml` and the README promise seven tools: Claude, Cursor, OpenCode, Codex, Gemini, Windsurf, Copilot.
2. `scripts/check.sh` has one tool-specific guard (a string `tools:` field breaks OpenCode); nothing else runs
   the skills in any tool but Claude Code. The only user so far is the maintainer, in Claude Code.
3. Red team R-5: one maintainer cannot keep every tool current while the tools change every month.

## Decision

1. Claude Code is the one supported tool: what the package promises is tested there.
2. The other tools stay as install targets and should work by default (the skills are plain Markdown), marked
   "untested" in the README and `apm.yml`. A tool moves to supported only when someone runs the journey in it
   and records the result.

## Basis

R-5 (`product-red-team.md`); A-1 (maintainer's own projects first).

## Alternatives considered

- Keep all seven as supported: a promise with no test behind it.
- Drop the other targets: costs installs that may work for free.

## Consequences

- README, `apm.yml` description and the brief's Product section say "Claude Code; others untested".
- Bug reports from other tools are welcome but not release blockers.

## Revisit when

An outside user runs the journey in another tool and reports the result, or a tool change breaks Claude Code
support.
