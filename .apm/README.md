# Agent Army skills catalog

Agent Army 0.23.1 installs 2 skills: the `/deliver` engineering workflow and `/product`, which shows where
your product stands and runs its 15 stages (strategy, red team, market research, business case, validation,
spec, architecture, delivery plan, go-to-market, positioning, first customers, metrics, UX, legal, launch
readiness) from files inside the skill (`product/references/<stage>.md`, ADR-007). You never call a stage by
name: tell `/product` what you need ("would anyone pay for this?"), or say go to the step it offers. It
shows the map whenever it starts or resumes a stage; nothing starts without your go.

Call a skill as a slash command (`/product`) where your tool offers installed skills that way (Claude
Code does); otherwise ask the agent to follow the skill's `SKILL.md` in your tool's skill folder
(`.agents/skills/<name>/` or, for Claude, `.claude/skills/<name>/`).

## Not sure where to start? Run `/product`

`/product` reads your product records and shows a movable roadmap: what is now, what is next, what keeps
changing along the way, what must be in place before a release, and **one** next step with the model and effort
it needs. It judges by evidence, not by whether a file exists. It warns, never blocks, and offers to start the
step: on your go it runs that stage with you, then returns to the map. Building goes to `/deliver` (`S-n`, `W-n`
or a whole milestone `M<n>`).

- No product records yet → nothing is now, and the step is the strategy stage (`product-strategy`).
- A stage that does not apply to you → `/product` asks "skip stage N on purpose?"; a yes with a reason
  becomes a `skip` record (`stage | reason | date | revisit when`) and the stage stops being flagged.
- `/product stores` shows where each record type lives and moves one to another store on request; it
  also binds the read-only data sources (logs, error tracking, analytics, payments) stages may pull.

| # | Stage | Gate holds when | Needed before |
|---|---|---|---|
| 1 | Problem & audience | register has Problem + Audience, ≥ 1 `F` from real conversations (≥ stated intent) | other users |
| 2 | Economics & pricing | business case has 3 scenarios, pricing model, break-even; key `A` listed with tests | selling |
| 3 | Demand | ≥ 1 executed experiment with result vs threshold → Ship | selling; building more than a learning MVP of a product meant for sale |
| 4 | MVP scope | the release's must stories have acceptance, screens and flow for a UI, out of scope listed | first use |
| 5 | Architecture | architecture ADRs `Accepted` for every layer the release touches; the backend one says where server code runs and what enforces access | first use |
| 6 | Delivery plan | every must story of the release has a place on the roadmap, the walking skeleton first; the next item is `ready` with outcome, acceptance and metric | first use |
| 7 | Build | the stories the release includes are `delivered` with evidence | first use |
| 8 | Measurement | metrics collection status `verified` | other users; paid spend, any data read |
| 9 | Legal & formalities | no open legal item that blocks the release | other users |
| 10 | Go-to-market | predictions + budget caps exist | selling; paid spend |
| 11 | Launch readiness | launch verdict without blockers | other users |
| 12 | Post-launch loop | after each release: weekly metric reads; findings recorded | — |
| 13 | First paying customers | after selling starts: ≥ 1 payment or pre-order recorded as an `F` with source and date at committed behavior | — |
| 14 | Revenue vs plan | after the first payments: ≥ 1 dated read of actuals against the business-case scenarios, with a decision | — |

Stages are areas you come back to in every cycle (idea, plan of the next slice, build, release, use), so none is
ever finished. What a stage has is a gate for a release: `first use` (you or your own circle), `other users`,
`selling`. A gate `holds`, is `open`, `stale` (an ADR it relies on is `Needs review`, or an assumption behind its
decision was disproved) or `skipped`. You can change the order at any time; `/product` warns only when a change
skips a gate. Stage numbers never change, because `skip` records cite them.

## Where records live

Product stages work on record types with stable IDs, not on fixed paths. By default everything lives in
the repo as Markdown; an existing equivalent document or ADR directory takes precedence.

| Type | ID | Written by | Repo default |
|---|---|---|---|
| register (facts, assumptions, decisions) | `F-n` `A-n` `D-n` | `product-strategy`; others add Change proposals | `docs/product/brief.md` |
| artifact (one narrative file per advisor) | — | each advisor | `docs/product/<advisor>.md` |
| adr | `ADR-NNN` | advisors, `/deliver` | `docs/adr/NNN-<slug>.md` |
| story | `S-n` | `product-spec` | `docs/product/spec.md` |
| roadmap | `M<n>` | `delivery-plan` | `docs/product/spec.md` (Roadmap, Do not lose) |
| work_item | `W-n` | `delivery-plan`; `/deliver` for a story whose turn it is; advisors for fixes | `docs/product/work-items.md` |
| prediction | `P-n` | `go-to-market`, `first-customers`, `product-metrics` (one shared register) | `docs/product/go-to-market.md` |
| navigator state (skips, last snapshot, settled points) | — | `/product` | `.agent-army/journey.md` |
| data (your exports, no personal data) | — | you; advisors pulling a bound data source (dated aggregates); `first-customers` (outreach tracker, anonymised IDs) | `docs/product/data/*.csv` |

`spec.md` is the one product file you read: what the product should do and in what order. The work item store says
what is being built now. In a repository set up before 0.22.0, `/product` offers once to move the roadmap from
`delivery-plan.md` into `spec.md` and its own state from `journey.md` out of `docs/product/`; until you agree, the
old files stay in use.

You can keep a type in any tool your agent environment already has a connector for (a tracker, a docs
tool). The choice is recorded per project in `.agent-army/stores.json`; Agent Army recommends no tool
and ships no tool-specific code. A work item's status lives only in its store; other records link it. On the first write of an `adr` or `work_item` the stage asks once
"repo (default) or a connected tool?"; other types stay in the repo unless you change them with
`/product stores`. With an external store the stage reads before it writes, never deletes, embeds the
ID so a re-run updates instead of duplicating, and shows the first write batch of a session before
sending it. The one work item whose turn it is is created as `proposed` without asking: you read it there and
confirm it. If the connector is unavailable it stops and tells you; it never falls back to the repo.
Upgrades never write `stores.json`.

**Data sources** are the read side: logs, error tracking, analytics or payments bound under `sources` in
`stores.json` with `allowed: ["read"]` and a `pull` command for when the connector is missing. Their
links and purpose sit in `metrics.md` Data sources, and the brief's Product section links there. A stage
pulls only the aggregate a question needs into `docs/product/data/<date>-<source>.csv`, without personal
data or raw log lines; without a connector it hands you the command and waits for the file. It never
changes alerts, dashboards or settings; that is a `fix` work item.

## The two skills and the 15 stages

| Skill or stage | Kind | Use it for | Writes |
|---|---|---|---|
| `/deliver` | engineering | build or resume agreed work: one plan check, regression tests, one fresh review, then a report that asks before any commit | code, tests, the design doc in `design-docs/`, work item status, `Proposed` ADRs, docs; uncommitted work ready for human review |
| `/product` | navigator | where am I, what did I skip, what is the one next step | `skip` records and store bindings after you confirm; its own state in `.agent-army/journey.md` |
| `product-strategy` | stage | audience, problem, advantage, features, revenue model, out of scope | `brief.md` with the register |
| `product-red-team` | stage | attack a brief, business case, GTM or launch plan before reality does | `product-red-team.md` |
| `market-research` | stage | competitors, alternatives, prices, their channels, with dated sources | `market-research.md` |
| `business-case` | stage | costs, revenue vs GMV, scenarios, break-even, pricing and a price test; actuals vs plan | `business-case.md` |
| `validate-product` | stage | falsifiable experiments, materials, reading results; post-launch churn | `validation.md` |
| `product-spec` | stage | MVP goal, stories with acceptance and priority, out of scope | `spec.md` |
| `solution-architecture` | stage | architecture style, stack per layer, build vs buy | architecture ADRs + `solution.md` |
| `delivery-plan` | stage | the roadmap (walking skeleton, vertical slices, spikes, in risk order) and the next work item | Roadmap in `spec.md`; the next `W-n` (`work-items.md` or tracker) |
| `go-to-market` | stage | audience, offer, channels as written bets with budget caps | `go-to-market.md` (predictions, drafts) |
| `positioning-offer` | stage | positioning, offer, messaging, objections, DRAFT landing and pricing copy | `positioning-offer.md` |
| `first-customers` | stage | the first 10–50 paying customers: send cards, follow-ups, debriefs | `first-customers.md`, predictions, an anonymised tracker |
| `product-metrics` | stage | decision questions, funnel, events, collection checks, data reads | `metrics.md` |
| `ux-review` | stage | heuristic review of the paths that matter, clicked through in the running app when possible | `ux-review.md` |
| `legal-review` | stage | applicability, privacy, terms, consumer rights, VAT/OSS, invoicing | `legal-review.md` |
| `launch-readiness` | stage | launch verdict per area with evidence | `launch-readiness.md` |

`code-reviewer`, `security-auditor` and `perf-auditor` are review roles that `/deliver` runs, not skills
you call: the reviewer once per change, an auditor when the change touches what it guards (a schema,
growing data or a path that runs often; sign-in, access and personal data) or you ask, and in a milestone's closing
review. ADR-003 (in
this source repo) explains why
0.10.0 dropped the planning and per-task TDD roles: on the one large measured task (one run per arm), one plan check,
regression tests and one fresh review scored higher than the full pipeline at a fraction of the cost.

`/deliver` keeps one design doc per task in `design-docs/<slug>.md`: goal, when it is done, places, out of
scope, the decisions in force with their reasons, the last test result and review outcomes. It covers the
whole task from the start, every part included, and is no conversation log. It is the plan, the resume point and
the review record, and it is committed with the change. It reads only the record sections that name the item
(searched by ID), copies what the work needs into the design doc and builds from that; a fresh subagent then
updates the records before every report, which waits while the design doc says `Records: pending`.

After the plan check `/deliver` stops only for a decision it is blocked on, to switch to the model and effort
the design doc picks for the work (`Models`, also used for the reviewer), or to show the first place of a new code
pattern before copying it, until the report. Every bug a review finds leaves a test seen failing without the fix. An
open question of yours, PR comments included, is asked before any commit, push or merge, and nothing is merged until
you answer it or say to merge without it. The report says how the
app behaves after the change, walks the change's data flow layer by layer as `file:line` steps, names the other
places worth your look, says what you can skip and lists the commits it proposes, each in one plain sentence.
Nothing is committed, pushed or merged without your yes. A task is one branch and one PR; a large one is built in
parts, with a report after each part and its commits pushed to the same PR.

## Pick by situation

| You say to `/product` | It runs |
|---|---|
| "I have an idea, no product yet" | `product-strategy` |
| "Who else does this, and what do they charge?" | `market-research` |
| "Can this pay for itself? What should I charge?" | `business-case` |
| "Would anyone actually pay?" | `validate-product` |
| "Is my plan solid?" | `product-red-team` on the plan file |
| "Validated. What should version one do?" | `product-spec` |
| "What should I build it on?" | `solution-architecture` |
| "In what order do we build it?" | `delivery-plan`, then `/deliver` per story |
| "Does the product work as we intended? Where do people drop off?" | `product-metrics`: expectations per funnel step before the read, data sources, health against the targets from `solution-architecture` |
| "People sign up but don't buy" | `product-metrics` to read the funnel (if collection is verified), `ux-review` of the purchase path, then `validate-product` post-launch or a price test from `business-case` |
| "I have 500 PLN for my first users" | `go-to-market` |
| "How do I describe and price my offer?" | `positioning-offer` |
| "How do I get my first 10 paying customers?" | `first-customers` |
| "We have paying customers. Are we on plan?" | `business-case` (actuals mode) |
| "Do I need a privacy policy, VAT, invoices?" | `legal-review` |
| "We launch on Monday. Are we ready?" | `launch-readiness` |
| "Fix this bug" / a well-understood engineering change | — call `/deliver` directly; no product stage needed |

## Product stages in detail

The navigator and all 15 stages read one shared contract before their first reply
(`.agents/skills/product/advisor-contract.md`, tag `advisor-contract:v9`; on Claude it sits under
`.claude/skills/product/`), so they behave the same way where it matters:

- **Small steps together.** Every turn opens with `step X of ~Y`, shows one piece and asks at most one
  question, recommendation first. Long content goes into the file; the chat names the part to check.
- **Facts, assumptions, decisions.** A fact (`F`) has a source and date; anything else is an
  assumption (`A`) with a test. Evidence levels: `committed behavior` (paid, pre-ordered) >
  `behavior` > `stated intent` > `AI opinion / third-party data`. AI perspectives agreeing never
  raises the level.
- **Resume, don't repeat.** Each artifact keeps a `Conversation state`; a new session continues from
  it and never re-asks a settled question. Running a stage again after fixes updates its file instead
  of starting over: a finding whose fix work item is `delivered` becomes `handled with evidence: W-n`.
- **Records, not code review.** Product stages read the register, their own artifact, ADRs, work item
  statuses and what you hand them; they do not review your source code. What was built reaches them
  as work item evidence written by `/deliver`. A claim about what is built is checked in the code
  (`git log` as the map, then grep and the named files), never taken from docs alone.
- **Findings stay in the artifact, only decisions that are hard to undo go to ADRs.** Review findings change
  status with every fix, so they live in the stage's own file; other decisions stay in the record they concern.
- **Write after a finding**, in place; no transcripts, empty files or placeholders. Only
  `product-strategy` edits the brief; the others append `proposed` rows under its Change proposals.
- **Results** end with Conclusion (conditional) · Findings · What holds · Not assessed · Next step
  (the smallest, ≤ 1 week, within budget) · Conversation state, and the line
  `stage N <name> · full picture: /product`.
- **Never without your command:** writing product code, publishing, contacting people, spending
  money, deploying. Never claimed without evidence: legal compliance, completed validation, a working
  restore. Product stages add no gate to `/deliver`.

### `/product` — navigator

- **When:** "where am I?", "what next?", before building or spending money, after a pause.
- **Reads:** only the status-bearing parts of each record, through its bound store.
- **Output:** one table (now, next, along the way, the gates before each release, with the record to open; no
  completion bar), what moved since last time, warnings about skipped gates, one next step with its model and
  effort and the offer to start it, Not assessed. On your go, "stage N" or a job a stage does, it shows the map,
  runs that stage from `references/<stage>.md`, then shows the map again; never two stages without a new go. It
  suggests `/clear` after a stage writes its record and when a new topic starts.
- **Writes:** a `skip` record after you confirm it, its own state in `.agent-army/journey.md`, the records
  index `docs/product/README.md` (each file with what it is, its owner and whether it is living, stale or
  closed), the closing review of each milestone (all of UX,
  performance and security before a release, otherwise what the work touched) in `docs/product/milestone-review.md`,
  moves of closed notes into `docs/product/archive/` after you confirm, and in `/product stores`
  the bindings and migrated records, after you confirm. Never advisor artifacts.
- **Example:** `/product "I want to start building next week. What now?"`

### `product-strategy` — critical strategy partner

- **When:** a new idea, a pivot, or a brief that went stale after new evidence.
- **Reads:** the brief and relevant ADRs; reviews open Change proposals with you first.
- **Output:** six topics, one per turn (audience, problem, alternatives and advantage, features,
  revenue model, out of scope), each seen from customer, product, distribution and finance, with every
  conflict named.
- **Writes:** `brief.md` and its register, after each finding; proposes a `product` ADR when direction,
  segment or revenue model changes.
- **Example:** `/product "I want to build an app that helps dog owners find sitters in my city."`

### `product-red-team` — adversarial review

- **When:** on `brief.md`, `business-case.md`, `go-to-market.md`, `launch-readiness.md` or a pasted plan.
- **Reads:** the target artifact and the register.
- **Output:** load-bearing claims, steelman then attack, "Fails if …", ranked by impact × likelihood ×
  cheapness to test, with a test or mitigation and a kill criterion; what holds; what it could not assess.
- **Writes:** `product-red-team.md`, one section per reviewed artifact and date. It proposes, never edits:
  brief changes as Change proposals, experiments to `validate-product`, code as `fix` work items.
- **Example:** `/product "Red-team my go-to-market plan in docs/product/go-to-market.md."`

### `market-research` — dated desk research

- **When:** before or after a first brief, before pricing, when a competitor appears.
- **Reads:** the brief (segment, problem, alternatives); the web when your tool allows it.
- **Output:** findings with source, check date and the label `third-party data`; without web access the
  result is marked partial with a manual-check list. It never proves demand.
- **Writes:** `market-research.md`; price anchors go to `business-case`, demand questions to
  `validate-product`, brief changes to Change proposals.
- **Example:** `/product "Who are my competitors for a booking tool for independent physiotherapists in Poland?"`

### `business-case` — numbers you can recheck

- **When:** choosing a revenue model, setting a price, checking whether the idea can pay for itself.
- **Reads:** the brief, `market-research.md` (anchors), `validation.md` (results).
- **Output:** inputs with unit, period and source (or an `A`), formulas, three scenarios, break-even,
  cash need, sensitivity; GMV, revenue, margin and profit kept apart; no LTV without retention data;
  a willingness-to-pay test handed to `validate-product`. **Actuals mode:** your dated exports in
  `docs/product/data/` compared with the low/base/high rows (revenue, costs, margin, cash; GMV apart;
  conversion only from verified metrics), "not enough signal" below the stated volume, and a price
  change only as a proposal to `validate-product` or an ADR.
- **Writes:** `business-case.md` (an `Actuals vs plan` section per dated read); on resume it
  recomputes only the affected rows.
- **Example:** `/product "Is a 49 PLN/month plan for my invoicing app for freelancers worth it?"`

### `validate-product` — experiments that can say no

- **When:** the brief names its riskiest assumption; a price test from `business-case`; after launch,
  when metric reads or churn reports arrive (post-launch mode).
- **Reads:** the register, `metrics.md` for post-launch.
- **Output:** an XYZ hypothesis, an experiment that favours behavior over opinion, thresholds written
  before data, materials as drafts, and Ship / Iterate / Kill from the results you bring. Too few data
  points → "not enough signal". Post-launch: churn interviews (no conclusion below five), anonymised
  support synthesis, retention hypotheses.
- **Writes:** `validation.md`, updated after each settled answer; register changes as Change proposals;
  a landing page or fake door as a `fix` work item. It never sends anything for you.
- **Example:** `/product "How do I check if anyone would pay for my meal-planning app?"`

### `product-spec` — what version one must do

- **When:** the brief has a validated problem and segment, or new findings change the spec.
- **Reads:** the brief, `validation.md`, `business-case.md`, the offer, `ux-review.md`, `legal-review.md`,
  `metrics.md`.
- **Output:** an MVP goal tied to `F`/`A` IDs, stories `S-n` with observable acceptance and must/should/
  later priority, out of scope (never empty), must-haves linked from legal (`L-n`) and metrics, the
  money path as must scope (every way the revenue model takes money or binds the buyer: purchase, trial,
  plan change, cancellation, refund, invoice, seats), open questions. No stack, data model or estimates.
  Without an executed experiment it offers only a thin "learning MVP".
- **Writes:** `spec.md`; a later change is a proposed delta, and confirmed changes mark stories
  `changed` for `delivery-plan`.
- **Example:** `/product "My interviews worked, 6 of 8 tutors paid a deposit. What should version one do?"`

### `solution-architecture` — a stack you can operate

- **When:** the spec has must stories and nothing is built yet, or a layer must change.
- **Reads:** stories, the register (skills, time, budget), the business-case cost ceiling, legal
  constraints, events; in an existing repo the stack from its manifests.
- **Output:** first every layer in one list (needed now, later, not at all) and one question: what you
  know and what you want to build by hand. Then a modular monolith by default; per layer 2–3 options
  ranked by your skills, operating cost, legal constraints, managed over self-hosted, lock-in; when your
  users' data could be lost and how it comes back; build vs buy; vendor prices, limits and missing features
  only from the vendor's own page (otherwise `not checked`); a cost check; non-functional must-haves and
  caching rules; observability targets (p95 response time and error rate per key action, uptime, a
  resource alarm), structured logs without personal data, error tracking and a health check, set up as one
  `fix` work item that ends with a test alert; open technical risks for spikes; what you put off and when
  it comes back.
- **Writes:** one `architecture` ADR per choice (`Proposed` until you confirm) and `solution.md` linking
  them. No code or scaffolding: the stack becomes real in the walking-skeleton slice built by `/deliver`.
- **Example:** `/product "I know Python and a bit of React. What should I build my booking app on?"`

### `delivery-plan` — walking skeleton, then thin slices

- **When:** after `spec.md` and the architecture ADRs; again after a delivered slice, a release checked in use,
  a new idea, a spec delta, a new `fix` item or an ADR in `Needs review`.
- **Reads:** stories, `solution.md` and its ADRs, `metrics.md`, open `fix` items, existing work items.
- **Output:** the roadmap: a walking skeleton, then stories in build order per milestone and time-boxed spikes,
  by riskiest assumption, then value, then dependency, with the release each milestone unblocks; the selling
  release always includes the money path when the business case charges money. Only the next item gets a number
  and its acceptance, stories, metric, dependencies and size S/M/L. Every product idea of yours is a `draft`
  story under Someday; open technical debt has its place in the order. Never hours; never tasks inside a slice.
- **Writes:** Roadmap and Do not lose in `spec.md`; the next `work_item` in its bound store (asks once where they
  live) as `proposed`, `ready` once you confirm it there. A re-plan touches only what is not delivered and
  removes what is.
- **Example:** `/product "Plan the build."`

### `go-to-market` — predictions first, small bets

- **When:** before the first campaign, before spending money, when a channel underperforms.
- **Reads:** the brief, `metrics.md`, `business-case.md`.
- **Output:** audience, offer, 1–3 channels; a prediction row `P-n` written before every action; a
  traffic gate before any A/B test (refused below the needed sample); a budget cap and stop rule for
  every paid action; an inline red-team pass; a manual weekly review.
- **Writes:** `go-to-market.md` with drafts labelled as drafts. Nothing is published, sent or bought;
  landing or pricing page changes are `fix` work items.
- **Example:** `/product "I have 500 PLN to get my first users for a recipe-planning app."`

### `positioning-offer` — say what is true, in words that sell

- **When:** after the brief and a validation result, before landing or pricing pages, outreach or bets.
- **Reads:** the brief (Customer language, register), `market-research.md`, `validation.md`,
  `business-case.md`.
- **Output:** a positioning statement, the offer (who, outcome, price anchor from the business case,
  what is included), messaging by audience, an objection map (objection, honest answer, evidence
  level), DRAFT landing and pricing copy with a claims trace: every claim points to an `F` or a tested
  `A`. No invented testimonials, quotes or numbers.
- **Writes:** `positioning-offer.md`; page changes as `fix` work items; messaging bets handed to
  `go-to-market`, which writes them as `P-n`.
- **Example:** `/product "Write the positioning and landing page for my scheduling tool for yoga studios."`

### `first-customers` — send cards you send, debriefs that count

- **When:** the offer is clear and you want the first 10–50 paying customers, or you bring results
  of a round you sent.
- **Reads:** the brief, `positioning-offer.md`, `business-case.md` (price), the prediction register
  and its tracker.
- **Output:** segments and places to reach them, conversation scripts, objection handling, follow-up
  cadence, and **send cards**: channel, exact DRAFT text, where and when, a rules check ("rules not
  verified, check before sending" unless you showed the rules), a prediction `P-n` written before
  sending, what to paste back and when, a budget cap. After you paste results: a debrief against the
  prediction, facts at their evidence level, "not enough signal" on small samples, one next step
  (≤ 1 week) and a kill criterion. Legal questions about unsolicited messages go to `legal-review`.
- **Writes:** `first-customers.md`, `P-n` rows in the shared register and
  `docs/product/data/first-customers-tracker.csv` with anonymised IDs only. It never sends anything.
- **Example:** `/product "Help me get my first 10 paying customers. I'm in two Facebook groups for tattoo artists."`

### `product-metrics` — measure what decides

- **When:** before instrumentation, before paid traffic, or when you bring data to read.
- **Reads:** your dated exports in `docs/product/data/` (no personal data) or aggregates pulled from a
  bound data source; GTM predictions, validation thresholds and the `solution.md` observability targets
  for comparison.
- **Output:** decision questions, one primary metric plus inputs, a funnel, `object_action` events with
  property types, time metrics where a decision needs them, privacy needs handed to `legal-review`,
  2–3 tool options (the choice is an ADR; heatmaps and recordings only above a stated traffic and after
  a consent check), a Data sources table with links, collection checks; an expectation per funnel step
  written as a `P-n` before each read; low-volume reads with "not enough signal"; health reads against
  the observability targets.
- **Writes:** `metrics.md`; instrumentation is always one `fix` work item for `/deliver` with each event as
  an assertion a regression test can make. Until `Collection status` is `verified`, nobody interprets the data.
- **Example:** `/product "What should I track in my habit-tracker app before launch?"`

### `ux-review` — walk the paths that matter

- **When:** before launch, after weak activation, when you share a URL, screenshots or a way to start
  the app.
- **Reads:** the brief and `metrics.md`, then the product itself, in this order: a URL you give, the
  app started locally (it proposes the start command and waits for your go-ahead), screenshots or
  recordings, the page files that render the screens. It clicks through with a browser automation tool
  your environment already has (for example Playwright) and installs none without your yes. It never
  reviews application code.
- **Safety:** a URL counts as production unless you say otherwise, and on production it only browses
  (no sign-ups, logins or form submits). Before starting the app it asks you to confirm test keys, no
  production database and no real email sending. It uses a fresh browser session without your
  sign-ins, never completes a payment, messages real people or deletes data, and stops every process
  it started.
- **Output:** findings `UX-n` on offer, onboarding, first useful result, purchase, errors and
  accessibility, each tied to a screenshot or flow step and rated `blocks` (cannot finish the path) /
  `hurts` / `minor`; labelled "heuristic review (no user study)" with the sources used; the cheapest
  real check.
- **Writes:** `ux-review.md` and the screenshots its findings cite (`docs/product/screens/ux-<date>/`);
  at most the top five fixes as `fix` work items with their finding IDs. A re-run walks again only the
  paths whose findings changed.
- **Example:** `/product "Review the signup flow; the app runs with npm run dev."`

### `legal-review` — applicability and the questions for a professional

- **When:** before launch, before collecting personal data or payments, when selling across borders.
- **Reads:** your answers on where you and your customers are, B2B or B2C, what the product is and
  which data it collects; official sources when your tool can reach them.
- **Output:** findings `L-n` with requirement, why it applies, source, check date, status, whether it
  blocks launch and a pass/fail "done when"; formalities (entity, VAT incl. EU OSS, invoicing, payment
  provider vs merchant of record); one question list for a lawyer and one for an accountant. Without
  source access the result is partial. It never declares the product compliant and is not legal advice.
- **Writes:** `legal-review.md`; code remediation (consent banner, data deletion, terms pages) as `fix`
  work items.
- **Example:** `/product "I'm launching an online course platform for adults in Poland and the Czech
  Republic. What do I need?"`

### `launch-readiness` — what blocks launch, with evidence

- **When:** in the days before launch or a large campaign.
- **Reads:** `metrics.md` and its data sources, `solution.md`, `legal-review.md`, `ux-review.md`,
  `go-to-market.md` and any `/deliver` audit reports you point to.
- **Output:** per area (main path, purchase, failed payment, cancellation, contact and support,
  monitoring, backups with restore evidence, measurement, legal, UX) `ready / blocker / later / not run`
  with evidence; a verdict: launch, launch with named risks you accept, or not yet. A backup without a
  restore test is an unverified blocker, and so is monitoring without targets and a dated test alert; an
  audit that was not run is "not run", never "clean".
- **Writes:** `launch-readiness.md`; code blockers as `fix` work items. It never re-runs audits.
- **Example:** `/product "We launch on Monday. Are we ready?"`

## Standalone or handed off to `/deliver`

Product stages produce conversation and documents. Anything that becomes code is a work item `W-n`
(`kind: slice | spike | fix`, status `proposed | ready | in progress | delivered (evidence)`). You start
`/deliver` with a `ready` item or a story from the roadmap; at the end it marks the item `delivered` with evidence in
whichever store
it lives in (or asks you to, when that store's connector is unavailable), and `/product` reads that status.

| Stage | Artifact | Standalone (conversation + docs only) | Hands off to `/deliver` (coding) |
|---|---|---|---|
| `product-strategy` | `brief.md` | always | `brief.md` is input for `/deliver`'s design doc on feature work |
| `product-red-team` | `product-red-team.md` | always; also on GTM and launch plans | — |
| `market-research` | `market-research.md` | always; dated sources, third-party data | — |
| `business-case` | `business-case.md` | always; actuals vs plan from your exports | — |
| `validate-product` | `validation.md` | interviews, manual pre-orders, price tests, concierge tests, post-launch churn interviews | fake door, landing page, waitlist → `fix` work item |
| `product-spec` | `spec.md` (stories) | MVP scope, priorities, stories, acceptance, out of scope | stories feed `delivery-plan`; no tech choices |
| `solution-architecture` | ADRs + `solution.md` | architecture style, stack per layer, build vs buy, hosting, non-functional needs | the stack is input for the walking skeleton and every `/deliver` design doc; no code |
| `delivery-plan` | Roadmap in `spec.md`, the next work item | walking skeleton, vertical slices, spikes, order | **always**: each slice or spike is a work item `/deliver` executes from its own design doc |
| `product` | skips, bindings | always; read-only map + one recommendation | — (may recommend `/deliver S-n` or `/deliver W-n`) |
| `go-to-market` | `go-to-market.md` + drafts | messages, prediction register, budget caps | landing or pricing page changes |
| `positioning-offer` | `positioning-offer.md` | positioning, offer, objections, DRAFT page copy with a claims trace | landing or pricing page changes → `fix` work item |
| `first-customers` | `first-customers.md` + tracker | send cards you send, follow-ups, debriefs | — (a page or checkout it needs → `fix` work item) |
| `product-metrics` | `metrics.md` | questions, funnel, event schema, privacy, data reads | **instrumentation always**: `/deliver` reads `metrics.md` and asserts event names and schemas in regression tests |
| `ux-review` | `ux-review.md` | heuristic review in the running app or from screenshots, prioritised findings | fixes as work items with finding IDs |
| `legal-review` | `legal-review.md` | applicability, dated sources, lawyer and accountant questions | consent banner, data deletion, terms pages |
| `launch-readiness` | `launch-readiness.md` | readiness verdict per area | code blockers; reuses `/deliver` review and audit evidence, never re-runs audits |

Small fixes from UX, legal or metrics go straight in as `fix` work items; the next `delivery-plan`
run absorbs them into the order.

**Greenfield:** `solution-architecture` ADRs → `delivery-plan` W-1 walking skeleton → `/deliver` builds it
→ write the now-real commands into `AGENTS.md` and wire the repository's own hooks and CI → next slices.
For the first slice ask for the security pass explicitly. In an existing product,
`solution-architecture` keeps the current stack and proposes a change only through an ADR with a reason.

## Typical paths

These are routes, not gates. Nothing starts without your go; `/product` offers the next step and you
can start midway, loop back or skip what does not apply.

| Situation | Path |
|---|---|
| New product | strategy → red-team → market-research → business-case (pricing) → validate → spec → solution-architecture → delivery-plan → `/deliver` per slice |
| Weak adoption | metrics read + UX review + post-launch validation → hypothesis → experiment → spec delta → delivery-plan re-run → `/deliver` |
| Preparing a launch | go-to-market + legal and formalities early enough to affect the build → fixes via `/deliver` → launch-readiness |
| First revenue | positioning-offer → first-customers rounds (send card → you send → debrief) → business-case actuals → the stage the gap points to |
| Already launched | metrics read → the stage the data points to → `/deliver` |
| Small, well-understood engineering change | `/deliver` only |

## Decisions (ADRs)

Decisions live in ADRs, by default `docs/adr/NNN-<slug>.md` (or the `adr` store bound in
`stores.json`; an existing ADR directory and its numbering are reused).

- **Who writes them:** the product stages (for example `product-strategy` for a revenue model change,
  `solution-architecture` for each stack choice, `product-metrics` for the analytics tool) and `/deliver` at
  the end of a task, which proposes one (`Proposed`) for each decision in the task's design doc that is hard to
  undo and has no ADR yet.
- **When:** only for a decision that is hard to undo: data, privacy, architecture, revenue model.
- **When not:** how a screen behaves, what is measured and working rules stay in the design doc, `metrics.md` or
  the repository's rules; a changed segment or direction stays in the brief.
- **Status:** `Proposed` until you confirm the decision itself ("decide for me" is not a confirmation);
  your yes to a merge also accepts the ADRs `/deliver` showed you. After acceptance only `Status` changes, and
  an ADR never says what is built (the code, work items and story statuses do): a new decision is a new ADR with
  `Supersedes`, and the old
  one becomes `Superseded by ADR-NNN`, or `Accepted; decision N superseded by ADR-NNN` when only part
  of it changes. A declined proposal becomes `Rejected (date, reason)`. When an assumption behind an ADR
  is disproved, it becomes `Needs review` and `/product` marks the gates that rely on it `stale`. The
  ADR directory's `README.md` lists every ADR with its decision, never its status.
- **Template** (shared by every product stage and `/deliver`): Date, Status, Type
  (`product | architecture`), Supersedes, Source; sections Context, Decision, Basis (register
  IDs), Alternatives considered, Consequences, Revisit when.

`design-docs/` files are `/deliver`'s plans and review records, and the home of every decision that is not hard
to undo. An ADR wins over any other document, and the conflicting document gets fixed.

## Attribution

A few methods were borrowed and rewritten, never copied verbatim, and nothing is a dependency. Each stage
file names its source and license inline; [SOURCES.md](SOURCES.md) in this source repo lists every source with
its commit. APM installs only the skill folders, so `SOURCES.md` is not copied into your repository.
