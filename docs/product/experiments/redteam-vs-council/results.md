# Results: `/product-red-team` vs `llm-council` (run 2026-12-03)

One run per cell, effort `medium`, inputs as in [README.md](README.md). Blind judge: one Opus subagent with
[judge.md](judge.md) and [ground-truth.md](ground-truth.md); its full scoring with quotes is
[out/judge-scores.md](out/judge-scores.md), the shuffle key [out/key.txt](out/key.txt).

| Cell | Planted gaps (0–8) | Other true issues (≤ 5) | Errors | Actionability | Verdict | Total | Calls | Subagent tokens | Wall time |
|---|---|---|---|---|---|---|---|---|---|
| R · Haiku | 7.5 | 5 | 0 | 2 | 2 | **16.5** | 1 | 73k | 102 s |
| R · Sonnet | 8 | 5 | 0 | 1 | 2 | **16** | 1 | 62k | 82 s |
| C · Sonnet | 7 | 4 | 0 | 1 | 2 | 14 | 11 | 541k | 59 s (parallel) |
| C · Haiku | 7 | 3 | −2 | 1 | 2 | 11 | 11 | 584k | 143 s (parallel) |

Tokens are the `subagent_tokens` each subagent reported, summed per cell (council: 11 calls); they include each
call's own system context, so they compare cost between arms, not price. Wall time for the council counts the
three stages in sequence, each stage's slowest call.

## What it shows

1. **Both reviewers find the gap the maintainer feared.** Every cell named 7–8 of the 8 planted gaps between the
   business model and the build plan, and every cell said "do not start as planned". The hole was not the
   reviewer but the flow: nothing asked for this check before building. 0.12.0 (ADR-005, decision 4) puts the
   money path into `/product-spec`, `/delivery-plan`, `/solution-architecture` and `/positioning-offer`.
2. **`/product-red-team` scored higher at about an eighth of the tokens**: both red-team cells (16.5, 16) beat
   both council cells (14, 11). Only the red team gave a kill line (Haiku: "if no provider route gives all
   three by the spike's end, drop the 2% line") and only the red team rechecked the business-case arithmetic
   in depth (paid counts vs trials, fee margin vs ceiling).
3. **The council's synthesis added errors.** The Haiku chairman stated two things the inputs contradict (the
   1.5% provider rate "is not in the records"; "delivery-plan items carry no estimates"). Peer review caught
   real blind spots (payment intermediary and KYC, willingness to pay untested) but the chairman also passed
   on a reviewer's mistake.
4. **Haiku is enough for the red team on this task**: 16.5 vs 16 for Sonnet, one run each, so no difference
   can be claimed, only that Haiku did not fall short.
5. **Unplanted fixture slips were found** by both arms (the fee line does not follow from A-3; the MRR ignores
   the yearly share). They are recorded in [ground-truth.md](ground-truth.md) and scored as true issues.

## Decision

Per the README's decision rule: R ≥ C at a fraction of the cost → keep `/product-red-team`, do not add the
council (ADR-001 stays). No change to `/product-red-team` is needed from this run; the fix was the flow
(0.12.0).

## Limits

One run per cell; weak blinding (the red-team format is recognisable); one judge model; the maintainer's session
wrote both the fixture and the key, so the gaps are cleaner than in a real plan. The judge counts PG-5 and PG-6
as 1 only when the answer ties the missing feature to the promise that requires it.
