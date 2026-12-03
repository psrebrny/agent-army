# Experiment: `/product-red-team` vs `llm-council` (prepared 2026-12-03)

Status: **done (2026-12-03)**; results in [results.md](results.md).
One-off comparison, like the `/deliver` experiment of 2026-11-27; not a standing
advisor evaluation (ADR-002 rules that out). Results go in this folder as `results.md`.

## Question

The maintainer's concern of 2026-12-03: a founder who follows the journey could build a product that lacks
half the functionality its business model needs (no way to pay, no trial, an architecture that cannot hold
the Team plan). Which reviewer catches that before building, and at what cost: our single-agent
`/product-red-team` or the five-advisor `llm-council`?

Useful means: finds the planted gaps, adds true issues, invents nothing, gives a clear build / do-not-build
verdict and a first step.

## Why this matters for the package

A read of the skills at `5925b84` shows no stage checks the build plan against the business model before
stage 11:

- `/product-spec` imports must-haves from legal and metrics only; it does not read `business-case.md` or
  the offer, so pricing, trial, cancellation, refunds and invoices never become stories by rule.
- `/solution-architecture` reads the business case only for the cost ceiling.
- `/delivery-plan` names a payment milestone but builds slices from stories; with no payment story the
  milestone stays empty and nothing flags it.
- `/product-red-team` reviews one artifact per section; the spec is not among its listed targets.
- `/launch-readiness` (stage 11) checks purchase, failed payment and cancellation: after the build.

0.11.1 (branch `fix/spec-money-path`) closes this in the flow: `/product-spec` makes the money path must
scope, `/delivery-plan` never leaves the payment milestone empty, `/solution-architecture` reads the plans
and payment flows from Pricing, `/positioning-offer` sends uncovered promises to `/product-spec`. This
experiment still tests the reviewers at `5925b84`, which the fix does not touch.

## Inputs (frozen)

`fixture/`: a fictional product, TutorDesk, with brief, business case, offer, spec, ADR-001 and delivery
plan written as if by the journey, with 8 planted gaps between the model and the build plan
([ground-truth.md](ground-truth.md)). `setup.sh` copies the fixture plus the red-team skill files from commit
`5925b84551c0bc9909eccbd60ea3f37ba821d12c` into a fresh git repository per cell, so no arm can read the key.
Commit the fixture before the first run so the inputs stay fixed.

## Arms

| Arm | What runs | Model calls |
|---|---|---|
| R | `/product-red-team` from the frozen commit, one subagent, target: the build plan against the business case and offer | 1 |
| C | `llm-council` (SKILL.md sha256 `01fc57f7…1428`): 5 advisors, 5 anonymous peer reviews, 1 chairman | 11 |

Each arm runs on **Haiku** and on **Sonnet**, both at effort `medium`: 4 runs, one per cell.

Council orchestration: a subagent cannot reliably start further subagents, so the main session runs the
council's steps and only copies text between them: it sends the fixed question (`question.md`, no framing of
its own), shuffles the five answers to A–E for peer review, and hands everything to the chairman. Every
thinking call runs on the cell's model. The council's step 1 (workspace scan and framing) is replaced by the
fixed question, so both arms get the same text and the same files.

## Procedure

1. `setup.sh <scratch>/ws-R-haiku` (and the same for each of the 4 cells).
2. Arm R: one subagent per cell with [prompt-redteam.md](prompt-redteam.md), `model` and `effort` set.
3. Arm C: per cell, 5 advisor subagents in parallel (council template + `question.md`), then 5 reviewer
   subagents, then the chairman; all on the cell's model.
4. Save each arm's final text as `out/<cell>.md`; record tokens and wall time (council: the sum of 11).
5. Shuffle the 4 outputs to `X1`–`X4`; keep the key in `out/key.txt` until judging ends.
6. One judge subagent on Opus with [judge.md](judge.md), [ground-truth.md](ground-truth.md), the fixture and
   the 4 anonymous outputs. Then unblind and write `results.md`.

## Limits

- One run per cell: shows a large gap, not a small one.
- The gaps were planted by the maintainer's session, so they are cleaner than real ones; a real plan hides
  them better. Issues outside the key score separately.
- Arm R is told the target (the build plan against the model); a user may not think to point it there.
- Blinding is weak: a red-team table and a council verdict look different; the rubric leans on quoted hits.
- Subagents see the user's global instructions; both arms equally.

## Decision this informs

- Both arms catch most gaps → the reviewer is fine; the hole is that nothing in the journey asks for this
  check. Fix the flow (`/product-spec` reads the business case and offer), not the reviewer.
- R misses what C catches → record what and change `/product-red-team` (a cross-artifact target), not the
  package list.
- R ≥ C at a fraction of the cost → keep `/product-red-team`, do not add the council (ADR-001 stays).
