# ADR-005: A guided journey: `/product` runs a stage on the user's go, `/deliver` builds a milestone

- Date: 2026-12-03
- Status: Accepted (maintainer, 2026-12-03); decisions 1 and 3 superseded in part by ADR-009
- Implementation: done (package 0.12.0, PR #14, merged 2026-12-03)
- Type: process
- Supersedes: `/product` rule 1 ("Never run another skill or start `/deliver`: you name the step, the user
  runs it"); the catalog line "Nothing runs another skill for you"
- Source: maintainer decision, 2026-12-03

## Context

1. The maintainer wants Agent Army to lead a founder from an idea to a product by the hand: say "stage N" and
   have the work for that stage happen, with the records filling in the map tile by tile, while the founder
   still makes every decision ("it is not to think for me, only to help as much as possible").
2. Until 0.11 every skill was callable on its own and `/product` only named the next step. The user had to
   know which skill to call next and in which order; the map showed the path but did not walk it.
3. The advisor stages already hand `/deliver` its input: `/delivery-plan` writes work items `W-n` with
   stories, acceptance, ADR dependencies and a metric, and `/deliver W-n` reads them. But `/deliver` took one
   item per call, and milestones had no IDs it could take.
4. A read of the skills at `5925b84` showed the build plan could miss what the business model charges for:
   `/product-spec` did not read the business case or the offer, and nothing before stage 11 checked that the
   launch set can take money (`docs/product/experiments/redteam-vs-council/`).

## Decision

1. `/product` offers the next step as a go. On the user's go, or when the user names a stage, it reads that
   stage's skill and follows it until the skill's output is written or the user stops, then re-judges the
   stage from the records and shows the map again. One stage per go; never two in a row without a new go.
2. The guide is a conversation: the user can stop, change an answer, switch stage or leave it at any
   turn. The stage's skill keeps all its own confirmations: brief changes, ADRs `Accepted` only after the user
   confirms, the plan check in `/deliver`. The guide adds a route, not authority.
3. `/delivery-plan` names milestones `M1`–`M4` (skeleton, first useful result, payment, launch-ready set)
   with their work items in build order. `/deliver M<n>` (or `next`) builds them one work item at a time,
   each with its own design doc and plan check, and asks before the next; stage 7 of the guide hands over
   to it.
4. The money path is must scope: `/product-spec` turns every way the revenue model takes money or binds the
   buyer into must stories (or out-of-scope lines that name the revenue lost), `/delivery-plan` never leaves
   the payment milestone empty when the business case charges money, `/solution-architecture` reads the
   plans and payment flows Pricing implies, and `/positioning-offer` sends uncovered offer promises to
   `/product-spec`.
5. Version 0.12.0 (a pause and the stage flow change). The old wording is in `RETIRED` in `scripts/check.sh`.

## Consequences

- A guided session loads `/product` plus one stage's skill, so it costs about what calling that skill by hand
  costs; long sessions are cut by resuming with `/product` in a new session, since the records hold the state.
- Every skill stays callable on its own; the guide is optional.
- The value of the guide is untested: nobody outside the maintainer has walked the journey yet. Basis is the
  maintainer's statement, not user evidence.

## Revisit when

- An outside user has walked at least three stages with the guide: keep it if they reached the next stage
  without asking which skill to call, otherwise simplify it.
