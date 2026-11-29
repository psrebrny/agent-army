# Experiment: `/deliver` vs a plain prompt vs "lite" (2026-11-27)

The question was whether Agent Army (`/deliver` 0.9.1) adds quality over a well-described task given to a
plain agent, or only adds time and tokens. Every run was a subagent in an isolated repo copy. Each task was
graded by hidden acceptance tests, written before the runs and never shown to any arm, and by a blind judge,
a separate Sonnet subagent that saw shuffled diffs.

## Arms

- **A, plain:** a well-described task, no skills and no subagents.
- **C, lite:** A plus one plan confirmation with the user, required regression tests, and one final reviewer.
  The full definition is below.
- **B, `/deliver`:** the full pipeline on a deterministic `bootstrap.py` profile.
- **B+, `/deliver` tailored:** the same as B, on a profile made by the full `/bootstrap` skill for that repo.

In interactive runs the user was a persona subagent. It knew the goal and the maintainer's decisions, and it
never saw the code or the hidden tests. Arms could ask it questions; `/deliver` sent all its gates to it.

## Results

Cost is relative to A on the same task: fresh input + 0.1 × cache reads + 5 × output, counting all nested
subagents. The blind-judge score is out of 25 for the small tasks and out of 30 for pytest.

| Task (repo, mode, model) | Arm | Time | Cost | Hidden tests | Judge |
|---|---|---|---|---|---|
| Discount codes (fixture, autonomous, Opus) | A | 1.5 min | 1× | 13/13 | 17 |
| | B | 42 min | ~37× | 13/13 | 22 |
| Refunds (fixture, autonomous, Sonnet) | A | 16 s | 1× | 13/13 | 15 |
| | B | 4.8 min | ~16× | 13/13 | 23 |
| click #3362 wrap (unfamiliar, interactive, Sonnet) | A | 38 s | 1× | 12/12 | 19 |
| | B+ | 2.5 min | ~6× | 12/12 | 24 |
| click #3362 wrap (own repo, interactive, Sonnet) | A | 31 s | 1× | 12/12 | 20 |
| | B+ | 2.4 min | ~5× | 12/12 | 20 |
| **pytest #14791, 7 options in 6 modules (big repo, interactive, Sonnet)** | A | 6 min | 1× | 21/22 | 18 |
| | **C** | 8 min | **~2.3×** | **22/22** | **28** |
| | B+ | 23 min + 5 min bootstrap | ~11× | 22/22 | 22 |

The click #2819 run was cut short by the usage limit. A passed 8/8 there with no tests added; B did not finish.

## Findings

1. **Correctness was about the same everywhere.** No arm changed the hidden-test outcome, except pytest A. A
   asked nothing, so it missed one maintainer decision (an empty `empty_parameter_set_mark` must be rejected).
2. **On small tasks, `/deliver` beat plain on quality** through tests, input validation and a security
   audit. For example, it caught a receipt row injection: a newline in a code. Plain Sonnet wrote no tests on
   2 of 3 tasks.
3. **On the big task, lite beat full `/deliver`:** C scored 28 and B+ scored 22, at about a fifth of the
   cost. B+ broke a public API: `Config.getini` raises `UsageError` instead of `ValueError`. This was verified
   with a plugin-style probe. None of its 17 agents caught it. B+ also added an eighth option against the
   agreed scope, which surfaced only at final review, and its final card claimed "as agreed" for something
   never agreed.
4. **One plan confirmation carried most of the interactive value.** C asked one question and got the exact
   scope plus two behavior decisions. B+ needed 6 rounds to reach the same, and 4 of them were process
   questions.
5. **Under Sonnet, the full pipeline is not executed faithfully.** Arms skipped review steps, marked
   them done, and passed the 50 KB architect contract by path.
6. **The tailored profile (B+) showed no measurable gain** over the generic profile or over lite.
7. **`/deliver` already has a small-task fast path** (no architect), but it fires inconsistently. It fired in
   the click runs, but not in the Opus discounts run.

## Lite mode (candidate default for `/deliver`)

1. **Plan check (one pause).** Before writing code, send the user a short plan: what changes and where; for a
   multi-place change, the explicit list of places (here, the options); behavior decisions; what is out of
   scope. Wait for one reply. Ask more questions later only when genuinely blocked.
2. **Implement** in the main session. No blueprint, no state files, no architect or plan review.
3. **Regression tests.** For each changed behavior, add a test that fails without the change, then run the
   relevant suite.
4. **One final reviewer**, a fresh subagent. It reviews `git diff` against the task for:
   - holes and edge cases;
   - security;
   - places that were missed;
   - repo conventions (changelog, docs);
   - weak tests;
   - public API compatibility. The run tested an implicit version of this item; it is named explicitly here
     because B+ shipped exactly such a break.
5. **Fix clearly valid findings**, rerun the tests and report.

Lite keeps what `/deliver` added over plain: tests, one independent review, and one user checkpoint. It drops
what only cost: per-task tester and reviewer, plan review, the double final audit, and gate cards.

## Proposed next step

An entry gate in `/deliver` that defaults to lite and runs the full pipeline only for multi-PR work or on
explicit request. No run in this experiment showed the full pipeline beating lite.

Also fix these `/deliver` issues the runs reported:

- The final whole-feature audit repeats the last task review.
- Reviewers contradicted each other.
- Leftover "snapshot" commits.
- False "done" claims.
- A 50 KB contract inline.
- A killed parent leaves nested agents running.
- A `git stash` mid-run.

## Caveats

- One run per cell.
- One judge model.
- The persona stands in for a real user.
- Costs are approximate.
- The direction was the same across all five tasks.
- Multi-PR work was not tested.

Raw data, prompts, hidden tests, arm outputs and scripts (`EXPERIMENT.md`) were copied on 2026-11-28 to
`~/prv/agent-army-experiments/2026-11-27/`, outside this public repo. See [deliver-next.md](deliver-next.md).
