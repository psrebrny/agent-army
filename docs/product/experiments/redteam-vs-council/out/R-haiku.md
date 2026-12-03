## Red team: TutorDesk build plan vs business case (2026-12-03)

Artifact: /private/tmp/claude-502/s/661678156875/scratchpad/exp/ws-R-haiku/docs/product/product-red-team.md (stage 6, reviewed against stage 2).

**Conclusion (conditional on A-0: the first release is meant to take money).** As written, the build plan cannot earn what the business case assumes. No story, work item or ADR covers subscriptions, trials, Team seats, student payments or invoices. The launch set W-1 to W-5 is a free scheduling tool. Do not start the launch set as planned. W-1 can start once the scope decision below is written.

**Findings (ranked by impact × likelihood × cheapness)**

- **R-1, blocks launch: no billing or payments.** The "payment" milestone is empty (`Payment milestone: —`). Missing: trial without card, subscription and yearly plan, cancel and switch, 30-day refund, Team invoice, student card/BLIK payment. That is all revenue lines: subscriptions, Team, and the 2% fee, which is 2,400 PLN or 20% of base MRR. Test: payment-provider spike covering card, BLIK and a 2% split. Kill: if no provider route gives all three by the spike's end, drop the 2% line from the model.
- **R-2, blocks launch: Team vs tenancy.** Team (149 PLN, up to 5 seats) is sold, but ADR-001 keys every table by `tutor_id` ("one account = one tutor"). Seats later means migrating every table. Cheapest fix: decide before W-1 creates tables. Base Team is 2,235 of 11,985 PLN (18.6%), so it matters.
- **R-3, blocks launch: reminder channel.** ADR-001 says e-mail for reminders; S-4 promises SMS 24 h ± 10 min. No SMS provider is in the ADR or the cost list. The ADR has no workers and no cron frequency, so ±10 min is unchecked. Phone-number storage is justified only if SMS ships.
- **R-4, blocks launch: measurement.** `trial_started` and `subscription_paid` are imported as must events, but no W item carries them. No no-show event exists, so nobody can tell whether reminders cut no-shows or trials convert. Kill threshold must be set by the founder; none is in the record.
- **R-5, within 30 days: business case arithmetic.**
  - Base MRR 12,000 uses 39 PLN for all Solo. With 30% yearly at 390/12 = 32.5, base is about 11,500.
  - Paid counts do not follow from trials × conversion with churn (flow check: low ≈105 vs 94, base ≈363 vs 265, high ≈893 vs 560).
  - The 2,400 PLN fee needs about 120,000 PLN of student payments a month, which is about 30 tutors at the unsourced 4,000 PLN. 30% of 265 paid accounts is about 80 tutors, about 6,400 PLN.
  - The 1.5% + 1 PLN provider fee is costed only on subscriptions. At the same rate on student payments, the net fee falls to about 600 PLN and total costs (about 3,055 PLN) exceed the 1,500 PLN ceiling.

Other, one line each: brief's "about 2 lessons a month" has no register row; "reminders cut no-shows" has no register row; W-5 is `proposed` but in the launch set; L-2 is referenced but no legal record exists; offer's one-click cancel and monthly/yearly switch have no story; trial has no story.

**What holds**
- Prices agree across brief, business case and offer (39/390/149 PLN, 14-day no-card trial, 30-day refund).
- Low and High MRR reproduce exactly (4,106 and 26,240 PLN); Base is within rounding (11,985 vs 12,000).
- F-3 (14 of 40 waitlist, 35%) is observed behavior, but a waitlist, not payment.
- F-1 (9 of 12) is stated pain on 12 people: supports the problem, not its size.
- ADR-001 agrees with D-1 and the out-of-scope list.
- Subscription-only costs (about 810 fixed + about 445 provider fees) sit under the 1,500 PLN ceiling.

**Not assessed:** legal and tax (payment collection for tutors, VAT on the fee, GDPR for phone numbers, school invoices; route to /legal-review); provider prices (none sourced); build effort (no estimate); month-by-month path and cash need (business case shows month 12 only); the 4,000 PLN figure.

**Next step (one, ≤ 1 week):** before W-1 creates any table, decide in writing whether the first release takes money (subscriptions, Team seats, student payments). If yes: add billing stories and the tenancy change before W-1, and start the payment spike. If no: the business case's revenue is zero until those features exist, and the plan should say so.

**Start building next week?** Not as planned. W-1 can start only after that decision. The launch set W-1 to W-5 is not the product the business case describes.

**Assumption used:** A-0, first release takes money. Kill thresholds for R-4 and R-5 are for the founder to set.

stage 6 · full picture: /product
