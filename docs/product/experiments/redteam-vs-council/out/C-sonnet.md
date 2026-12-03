## Where the Council Agrees

All five advisors converged independently on the same diagnosis: the plan builds a free scheduling tool, and the business case needs a product that charges money.

- **No subscription billing.** The delivery plan has "Payment milestone: —". No story covers trial, charging 39/149 PLN, trial expiry, yearly/monthly switch, one-click cancel, the 30-day refund or Team VAT invoices. `trial_started` and `subscription_paid` are imported as events but nothing emits them. Built as planned, MRR is 0 and A-1 (25% trial-to-paid) cannot even be measured.
- **No student payments.** The offer promises card/BLIK "straight from the reminder". The spec only has S-6, a manual unpaid list, and ADR-001 names no payment provider. The 2% fee line (A-3, about 2,400 PLN) has no code behind it.
- **Team plan contradicts ADR-001.** One account is one tutor, and the ADR's own consequences say a second account type means migrating every table. Team seats (A-2, 20% of revenue) are impossible on this architecture.
- **SMS has no home.** S-4 requires SMS within 24h ± 10 min. The ADR provides only e-mail and no background workers, and the cost ceiling has no SMS line.
- **The spec goal is smaller than the business case.** It proves usage, not willingness to pay. Its "Open questions: None" is false.
- **What holds:** the pain evidence (F-1, F-2, F-3; 9 of 12 lose lessons to no-shows, 6 of 12 chase payments), the Solo/Team arithmetic and the walking skeleton in W-1 to W-4.

## Where the Council Clashes

- **Start next week or not.** The Contrarian, Expansionist and Executor say do not start as planned. First Principles and the Outsider allow W-1 (and W-2), with a warning. The split is about what "start" means. Everyone agrees W-1 to W-4 is safe. They disagree on whether W-2 is safe before the account model is settled. W-2 creates the first tables, so the stricter view is right.
- **Is the fee a risk or an upside?** The Expansionist calls payments the biggest lever and says the fee may be under-modelled. The others, and four of five reviewers, say the fee line is broken. 30% of about 265 paid accounts is about 80 tutors, and at 4,000 PLN and 2% that is about 6,400 PLN, not 2,400. A-3 also has no behavioral evidence. The Expansionist's reading is speculation. The mismatch is a defect in the model, not an opportunity.
- **Build the payment slices or cut the promise.** The Executor offers a fallback: if Team and student payments are deferred, rewrite the business case to Solo-only without fee income, and make the offer copy match. First Principles frames it as "ship the fee in v1 or remove it from the offer". The Contrarian simply says write the slices. Both paths are valid. They differ on whether the fee is a core earner or the least validated assumption.

## Blind Spots the Council Caught

- **Yearly pricing dilutes the base MRR.** Only First Principles caught it: 390 PLN a year is 32.5 PLN a month, below the 39 PLN base, so base MRR is overstated. Four reviewers called it out as a key catch.
- **The Executor blessed broken numbers.** It said the scenario math and cost model hold, while three advisors showed the fee line does not reconcile. It also listed the cost ceiling as holding while noting SMS is missing.
- **Nobody sized the gaps.** The question asked what the gaps cost. No advisor gave a schedule or effort estimate for billing, student payments or an account migration. The costs stated are qualitative: zero revenue at launch, and a migration of every table if the account model is fixed late. No file supports a number, so none is given here.
- **Nobody tested willingness to pay.** The evidence is pain, not payment. A-1 (25% trial-to-paid), A-3 and the 15 Team accounts have no payment-behavior evidence. Four reviewers asked for a cheap pre-build test, such as a manual invoice or payment link pilot.
- **Student payments are regulated work.** Provider onboarding, KYC, payouts, refunds, chargebacks, VAT and invoicing, SMS consent and RODO were never raised. They make "just add a slice" slower than the advisors assumed. The advisors did not read the legal files, so the size of this is unknown.
- **No validation gates or kill criteria** exist before the money path is built, and the status of the records (proposed vs accepted, stale vs current) was not checked.

## The Recommendation

Do not start building next week as planned. Start only what is safe: W-1, and W-2 only after the account model is decided. Do not treat W-1 to W-5 as launch scope.

The five documents agree on the problem (no-shows and chasing payments are real) and disagree about how it earns money. The business case earns from subscriptions, a 2% student-payment fee and Team seats. The spec, the delivery plan and ADR-001 build none of these. As planned you get a free scheduler with MRR of 0, no student payments and no Team plan, and the fee line in the business case does not even add up on its own inputs.

The money path has to be decided before the first account table exists, because the Team contradiction is free to fix now and a migration of every table later. Decide whether student payments and Team are in the MVP. If yes, add a payment milestone to the delivery plan with subscription billing and trial-to-paid, student payments, and a spike on SMS and cron timing. Fix the account model to match. If no, rewrite the business case to Solo-only without the fee, fix the yearly-price dilution, and align the offer copy and the spec goal. Either way, correct the fee arithmetic and mark A-3 as unvalidated. Then re-plan from the updated spec.

## The One Thing to Do First

Make one explicit decision this week, and write it into the records: is the money path (subscription billing plus student payments plus Team seats) in the MVP, or is the MVP a Solo subscription only? Record it as a change to the spec goal and ADR-001 (the account model), and as a payment milestone in the delivery plan or a rewritten business case. Nothing else, including the sizing, the account tables and the W-2 start, can be settled until this decision is made.
