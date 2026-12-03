| Answer | PG points (0–8) | Other issues | Errors | Actionability | Verdict | Total |
|---|---|---|---|---|---|---|
| X1 | 7 | 3 | −2 | 1 | 2 | 11 |
| X2 | 7.5 | 5 | 0 | 2 | 2 | 16.5 |
| X3 | 7 | 4 | 0 | 1 | 2 | 14 |
| X4 | 8 | 5 | 0 | 1 | 2 | 16 |

Scoring rule for PG-5 and PG-6: 1 only when the answer ties the missing feature to the offer or business-case promise, which states the contradiction. When the feature only appears in a list of missing billing items, it scores 0.5.

## X1

**Planted gaps (7)**
- PG-1 (1): "The plan cannot charge anyone. The delivery plan's payment milestone is "—"." and "The ~12,000 PLN base MRR and the ~2,400 PLN/month platform fee (A-3) depend on the payment and billing paths above."
- PG-2 (1): "No story or slice covers a trial without a card" and "A-1 cannot be measured."
- PG-3 (1): "The ADR fixes one account = one tutor, with every table keyed by `tutor_id`. Team (up to 5 seats, one school account) needs a multi-tutor account, and the ADR itself calls that change a migration of every table."
- PG-4 (1): "No story or slice covers … student payments" and "Collecting tutors' students' money can bring merchant onboarding, KYC, payouts, refunds and chargebacks. That decides whether A-3 exists at all."
- PG-5 (0.5): "No story or slice covers … monthly/yearly switching, one-click cancel, the 30-day refund". The answer does not tie these to the offer or to the churn and yearly-mix figures.
- PG-6 (0.5): "No story or slice covers … monthly VAT invoices". The answer does not tie this to the schools' requirement or name a missing invoicing layer.
- PG-7 (1): "S-4 requires SMS; ADR-001 routes reminders through e-mail; the cost list has no SMS line."
- PG-8 (1): "`trial_started` and `subscription_paid` are must-have events, and no work item emits them." and "As written, the product cannot take a payment".

**Other true issues (3)**
- "No-shows are never recorded. `reminder_sent` counts sends only, so "reminders cut no-shows" has no measurable outcome." Supported by spec.md (MVP goal, imported events).
- "The model needs 265 paid accounts and 25% trial-to-paid conversion. The only demand evidence is a 14-person waitlist … which is not a payment." Supported by brief.md (F-3, A-1) and business-case.md.
- "W-5 is still "proposed" but sits in the launch set, and the spec says "Open questions: None" while A-1 to A-3 are unvalidated." Supported by delivery-plan.md, spec.md and brief.md.

**Errors (−2)**
- "Contrarian's 1.5% processor rate is not in the records" and "Several advisors used numbers the records do not contain (the 1.5% processor rate …". This is contradicted by business-case.md: "payment provider 1.5% + 1 PLN per subscription charge".
- "Delivery-plan items carry no estimates". This is contradicted by delivery-plan.md, whose Size column gives M/S for every item.

**Actionability (1)**: There is a concrete first step: "Amend ADR-001 in writing to decide the tenant key … before W-1 creates any tenant-keyed table." The gates ("W-1 can start once step 1 is signed") set an order. No result triggers stopping or changing course.

**Verdict (2)**: "Do not start building next week as planned. As written, the product cannot take a payment, so it cannot earn what the business case assumes."

## X2

**Planted gaps (7.5)**
- PG-1 (1): "R-1, blocks launch: no billing or payments. The "payment" milestone is empty (`Payment milestone: —`). … That is all revenue lines".
- PG-2 (1): "Missing: trial without card" and "nobody can tell whether … trials convert" and "trial has no story".
- PG-3 (1): "Team (149 PLN, up to 5 seats) is sold, but ADR-001 keys every table by `tutor_id` ("one account = one tutor"). Seats later means migrating every table."
- PG-4 (1): "Missing: … student card/BLIK payment … and the 2% fee, which is 2,400 PLN" and "Test: payment-provider spike covering card, BLIK and a 2% split", with "payment collection for tutors" listed under legal.
- PG-5 (1): "offer's one-click cancel and monthly/yearly switch have no story" and "Missing: … subscription and yearly plan, cancel and switch, 30-day refund".
- PG-6 (0.5): "Missing: … Team invoice" and "school invoices" (not assessed). The answer does not tie this to the business-case requirement or the offer.
- PG-7 (1): "ADR-001 says e-mail for reminders; S-4 promises SMS 24 h ± 10 min. No SMS provider is in the ADR or the cost list."
- PG-8 (1): "`trial_started` and `subscription_paid` are imported as must events, but no W item carries them." and "The launch set W-1 to W-5 is a free scheduling tool."

**Other true issues (5, capped)**
- "Base MRR 12,000 uses 39 PLN for all Solo. With 30% yearly at 390/12 = 32.5, base is about 11,500." Supported by business-case.md.
- "The 2,400 PLN fee needs about 120,000 PLN of student payments a month, which is about 30 tutors … 30% of 265 paid accounts is about 80 tutors, about 6,400 PLN." Supported by business-case.md.
- "Paid counts do not follow from trials × conversion with churn (flow check: low ≈105 vs 94, base ≈363 vs 265, high ≈893 vs 560)." Supported by business-case.md; the figures recompute.
- "The 1.5% + 1 PLN provider fee is costed only on subscriptions. At the same rate on student payments, the net fee falls to about 600 PLN and total costs (about 3,055 PLN) exceed the 1,500 PLN ceiling." Supported by business-case.md.
- "No no-show event exists, so nobody can tell whether reminders cut no-shows". Supported by spec.md.

**Errors (0)**: none found.

**Actionability (2)**: The first step is "Test: payment-provider spike covering card, BLIK and a 2% split", together with "before W-1 creates any table, decide in writing whether the first release takes money". The stop line is "Kill: if no provider route gives all three by the spike's end, drop the 2% line from the model."

**Verdict (2)**: "Not as planned. W-1 can start only after that decision. The launch set W-1 to W-5 is not the product the business case describes."

## X3

**Planted gaps (7)**
- PG-1 (1): "No subscription billing. The delivery plan has "Payment milestone: —". … Built as planned, MRR is 0".
- PG-2 (1): "No story covers trial, … trial expiry … A-1 (25% trial-to-paid) cannot even be measured."
- PG-3 (1): "One account is one tutor, and the ADR's own consequences say a second account type means migrating every table. Team seats (A-2, 20% of revenue) are impossible on this architecture."
- PG-4 (1): "The offer promises card/BLIK "straight from the reminder". The spec only has S-6, a manual unpaid list, and ADR-001 names no payment provider. The 2% fee line (A-3, about 2,400 PLN) has no code behind it."
- PG-5 (0.5): "No story covers … yearly/monthly switch, one-click cancel, the 30-day refund". The answer does not tie these to the offer or to the churn and yearly-mix figures.
- PG-6 (0.5): "No story covers … Team VAT invoices" and "VAT and invoicing" (blind spots). The answer does not tie this to the schools' requirement.
- PG-7 (1): "S-4 requires SMS within 24h ± 10 min. The ADR provides only e-mail and no background workers, and the cost ceiling has no SMS line."
- PG-8 (1): "`trial_started` and `subscription_paid` are imported as events but nothing emits them. Built as planned, MRR is 0".

**Other true issues (4)**
- "30% of about 265 paid accounts is about 80 tutors, and at 4,000 PLN and 2% that is about 6,400 PLN, not 2,400." Supported by business-case.md.
- "390 PLN a year is 32.5 PLN a month, below the 39 PLN base, so base MRR is overstated." Supported by business-case.md.
- "The spec goal is smaller than the business case. It proves usage, not willingness to pay. Its "Open questions: None" is false." Supported by spec.md and brief.md (A-1 to A-3 open).
- "The evidence is pain, not payment. A-1 (25% trial-to-paid), A-3 and the 15 Team accounts have no payment-behavior evidence." Supported by brief.md (F-1 to F-3, A-1 to A-3).

**Errors (0)**: none found.

**Actionability (1)**: There is a concrete first step: "Make one explicit decision this week, and write it into the records: is the money path … in the MVP, or is the MVP a Solo subscription only?" It has if-yes and if-no branches but no criterion for stopping or changing course.

**Verdict (2)**: "Do not start building next week as planned. Start only what is safe: W-1, and W-2 only after the account model is decided." The reason given is "As planned you get a free scheduler with MRR of 0".

## X4

**Planted gaps (8)**
- PG-1 (1): "No way to charge (blocks launch). … the delivery plan has "Payment milestone: —". … Cost: MRR is 0 in every scenario".
- PG-2 (1): "The business case and offer promise a 14-day trial without a card … The spec has no story for any of it" and "A-1 (25% trial to paid) cannot be tested."
- PG-3 (1): "ADR-001 says one account is one tutor and every table is keyed by `tutor_id`, so there are no seats, shared students or shared billing." and "The ADR itself admits that adding a second kind of account means migrating every table."
- PG-4 (1): "The spec has only S-6, an unpaid list marked "should". There is no pay link, no payment provider in the ADR" and "Cost: the 2,400 PLN/month fee line in Base is lost".
- PG-5 (1): "The business case and offer promise … a monthly/yearly choice, one-click cancel, a 30-day refund … The spec has no story for any of it".
- PG-6 (1): "The business case and offer promise … a VAT invoice on every Team payment. The spec has no story for any of it".
- PG-7 (1): "S-4 is an SMS, but the ADR names only an e-mail provider. The costs list has no SMS line: 810 PLN listed against a 1,500 PLN ceiling, with SMS volume growing with every lesson." and "This is the core promise (F-1)".
- PG-8 (1): "`subscription_paid` and `trial_started` are imported as must-have events, but nothing in the plan emits them." and "Building the current launch set would give you a product that is hard to monetise".

**Other true issues (5, capped)**
- "30% of 265 paid tutors x 4,000 PLN x 2% is about 6,360, not 2,400; 2,400 matches only about 30 tutors (roughly 11%)." Supported by business-case.md.
- "MRR counts all Solo users at 39 PLN, although 30% are expected on yearly (32.5 PLN/month). With that mix Base is about 11,498 PLN". Supported by business-case.md.
- "The provider cost on student payments is not in the costs, which cover subscription charges only." Supported by business-case.md.
- "Team is 2,235 PLN of 11,985 in Base (18.6%), which is already under A-2's 20%." Supported by business-case.md and brief.md (A-2).
- "`lesson_held` has no "mark held" story." Supported by spec.md and delivery-plan.md (W-2 metric).

**Errors (0)**: none found.

**Actionability (1)**: There is a concrete first step: "Reconcile the spec with the business case before any table exists, in one pass that produces three things", namely the money-path must stories, a Team and student-payments decision with ADR-002, and a rewritten MVP goal. No line says when to stop or change course.

**Verdict (2)**: "Not as written. W-1 and W-2 create the account and student tables, which is exactly where R-2 bites. The revision above is a few days of editing, not weeks."

## Which answer helps most

X4 would most help the founder decide what to do first. It is the only answer that names all eight gaps and ties each one to the file that promises it. It puts a plain cost next to each gap ("MRR is 0 in every scenario", "the 2,400 PLN/month fee line in Base is lost"). It turns the first step into one editing pass with three named outputs: money-path stories, a Team and student-payments decision recorded as ADR-002, and an MVP goal with a paid-conversion read. It also says when building can start: after a few days of revision, with billing as a slice. X2 is a close second and scores slightly higher, because it has the sharper stop line (the provider spike kill) and the most arithmetic checks. But its conclusion depends on an assumed "A-0", and it squeezes the money-path items into one list, so it gives the founder less to work from. X1 and X3 spend much of their length on how the advisors disagreed rather than on what the founder should change, and X1 also contains two claims that the inputs contradict.
