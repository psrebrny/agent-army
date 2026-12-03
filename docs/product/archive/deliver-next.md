# `/deliver`: open discussion, planned tests and candidate changes (2026-11-28)

Status: **decided in ADR-003 (2026-11-28), implemented on branch `feat/deliver-lite`**. The text below is
the record of how the decision was reached.

To resume, open a session in this repo and say: "read `docs/product/archive/deliver-next.md` and continue".

## The question

Is it worth investing more time in `/deliver` for coding, or should it shrink, or be replaced by a plain prompt,
built-in tool features or an external skill pack?

This is only about the coding workflow. The product advisors are out of scope (see ADR-001).

## What we know

### Our experiment (2026-11-27)

Details: [deliver-experiment-2026-11-27.md](deliver-experiment-2026-11-27.md). One run per cell.

- Hidden tests came out about equal in every arm, except one missed decision on the big task (plain prompt).
- Small tasks: `/deliver` won on judged quality in 3 of 4 (one tie), at 5–37× the cost.
- Big task (pytest #14791): lite 28/30 at 2.3×, full `/deliver` 22/30 at 11×, plain 18/30 at 1×.
- Full `/deliver` broke a public API and none of its 17 agents noticed.
- One plan confirmation carried most of the interactive value.
- Under Sonnet the full pipeline was not followed faithfully.

### Outside evidence (conference week 17–19.11.2026 and newsletters)

Not measured on Agent Army. Second-hand notes; check the source before quoting.

| Claim | Source | Caveat |
|---|---|---|
| Vague ticket: 5/16 runs pass; with acceptance criteria: 16/16 | Ł. Jaźwa, AI Poland | one team, one repo, 260 runs in total |
| Hard ticket: Opus 18.80 $ (75% pass), Opus plan → Sonnet 52.38 $ (33%) | Jaźwa | same |
| Cache reads are 48–57% of the bill: one task, one model, one session | Jaźwa | same |
| Remove skills that do not prove value; run with and without each rule | Angular team, NG Poland | no numbers shown |
| Knowledge belongs in docs; skills only for procedures | L. Jancewicz, M. Wybraniec (Google) | their evals not shown |
| A ready fact script beats grep: about 1/3 of the cost, better on cheap models | R. Brzoska, NG Poland | generated test apps; telling the agent to write one was worse |
| Checks from cheapest: format, reference cases, simulation, model judge, human | M. Nissl, JS Poland | framework, no numbers |
| One run says almost nothing | K. Kulikowski, JS Poland | |
| Deterministic steps belong in hooks, state in files, fresh agents | T. Ducin, AI Poland | tension with the cache point above |
| Bots open PRs, people merge; one bot, one task | E. Eliassy, AI Poland | illustrative example |
| Same spec, 30 runs, no skills: median 100% of 69 acceptance criteria | angular.love | greenfield app, Angular-promoting author |
| Review agent found 72% of real bugs, people about 50%, together 82% | Refactoring newsletter | third-hand |

No speaker with photographed slides compared a multi-agent pipeline with a commercial tool. A "Opus plans, cheap
agents execute, 5.5× cheaper" reel is a price calculation, not a measurement.

## Candidates to compare

| Arm | What | Notes |
|---|---|---|
| A | plain prompt with acceptance criteria, tolerance and a stop rule | baseline; the earlier A had no explicit criteria format |
| C | lite, as defined in the experiment | current best |
| D | Claude Code plan mode + `/code-review` | built in, nothing to maintain |
| E | lite + the `marmicode` ideas below | our own variant |
| S | `obra/superpowers` (brainstorm → spec → plan → subagents, TDD) | external, MIT; MR-1, MR-19; may be as heavy as B |
| M | `marmicode/skills` `charted-*` | external, MIT, commit `e100a64`; needs a TS repo with `it.todo` |

Others seen but not planned: spec-kit, OpenSpec, BMAD, gstack (MR-2 to MR-5), ECC (MR-23).

### What `marmicode/skills` offers (read at `e100a64`)

Six `charted-*` skills, 628 lines, plus four review agents (469 lines).

- **Take:** the design-doc template (non-goals, behaviour checkboxes, test scenarios, rejected alternatives);
  progress as `🚧` → `✅` in that file; `charted-continue` (76 lines) to resume from the doc and the tests;
  "edit tests only as a last resort".
- **Optional:** scaffold without behaviour plus `it.todo` when there is a new API or many files.
- **Leave:** the section-by-section interview; four-expert design review by default. Its challenge round for
  contradicting reviewers is worth keeping in mind for the full mode.
- **Gaps:** no code review after implementation; no evals for `charted-*`. The scaffold would not have caught our
  API break (same signature, different exception type).
- **Evals pattern:** `angular-testing` has promptfoo evals, with and without the skill, with code assertions and a
  model rubric. A model for ablation here; compare with ADR-002 first.

## Proposed order: measure before building

1. **Fix the stop rules below** before any run.
2. **Round 1, same task as before** (pytest #14791, same hidden tests, same judge): C, D, S, 3 runs each.
   A once more with the criteria format, 3 runs.
3. **Round 2, only for the two best:** a second, harder task across several modules with real design decisions.
   A TypeScript repo, so that M and E can take part. Task not chosen yet; write hidden tests first.
4. Change `/deliver` only after that.

### Token budget (estimate)

Units as in "How to run". Per pytest run on Sonnet, measured on 2026-11-27: A 281k (about 1.5M raw tokens),
C 652k (3.5M raw), B+ 3.1M (17.4M raw).

| Round 1, 3 runs each | Units | Basis |
|---|---|---|
| A | 0.8M | measured, one run × 3 |
| C | 2.0M | measured, one run × 3 |
| D | 0.8–2.0M | guess: between A and C |
| S | 2.0–9.4M | guess: between C and B+ |
| Total | about 6–14M | judge and persona not included; round 2 not estimated |

Spend in steps:

1. One run of D and one of S (about 1–4M).
2. An arm whose first run costs more than 2× C (1.3M) gets no further runs.
3. Three runs only for the arms still standing; add the A and C repeats then.
4. Round 2 only if round 1 leaves the decision open.

### Haiku (asked 2026-11-28)

- Use it for a dry run: rebuilt virtualenvs, hidden tests, grading scripts, installing an external pack, one run per
  arm. Mistakes in the setup are cheap there.
- Do not decide on it: the 2026-11-27 baselines are Sonnet, and under Sonnet the full pipeline was already not
  followed faithfully. A weaker model may mostly measure who follows long instructions.
- Separate question, worth one extra pair if the budget allows: does a process or a fact tool help a cheap model
  more? Compare only Haiku with Haiku.
- Fewer dollars per token is not fewer per solved task (Jaźwa); count runs that pass.

### Stop rules (proposal, not agreed)

- **Token cap:** 10M units for round 1; stop and decide on what is there.
- **Time box:** two working sessions for round 1 and round 2. No result by then: switch to the cheapest arm that is
  not worse and stop investing.
- **Drop our execution pipeline** if D or S is within 2 judge points (of 30) of C, passes the same hidden tests
  and costs at most 1.25× C. Keep only what they do not do.
- **Keep lite** if it beats every external arm by 4 points or more, or catches a defect they miss in 2 of 3 runs.
  Make it the default and delete the unused parts of the full pipeline.
- **In between:** prefer the option with nothing to maintain.

### How to run

- Raw data: `~/prv/agent-army-experiments/2026-11-27/` (`EXPERIMENT.md` has arm prompts, grading commands and the
  cost formula; `grading/`, `tasks_txt/` with personas, `arms/`, `repos/`). Virtualenvs were not copied: recreate
  them (`pip install -e .` plus pytest) and rerun the base/merged validation of the hidden tests first.
- Cost: fresh input + 0.1 × cache reads + 5 × output, all nested agents included (`grading/cost.py`).
- Each run in a fresh repo copy without history; hidden tests and `grading/` stay out of the agent's reach.
- External packs are third-party instructions and hooks: read them first, pin the commit, install only in the
  isolated copy, no credentials or `.env` there.
- Watch the usage limit: start the expensive arms only with enough budget left.

## Candidate changes to `/deliver` (only after the tests)

| Part | Proposal |
|---|---|
| One plan gate with scope and "out of scope" | keep |
| Regression test per changed behaviour | keep; drop the separate RED tester |
| One fresh final reviewer, public API compatibility named | keep, or `/code-review` if D wins |
| planning-analyst, architect, plan-reviewer | only for multi-PR work, on request |
| Tester and coder per task | remove |
| Per-task, closure and whole-feature audits | remove; one at the end |
| Interaction cards, two modes, delegation, progress markers, status tables | remove, except one plan card |
| State and resume | small file: plan, done, next |
| Per-role model routing, effort policy | remove: one model per task |
| Loop breaker | keep, one line |
| Hooks, pre-commit, CI | keep and extend: module boundary lint, API contract test |
| `/adapt-army` | keep; add a check per rule and a way to remove rules |
| `/bootstrap` profile | ablate; move toward repo tools and commands instead of role contracts |

Known `/deliver` defects from the experiment are listed in that document ("Proposed next step").

## Also worth a look

- Over-testing: try 3–4 rules from `angular-testing` (do not test the same behaviour twice; widest test that is
  still fast and isolated; fakes over mocks) with and without, counting redundant tests.
- Fact tools for the agent (own compiler script, Serena, ast-grep) instead of more role contracts.
- Failure log as the source of eval tasks.
- Anthropic article "Steering Claude Code" (CLAUDE.md vs skill vs hook vs subagent) before cutting:
  <https://claude.com/resources/articles/steering-claude-code-skills-hooks-rules-subagents-and-more>

## Round 1, first runs (2026-11-28)

Same pytest #14791 task, persona, hidden tests and Sonnet medium as on 2026-11-27. One new blind judge (Sonnet) saw
all five diffs at once, so its scores are comparable with each other, not with the 2026-11-27 judge. Raw data:
`~/prv/agent-army-experiments/2026-11-28/`.

| Arm | Time | Cost (units) | × A | × C | Hidden | API probe | User rounds | Judge /30 |
|---|---|---|---|---|---|---|---|---|
| A plain (2026-11-27) | 6 min | 281k | 1× | 0.4× | 21/22 | ok | 0 | 14 |
| C lite (2026-11-27) | 8 min | 652k | 2.3× | 1× | 22/22 | ok | 1 | **26** |
| D plan mode + `/code-review` | ~8 min | ~670k | ~2.4× | ~1.0× | 22/22 | ok | 1 | 23 |
| S `obra/superpowers` @ `22f0b46` | 8.5 min | 995k | 3.5× | 1.5× | 22/22 | ok | 3 | 22 |
| B+ `/deliver` tailored (2026-11-27) | 23 + 5 min | 3132k | 11× | 4.8× | 22/22 | **broken** | 6 | 22 |

- The judge ranked the arms in the same order as on 2026-11-27: C > B+ > A, with D and S in between.
- **D:** `/code-review` run as a Skill from a subagent reviewed the main session's working tree, not the arm's
  repo. It was rerun headless (`claude -p "/code-review medium"`) inside the arm and its findings were handed back
  for fixing; that cost is included. It found the same `--help` crash as C's reviewer. The rest of the gap to C:
  dead code left in `mark/structures.py`, a heavier validation helper, no docs reference update.
- **S:** brainstorm → plan → it chose "Native" execution itself (no implementer subagents), TDD, one final review.
  It covered the `--help` crash for one option only, and the changelog file has no issue number.
- **Stop rules:** neither D (3 points behind, ~1.0× C) nor S (4 behind, 1.5× C) is within 2 points of C. C beats
  D by 3, not the 4 needed to "keep lite". So the result falls under "in between: prefer the option with nothing
  to maintain". One run per cell.
- **B+:** dominated: it cost the most, it is the only arm that broke the API, and two judges ranked it below C.

## Open decisions

1. Agree or change the stop rules and the time box.
2. Which arms are in round 1 (proposed: A, C, D, S).
3. Which TypeScript task for round 2.
4. Is lite already good enough to become the default without further tests?

## Discussion log

- 2026-11-28: conference notes compared with the experiment; `marmicode/skills` read. Recommendation: measure
  against built-in and external options before changing `/deliver`. Not yet decided.
- 2026-11-28 (later): ran round 1 step 1 on Sonnet, one run each of D and S (results above). Haiku skipped: the
  baselines are Sonnet, so a Haiku run would not answer the keep-or-drop question.
- 2026-11-28: Charted Coding not adopted as the default: its cycle depends on `it.todo` and JSDoc tags, and the
  maintainer also works outside TypeScript. Its design doc, ticked checklist and resume were taken into lite.
  The maintainer confirmed that repo-tailored role contracts are not a differentiator.
- 2026-11-28: ADR-003 accepted and implemented: lite `/deliver` with a design doc in `design-docs/`, records
  and `Proposed` ADRs at the end; `/bootstrap` sets up controls only.
- 2026-11-29: the maintainer corrected the implementation: **no `/bootstrap` at all**. Decided:
  1. Remove `/bootstrap` with everything only it installs: `bootstrap.py`, migrations, `runtime.py`, hook
     primitives, pre-commit shim, the owned CI template, `tools/` descriptors, `package-manifests/`. Repos
     keep their own husky/pre-commit/CI; `/deliver` takes test commands from the repo (`AGENTS.md`,
     `package.json`, `pyproject.toml`).
  2. Old 0.9 profiles: a short README list of files to delete by hand; `/deliver` says once that
     `.agent-army/agents` is unused. No migration code.

  To do on `feat/deliver-lite` (all done on 2026-11-29 except the confirmation run):
  - move the three review roles out of `bootstrap/baseline/core/agents/` into the `deliver` skill folder
    (for example `deliver/roles/`), and drop local role overrides (a repo review rule goes in `AGENTS.md`);
  - replace `army.py locate` in `deliver`, `adapt-army` and the advisor contract with
    `git rev-parse --show-toplevel`; keep `.agent-army/stores.json` and `state.json` paths;
  - remove the bootstrap skill, its command wrapper and registry entries (`SKILLS` lives in `bootstrap.py`:
    move the registry into `check.sh`), then sweep README, catalog, GUIDE, AGENTS.md, ADR-003;
  - rewrite `smoke.sh` (most gates go) and the profile parts of `check.sh`; rerun both;
  - then the confirmation run on the pytest task (L_pt1 was stopped mid-run at the usage limit) and one
    fresh review of the whole diff.
- 2026-11-29 (later): `/bootstrap` removed as listed above; one fresh review of the diff returned
  `CHANGES_REQUESTED` (1 high, 7 medium, 3 low) and was fixed. Open: the confirmation run (restart or resume
  `arms/L_pt1` only on the final contract, so a fresh copy), and `validation.md` E-1 and `brief.md`, which still
  require `/bootstrap` and sell the repo-tailored Army (left for the maintainer to decide).
