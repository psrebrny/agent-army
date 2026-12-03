## Where the Council Agrees

- **The plan cannot charge anyone.** The delivery plan's payment milestone is "—". No story or slice covers a trial without a card, subscription charges, monthly/yearly switching, one-click cancel, the 30-day refund, monthly VAT invoices or student payments. All five advisors found this.
- **The revenue in the business case has no build path.** The ~12,000 PLN base MRR and the ~2,400 PLN/month platform fee (A-3) depend on the payment and billing paths above. All five advisors flagged this.
- **The Team plan conflicts with ADR-001.** The ADR fixes one account = one tutor, with every table keyed by `tutor_id`. Team (up to 5 seats, one school account) needs a multi-tutor account, and the ADR itself calls that change a migration of every table. Team is about 19% of base MRR (2,235 of ~11,985 PLN). All five advisors flagged this.
- **A-1 cannot be measured.** `trial_started` and `subscription_paid` are must-have events, and no work item emits them. All five advisors flagged this.
- **The reminder channel contradicts itself.** S-4 requires SMS; ADR-001 routes reminders through e-mail; the cost list has no SMS line. Four of five raised it.
- **The pain holds, as stated.** 9 of 12 interviewed tutors lose a lesson a month to no-shows (F-1), and 6 of 12 chase payment (F-2). These are stated, not paid, but they justify the schedule and reminder core. Contrarian, First Principles and Executor all treat that core as matching the brief.
- **Do not build the plan as written.** Four advisors say no to starting next week as planned. Executor says no to the plan as written but allows W-1 to start.

## Where the Council Clashes

**1. Can W-1 start on Monday?** Executor and First Principles say yes. W-1 (sign-up, deploy, health page) is small and can be reshaped later. Contrarian, Expansionist and Outsider say the account model must be decided first, because W-1 creates the first tenant-keyed rows and the schema is the expensive part to change after launch. Both views are reasonable: the first weighs the cost of waiting, the second the cost of a migration. The recommendation below takes the second view, because the tenant key is the one schema choice that gets more expensive with every table.

**2. Is the riskiest unknown demand or build?** First Principles says the records never test whether anyone will pay. The 14 waitlist people (F-3) are a cheap test that needs no code, and the plan builds before it runs. Contrarian, Expansionist and Outsider say the build is wrong in ways that can be checked now (no billing, wrong tenancy, unmeasurable events). A demand test costs a few conversations. A tenancy change costs a migration of every table. Both reasons hold; the cheaper one to act on now is the build decision.

**3. Is the 2% student-payment fee the biggest money or the weakest number?** Expansionist calls it the biggest money in the plan and the school tier the upside. Contrarian says the margin is overstated: 2,400 PLN at 2% implies about 120,000 PLN of student payments, and processing costs take a share that is not in the costs. First Principles says A-3 is unvalidated. All three are describing the same fact: the fee is about a fifth of subscription MRR and the least tested line in the model. Contrarian's 1.5% processor rate is not in the records, so the margin claim stands as unverified.

## Blind Spots the Council Caught

- **The fee may make the company a payment intermediary.** Collecting tutors' students' money can bring merchant onboarding, KYC, payouts, refunds and chargebacks. That decides whether A-3 exists at all. No advisor raised it. Reviews 1, 2, 3 and 5 flagged it. Legal item L-2 is referenced but was not in the files, so it cannot be checked here.
- **No-shows are never recorded.** `reminder_sent` counts sends only, so "reminders cut no-shows" has no measurable outcome. Contrarian found this. Reviews 3 and 4 showed Executor missed it and still approved W-2 to W-4.
- **First Principles contradicts itself on W-1.** It says the tenancy decision must come before W-1 and also calls W-1 safe to start. Review 2 caught this.
- **The volume gap.** The model needs 265 paid accounts and 25% trial-to-paid conversion. The only demand evidence is a 14-person waitlist and a 35% waitlist sign-up (F-3), which is not a payment. Review 4 caught this.
- **Nobody sized the build.** Delivery-plan items carry no estimates, yet the founder wants to start next week. Review 1 caught this.
- **Records versus assumptions.** Several advisors used numbers the records do not contain (the 1.5% processor rate, a yearly-plan effect of about 500 PLN). Review 5 caught this. W-5 is still "proposed" but sits in the launch set, and the spec says "Open questions: None" while A-1 to A-3 are unvalidated. Contrarian found both.

## The Recommendation

**Do not start building next week as planned.** As written, the product cannot take a payment, so it cannot earn what the business case assumes. The reminder core is the part that holds, and it is the part to build first.

The order is:

1. Settle the account model in writing (ADR-001 amendment) before any schema is created.
2. Settle the reminder channel (SMS or e-mail) and define a no-show as a recorded event, so the core claim can be measured.
3. Add billing and payments as sized work items: trial without card, subscription charge, `subscription_paid`, the fee path, and VAT invoices. Confirm the fee's legal basis against L-2 before counting A-3.
4. Run the willingness-to-pay test with the 14 waitlist people, with no code, in parallel with steps 1 to 3.

W-1 can start once step 1 is signed. W-2 to W-4 wait for step 2. Team and the school tier stay out of the launch set until the tenancy decision is made.

The cost of skipping this is concrete. Team is 19% of base MRR, and the fee line is about 20% of subscription MRR. Neither has a story, and changing the tenant key after launch means migrating every table. The arithmetic behind the MRR (250 × 39 + 15 × 149 = 11,985 PLN) checks out, so the model is consistent. It is the paths beneath it that are missing.

## The One Thing to Do First

Amend ADR-001 in writing to decide the tenant key: one tutor per account, or one account with many tutors (the Team and school model). Do it before W-1 creates any tenant-keyed table.
