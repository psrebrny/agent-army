# ADR-007: Two skills: `product` with the stages as references, and `deliver`

- Date: 2026-12-08
- Status: Accepted (maintainer, 2026-12-08)
- Implementation: done (package 0.14.0, `design-docs/adr-007-product-stage-references.md`; check.sh 64/0, smoke.sh 43/0)
- Type: architecture
- Supersedes: none (amends the package shape set by ADR-004 and ADR-005 once accepted)
- Source: maintainer, 2026-12-08, after reading the layout of `angular/skills`

## Context

1. The package installs 17 skills: `deliver`, the `/product` navigator and 15 stage advisors. Their
   descriptions total 4475 characters (about 1.1k tokens), loaded in every session of every repository where
   the package is installed, product work or not.
2. The 15 advisors read `../product/advisor-contract.md`, a file in another skill's folder (17 such pointers).
   A skill copied or uploaded on its own (for example to claude.ai) loses the contract and stops.
3. Since ADR-005, `/product` already maps the stages, names the next one and runs that stage's skill on the
   user's go: it acts as a table of contents for the advisors.
4. `angular/skills` ships one domain skill (`angular-developer`, 150 lines) whose SKILL.md routes each topic to
   one of 44 `references/` files, plus one small separate skill for new apps.

## Decision

1. The package ships two skills: `product` (the navigator, the advisor contract and the 15 stages as
   `references/<stage>.md`, read when that stage runs) and `deliver` (engineering, a different trigger).
2. The stage slash commands (`/validate-product`, `/legal-review`, …) go away; the user names the stage to
   `/product` or describes the job and the navigator picks the stage. The maintainer enters through `/product`
   already, so this costs no habit.
3. All 15 stages move in one release, no pilot: a half-moved package would keep both the cross-folder
   contract pointers and the stage descriptions.
4. The `product` description is the critical part: it names every stage's job in plain trigger words (strategy,
   red team, market research, business case and price, validation experiments, spec, architecture, delivery
   plan, go-to-market, positioning and offer, first customers, metrics, UX review, legal, launch readiness), so a
   request that would have hit a stage skill still reaches `product`.

## Basis

Context 1–3 (measured in this repository on 2026-12-08); the pattern in `angular/skills` (context 4).
Untested: whether one description triggers as reliably as 15 specific ones.

## Alternatives considered

- Keep 17 skills: per-session description cost stays, the cross-folder contract stays fragile.
- One skill for everything, `deliver` included: engineering and product work have different triggers and
  `deliver` has its own roles and scripts.
- Two skills plus 2–3 stage shortcuts kept as thin skills: smaller break for habits, but brings back part of
  the description cost and the contract pointer problem.
- Pilot on `validate-product` first: safer, but leaves a mixed package for a release and the maintainer
  already uses `/product` as the entry.

## Consequences

- Breaking change: a minor version bump with a migration note (old stage commands removed).
- `scripts/check.sh` structural checks move from per-skill to per-stage reference; README, `.apm/README.md`,
  `apm.yml` and the journey docs list two skills.
- Cross-stage handovers (for example `/business-case` to `/validate-product`) name the stage, not a skill.
- One description must cover 15 stages: it lists the jobs as keywords, the way `angular-developer` does.

## Revisit when

In real use a request misses the stage a specific skill would have triggered (fix the description first), or
the stage references grow past what one SKILL.md can route clearly.
