# Journey: Agent Army

## Skips

| stage | reason | date | revisit when |
|---|---|---|---|

## Conversation state

- 2026-12-03: 1 partial · 2 missing · 3 missing · 4 missing · 5 missing · 6 missing · 7 missing · 8 missing ·
  9 missing · 10 missing · 11 missing · 12 missing · 13 missing · 14 missing. Stale: brief advantage 1 and
  A-5/A-7 rest on `bootstrap` (removed, ADR-003); E-1 "working Army" requires `/bootstrap`. Next step:
  `/validate-product` to refit E-1 to the 0.11 install, then run it with ≥ 1 outside person. Asked: skip
  stages 2, 13, 14 until 10 outside users (open).
- 2026-12-03: maintainer: nobody outside the maintainer has used Agent Army yet (for `/product-strategy` to
  record as `F`). Maintainer chose to refit the brief first (product now mostly advisors, `/deliver` lite);
  next step changed to `/product-strategy`, then `/product-red-team` on the new brief, then E-1.
- 2026-12-03: for `/product-strategy`: maintainer states `/deliver`'s value as resumable records (work goes on
  from files, not from the user's memory); positioning "idea to first revenue with evidence", not marketing
  (agreed). Maintainer: plan mode and `/code-review` can take part in `/deliver`'s flow; the two do not
  exclude each other (a remark, not a change to measure). Only tester for now is the maintainer: E-1 runs as
  the maintainer's fresh-repo run (weak, R-3); A-1 is the test that fits. Skip of 2, 13, 14 still open.
- 2026-12-03: maintainer's concern (corrected): whether a product built through the journey holds together
  with its business model, or lacks half its functionality. Skills at `5925b84`: `/product-spec` does not read
  `business-case.md` or the offer; nothing checks the build plan against the model before stage 11.
  Prepared `experiments/redteam-vs-council/` on a fictional fixture with 8 planted gaps. Brief refit and an
  ADR recording why (`/product-strategy`) can go ahead in parallel.
- 2026-12-03: maintainer wants a guided workflow from idea to product (help to the maximum, decisions stay
  the user's). Branch `feat/guided-journey` (0.12.0): `/product` runs a stage's skill on the user's go,
  `/deliver M<n>` builds a milestone item by item, money path is must scope; ADR-005 `Accepted`. For
  `/product-strategy`: positioning now "guided path from idea to first revenue".
- 2026-12-03: `experiments/redteam-vs-council/` done: `/product-red-team` 16.5 (Haiku) and 16 (Sonnet) vs council
  14 (Sonnet) and 11 (Haiku), at about an eighth of the tokens; all cells found 7–8 of 8 planted gaps. Keep the
  red team, no council (ADR-001). Docs regrouped: indexes in `docs/adr/README.md` and `docs/product/README.md`.
