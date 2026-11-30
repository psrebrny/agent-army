---
name: adapt-army
description: Turn user feedback into a safe, durable improvement to this repo's Agent Army, each rule with a check and a retirement condition. Use when the user corrects an agent, identifies a repeatable weakness, asks for a better workflow, or says a rule no longer helps. Not for one-off task changes.
---
# /adapt-army — feedback router and team-level evolution

## 0 · Fix the present, then learn the lesson

When feedback identifies a defect in the active task, first repair it inside the already approved scope.
If the task is under `/deliver`, keep its regression tests and review; do not turn a lesson proposal into a
shortcut around verification. A durable Army change is a separate change set and
normally waits for the next safe task/PR boundary. Apply it immediately only when it is necessary to
continue correctly.

## 1 · Qualify the signal

Normalize the feedback without copying private text, secrets or a full transcript. Decide:

- **Task-local** — applies only here. Correct the task; do not propose an Army change.
- **Ambiguous** — ask one question: “Should this become a rule for future work in this repo?”
- **Durable** — classify and propose below. Explicit “from now on”, repeated evidence, a broken handoff,
  or a missing recurring capability is sufficient evidence; do not require a magic phrase.

Do not repeatedly raise a declined proposal unless new, material evidence changes its scope or risk.

## 2 · Inspect, then route to the smallest correct owner

Before proposing a change, take the repo root from `git rev-parse --show-toplevel`. Read the
live relevant `<skill>/SKILL.md` files and `deliver`'s review roles next to this skill (they may be
installed globally), and the root and nested `AGENTS.md` files. Do not use `.opencode/skills` or `apm_modules` as
instruction
sources. Choose the narrowest owner and explain why it wins over alternatives:

| Signal | Owner |
|---|---|
| Repo-wide law, naming, architecture or policy, or how `/deliver` should plan, test or report here | `AGENTS.md` |
| What a review must catch in this repo | `AGENTS.md`: the reviewer reads it as the repo's standards |
| Machine-enforceable rule | existing formatter/linter/test/config control; never a second conflicting control |
| Recurring, user-invoked workflow with its own entry point | `/new-skill` |

Prefer a machine check over prose: a rule a formatter, linter, test or hook can enforce goes there. Creating
a new skill is justified only when the user needs a distinct reusable workflow, not merely a longer
existing prompt. There are no new roles and no local role overrides: a recurring specialist need is a rule
in `AGENTS.md` or a skill. The Agent Army skills (global or per repo) are
package-managed: never edit them for one repository.

## 3 · Persist the proposal locally and ask

Use `.agent-army/state.json` at the repo root as operational memory that git ignores (add it to
`.git/info/exclude` when it is not ignored yet). Keep a small `improvements` collection keyed
by a stable fingerprint of the normalized observation, classification and chosen targets. It must contain
no raw user message, secret or `design-docs` reference:

```json
{
  "version": 1,
  "improvements": {
    "imp-<fingerprint>": {
      "status": "proposed | declined | approved | applied | superseded",
      "summary": "normalized, non-sensitive lesson",
      "classification": "repo_law",
      "targets": ["AGENTS.md"],
      "check": "how the rule shows that it works",
      "remove_when": "evidence that retires it"
    }
  }
}
```

Write an **Army Improvement Proposal** in the user's language before every durable mutation:

```md
## Army Improvement Proposal
- Observation: [normalized, non-sensitive lesson]
- Current-task correction: [done / next safe boundary]
- Recommendation: [owner and exact paths]
- Why this, not alternatives: [brief reason]
- Planned write scope: [paths only]
- Verification: [checks/render]
- Check: [what shows the rule works: a control that fails, a test, or a review finding it produces]
- Remove when: [the evidence that would retire it, e.g. the check never fired in N deliveries]
- Question: [one approval question]
- Options: [apply | adjust | current fix only/decline | show details]
```

Approval covers only the displayed paths. A new finding, scope expansion or weakened guarantee needs a new
proposal. Never silently mutate the Army. Mark the local state `declined`, `approved` and `applied` as the
decision progresses.

**Retire a rule** with the same card when its check never fires, it conflicts with a newer rule, or the user
says it no longer helps: the recommendation is the deletion, and the state entry becomes `superseded`.

## 4 · Apply after approval

1. Put a repo law or a review rule in the narrowest `AGENTS.md`. Do not edit a package-managed core skill
   or its review roles in a target repository.
2. Hand a new user workflow to `/new-skill`.
3. Extend only the formatter, linter or test control the repository
   already owns; never create a competing config merely to enforce an agent preference.
4. Render through `apm install --frozen --target <tool>` only when a repo-local skill changed, then run the
   relevant verification. Do not commit without explicit approval.

## <prompt_examples>

**EX 1 — task correction plus durable workflow lesson.** USER: “You started coding before I accepted the
test interpretation. Fix this task, and this must not happen again.” → Repair the task (with its
regression test), then read the live `deliver` skill and route the durable rule to `AGENTS.md` ("wait for
the plan check before any code"). Check: the next design docs record a reply before the first commit.
Do not edit the installed `deliver` skill.

**EX 2 — a rule, not a new skill.** USER: “Reviewer should reject endpoints that expose internal
database IDs.” → Route to `AGENTS.md`, which the reviewer reads; explain that this is a checklist
addition, not a new workflow. Check: a test asserting the response schema has no `id` column, if one can
be written; otherwise the review finding itself.

**EX 3 — genuinely new capability.** USER: “Every release needs an explicit dependency-license report
before approval.” → Propose a distinct `/license-readiness` skill if no existing role owns that reusable,
user-invoked workflow; after approval route creation through `/new-skill`.

**EX 4 — correctly leave Army untouched.** USER: “For this PR, do not update the README.” → Record the
task-local direction and do not create an improvement proposal.
