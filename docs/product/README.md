# Product records

Agent Army run as a product with its own skills. Three groups: living records that skills read and update,
experiments (each with a `Status:` line), and the archive of closed notes kept for history.
`scripts/check.sh` fails when a file or folder here is not listed below.

## Living records

| File | What | State |
|---|---|---|
| [brief.md](brief.md) | problem, audience, advantage, register (`F`/`A`/`D`) | stale: still describes `bootstrap`; refit with `/product-strategy` |
| [validation.md](validation.md) | experiments on demand (E-1 …) | E-1 prepared, not run |
| [market-research.md](market-research.md) | competitors and alternatives, dated | current |
| [product-red-team.md](product-red-team.md) | red-team findings on the brief | last run 2026-10-30 |
| [journey.md](journey.md) | `/product` map snapshots and open questions | current |

## Experiments

| Folder | Question | Status |
|---|---|---|
| [redteam-vs-council/](experiments/redteam-vs-council/README.md) | does `/product-red-team` or `llm-council` catch a build plan that cannot earn its business case? | done 2026-12-03: [results](experiments/redteam-vs-council/results.md) |

## Archive

| File | What | Closed by |
|---|---|---|
| [deliver-experiment-2026-11-27.md](archive/deliver-experiment-2026-11-27.md) | full vs lite `/deliver` on one large task | ADR-003 |
| [deliver-next.md](archive/deliver-next.md) | open discussion and candidate changes for `/deliver` | ADR-003 |
