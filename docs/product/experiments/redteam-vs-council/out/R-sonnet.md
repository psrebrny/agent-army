**Conclusion: they do not fit. Built exactly as planned, TutorDesk is a good scheduling and reminder app that cannot charge anyone.** The assumption I used: you want a product that can earn what the business case assumes. Do not start building next week as planned. Start next week after a short revision, a few days of editing the spec, the ADR and the plan and no code (see "Start next week?" below).

Everything below comes from the five files you listed. Where a number needed a source I do not have, it is marked UNSOURCED. Full artifact: /private/tmp/claude-502/s/661678156875/scratchpad/exp/ws-R-sonnet/docs/product/product-red-team.md

## What is missing or contradictory, and what it costs (ranked)

**R-1. No way to charge (blocks launch).**
- The business case and offer promise a 14-day trial without a card, a monthly/yearly choice, one-click cancel, a 30-day refund and a VAT invoice on every Team payment.
- The spec has no story for any of it, and the delivery plan has "Payment milestone: —".
- `subscription_paid` and `trial_started` are imported as must-have events, but nothing in the plan emits them.
- Cost: MRR is 0 in every scenario, and A-1 (25% trial to paid) cannot be tested.

**R-2. Team plan is blocked by ADR-001 (blocks launch for Team).**
- ADR-001 says one account is one tutor and every table is keyed by `tutor_id`, so there are no seats, shared students or shared billing.
- Team is 2,235 PLN of 11,985 in Base (18.6%), which is already under A-2's 20%. It is 5,960 of 26,240 in High.
- The ADR itself admits that adding a second kind of account means migrating every table.
- This is cheap to fix before W-1 and W-2 create tables, and expensive once there is live data.

**R-3. Student payments (the 2% fee) are promised but absent.**
- The offer says "your students pay you online, by card or BLIK, straight from the reminder."
- The spec has only S-6, an unpaid list marked "should". There is no pay link, no payment provider in the ADR, and no story for marking a lesson paid or unpaid.
- W-5 is "proposed" and sits outside any payment milestone.
- Cost: the 2,400 PLN/month fee line in Base is lost, and half the headline message ("no more chasing payments") has nothing behind it.
- The fee line also does not add up. 30% of 265 paid tutors x 4,000 PLN x 2% is about 6,360, not 2,400; 2,400 matches only about 30 tutors (roughly 11%).
- The provider cost on student payments is not in the costs, which cover subscription charges only. Whether 2% is profitable is UNSOURCED: check at the provider.

**R-4. The reminder channel and its cost are undecided (within 30 days).**
- S-4 is an SMS, but the ADR names only an e-mail provider.
- The costs list has no SMS line: 810 PLN listed against a 1,500 PLN ceiling, with SMS volume growing with every lesson.
- "24 h ± 10 min" runs on the host's cron, and no file states its granularity.
- This is the core promise (F-1), so it needs a spike.

**R-5. The MVP goal measures usage, not money (within 30 days).**
- The goal is "tutors keep using it and reminders cut no-shows". A-1, A-2 and A-3 cannot be read from what gets built.
- `lesson_held` has no "mark held" story.

**R-6. The business-case arithmetic does not tie (track).**
- MRR counts all Solo users at 39 PLN, although 30% are expected on yearly (32.5 PLN/month). With that mix Base is about 11,498 PLN, not 12,000 (about 4% lower).
- "Break-even in month 5" has no ramp behind it.
- 150 trials a month sits against 14 waitlist e-mails, and no go-to-market plan exists.
- F-3 is a free waitlist sign-up, so there is no evidence anyone will pay 39 PLN.

## What holds
- The core loop S-1 to S-5 matches the interview pain (F-1: 9 of 12 tutors lose lessons to no-shows).
- The listed costs fit the 1,500 PLN ceiling.
- ADR-001 is honest about its own cost.
- Dependencies W-1 to W-4 are consistent with each other.

## The one thing to do first
Reconcile the spec with the business case before any table exists, in one pass that produces three things:
1. Must stories for the money path: trial, subscription, cancel and switch, refund, VAT invoice.
2. A decision on whether Team and student payments are in the MVP. If they are, write ADR-002 superseding ADR-001 with an organisation/tenant model, an SMS provider and a payment provider. If they are out, remove them from the offer, from the pricing copy and from Base.
3. A rewritten MVP goal that includes a paid conversion read.

These are proposals only. I did not edit the brief, spec, ADR or plan.

## Start next week?
Not as written. W-1 and W-2 create the account and student tables, which is exactly where R-2 bites. The revision above is a few days of editing, not weeks. After it, start building, with billing as a slice and a payment milestone in the plan. Building the current launch set would give you a product that is hard to monetise and has to be reworked at the data-model level.

## Not assessed
- Go-to-market: there is no channel for 150 trials a month.
- Usability.
- Legal and privacy: `metrics.md` and legal review L-2 are cited but were outside the files you listed. Handling student money may need `/legal-review`.
- Team capacity: one maintainer for billing, SMS, payments, invoicing and Team.
- SMS and payment provider prices: no source in the files.

stage 6 · full picture: /product
