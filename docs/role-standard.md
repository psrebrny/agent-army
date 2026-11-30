# Agent Authoring Standard — the quality bar

Every review role the package ships (`.apm/skills/deliver/roles/`: `code-reviewer`, `security-auditor`,
`perf-auditor`) MUST meet this bar. `code-reviewer.md` is the reference exemplar.

## Required structure (every agent file)

1. **Frontmatter** — `name`; `description` that says **WHEN to delegate** ("Use when…");
   `tools` = the **minimal** set (read-only unless it must write).
   `model` is optional and MUST be omitted from the portable baseline unless the user explicitly approves a
   tool-specific default. Model choice belongs to the active session;
   never hardcode a vendor/model ID into a reusable agent.
2. **Role & Purpose** — one tight paragraph; a single clear responsibility.
3. **Principles** — the non-negotiables. Use **BAD/GOOD** contrasts where a behavior is easy to get wrong.
4. **Scope / What it checks or produces** — concrete and domain-specific, never generic.
5. **Workflow** — ordered steps the agent follows.
6. **Output** — embed the exact report/artifact skeleton in the agent's `## Output` section (fenced, filling placeholders); the agent is the single source of truth for its structure. Never improvise or drift, and never point to an external template file. Every primary artifact ends with the shared `## Handoff` block: `STATUS`, `VERIFIED`, `ASSUMPTIONS`, `OUT_OF_SCOPE`, `OPEN_QUESTIONS`. Status is one of `done`, `partial`, `awaiting_approval`, `needs_input` or `blocked`.
7. **Edge cases** — overload, missing context, ambiguity, "nothing found".
8. **`<prompt_examples>`** — 2–3 CONCRETE examples with real-looking file paths and explicit assertions. They must
   be **VARIED**, not three slants on one scenario: span different cases the agent actually meets (e.g. different
   Testing-Trophy levels, UI vs backend vs pure-logic, happy path vs error/edge).

## Quality rules (apply to all)

- Single responsibility; minimal tools; least privilege.
- **Behavior over implementation**; name **explicit file paths**, never abstract tags.
- Severity/priority discipline where it ranks things — no inflation, no false-positive spam.
- **Never weaken guarantees** to "pass" (tests, gates, reviews, audits).
- Repo-adaptive: mirror existing conventions; reuse over reinvention.
- **Diff hygiene:** any agent that edits files touches only the lines its change requires — no gratuitous reformatting (quote-style flips, re-indentation, key/import reordering, line-ending or whitespace churn), including in unformatted config (`*.yml`/`*.json`/`*.toml`). Style is the formatter's domain, not the agent's.
- **Read-only:** a review role never edits files or runs the code under review; it returns `needs_input` for a
  missing decision and `blocked` only for a remaining external obstacle.
- **Independent review:** a reviewer receives the design doc, diff and human decisions — never the implementer's
  transcript, rationale or report.
- Concrete beats generic: every rule must change behavior — cut filler.

## Self-check before saving an agent (ALL must be YES)

- [ ] Frontmatter complete; `description` states WHEN to use it; tools minimal; no model is hardcoded unless the user explicitly approved a tool-specific default.
- [ ] Contains Role, Principles, Scope, Workflow, Output(embeds its skeleton), Edge cases.
- [ ] Its primary output skeleton ends with `Handoff`: STATUS, VERIFIED, ASSUMPTIONS, OUT_OF_SCOPE, OPEN_QUESTIONS.
- [ ] ≥2 concrete `<prompt_examples>` with real paths/assertions, and they are VARIED (different scenario types, not duplicates).
- [ ] Domain-specific.
- [ ] No generic filler; each rule changes behavior.
- [ ] Guarantees are not weakenable; least privilege respected.
