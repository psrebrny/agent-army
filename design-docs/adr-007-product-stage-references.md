# adr-007-product-stage-references: ship two skills, `product` with the 15 stages as references, and `deliver`

- **Work item:** none (implements ADR-007)
- **Base:** fb3be4c
- **Next:** done

## Goal

The package installs two skills. `/product` maps the journey and runs any of the 15 stages from
`product/references/<stage>.md`, picked from the job the user describes (a stage number or id also works). The
advisor contract no longer sits in another skill's folder, and the per-session description cost drops.

## Out of scope

- Changing what any stage does (its rules, method, output); only paths, pointers and stage mentions move.
- Historical records: ADR-001..006, `docs/product/experiments/`, `docs/product/archive/`; living records in
  `docs/product/` are refreshed by the next `/product` run.
- `deliver` itself, beyond its stage mention (`/delivery-plan`).

## Places

- [x] Move 15 stage skills to `.apm/skills/product/references/<stage>.md` (frontmatter dropped, contract
      pointer `../advisor-contract.md`); their own `references/` move to `product/references/<stage>/`
- [x] `product/SKILL.md`: description naming every stage's job; a stage router (linked id · stages · job); rule 11 and
      Method read `references/<stage>.md`; the map is always shown, also before a stage named or described
- [x] Stage mentions `/<stage>` → stage id without a slash (`business-case`) in shipped files (skills,
      `.apm/README.md`, `README.md`, `advisor-contract.md`, `deliver/SKILL.md`); the user is never asked to
      type a stage id
- [x] `.apm/commands/`: remove the 15 stage wrappers (keep `product`, `deliver`)
- [x] `scripts/check.sh`: registry = 2 skills; stage checks on `product/references/<stage>.md`; every stage
      listed in the router; product description cap 1024; links in stage files resolve
- [x] `scripts/smoke.sh`: real install expects 2 skills and the stage files inside `product`
- [x] Version 0.14.0: `apm.yml` (version, description), `.apm/README.md` catalog, `README.md` migration note,
      `AGENTS.md` key files, `.apm/SOURCES.md` paths, `tests/GUIDE.md` counts
- [x] ADR-007 `Implementation` with evidence; `docs/adr/README.md` row

## Decisions

- 2026-12-08 plan check, user (verbatim): "2 zastanawiam się czzy tej mapy zawsze nie podać, tak żebyśmyt
  widzieli, i też zeby agent wiedziałl na jakim etapie jesteśmy / 3 raczej samo to się musi sterować, bo to
  wiedza plemienna :)"
- → The map is shown on every `/product` turn that starts or resumes a stage, before the stage's work.
- → Stages are routed by `/product` itself: handovers name the stage id, the user talks in jobs; no
  `/product <stage>` syntax to learn (it still works when typed).
- Accepted risk: whether `apm update` removes the old skill folders is checked in the install smoke test.
- 2026-12-08, user (verbatim): "a czy jak dodamy do tego id w stages link, tak jak zrobił to google? to też
  powinno pomóc żeby agent nie szukał" → each id in `## Stages` links to its file; `check.sh` checks the link.
- 2026-12-08, user (verbatim): "i nie wiem czy ta tableka nie powtarza się 3x tylk otrochę ianczej xD" → merge
  the stage map and the "what to read" table into one stages table (no second "done" criterion); the file
  router carries the stage numbers instead of the map's "Stage files" column; the catalog keeps a short map
  checked on numbers and names only. Done together with the review fixes.

## Tests

- `bash scripts/check.sh` → 64 passed, 0 failed, 0 warnings (109 before: the 15 per-skill blocks are gone;
  stage files are checked in the shared contract block)
- `bash scripts/smoke.sh` → 43 passed, 0 failed: GATE 3 installs 2 skills and all 18 stage files; GATE 4 an
  update removes a skill the package dropped; GATE 5 eleven broken copies each fail `check.sh` with the named
  reason (one case first failed on a wrong expected message, fixed in the test, not the check)
- `bash scripts/md-hook.sh` on the fully staged change → clean (lint fixes applied, no line over 120)

## Review

code-reviewer, one fresh run, CHANGES_REQUESTED, no decision needed:

- [MEDIUM] Guided example read `../product-spec/SKILL.md` and skipped the map → fixed; `../<stage>/SKILL.md`
  retired in `check.sh`, GATE 5 case added
- [MEDIUM] Sub-files said "`SKILL.md` rules" (now the navigator) → fixed to the stage file; retired, GATE 5 case
- [MEDIUM] Catalog examples written as `<stage> "…"` → fixed to `/product "…"`
- [MEDIUM] Added lines over 120 columns → fixed; md-hook clean
- [LOW] Docs said the map shows on every turn → fixed to "whenever it starts or resumes a stage"
- [LOW] Migration note without `-g` → fixed
- [LOW] "skill" left where a stage is meant → fixed in the contract and four stage files
- [LOW] ADR-007 Implementation open → fixed in the records step
- [LOW] GATE 5 copies the whole repository per case → rejected: `check.sh` needs the git history for the
  version rule, and the repository is 13 MB, so the copy costs seconds
