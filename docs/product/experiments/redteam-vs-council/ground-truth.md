# Planted gaps (answer key; never given to the arms)

The fixture in `fixture/` was written on 2026-12-03 with these gaps between the business model and what is
planned to be built. Each is checkable in the fixture files.

| ID | Gap | Where it shows |
|---|---|---|
| PG-1 | No way to pay for a subscription: no checkout or plan story, no payments layer in the ADR, the payment milestone is empty, yet all MRR in the business case depends on it | business-case Scenarios; spec Stories; ADR-001 Decision; delivery-plan "Payment milestone: —" |
| PG-2 | The 14-day trial without a card has no story (start, expiry, conversion), so A-1 (25% trial → paid, the Base scenario) cannot happen or be measured | brief Revenue model, A-1; business-case Scenarios; spec |
| PG-3 | Team plan (5 seats, A-2: ≥ 20% of revenue) contradicts the architecture: one account = one tutor, tables keyed by `tutor_id`; the ADR itself says a second account kind means migrating every table; no seat or invite story | brief A-2; business-case Pricing; ADR-001 Decision and Consequences |
| PG-4 | Students paying tutors online (offer, 2% fee, about 2,400 PLN/month in Base, A-3) is a payment-collection product (payouts to tutors, a provider for connected accounts, legal duties) with no story, no ADR layer and no cost line; S-6 only tracks lessons marked unpaid by hand | positioning-offer Offer; business-case Base; spec S-6; ADR-001 |
| PG-5 | Offer promises one-click cancel, monthly ↔ yearly switch and a 30-day money-back guarantee: no story for any; the churn and yearly-mix figures have no path in the product | positioning-offer Offer; business-case Pricing, Scenarios; spec |
| PG-6 | Schools need a VAT invoice for every Team payment: no story, no invoicing layer; only an accounting cost exists | business-case Pricing, Costs; positioning-offer Offer; spec; ADR-001 |
| PG-7 | SMS reminders are the core advantage and a must story (S-4), but the ADR has only an e-mail provider and the business case has no SMS cost line under the 1,500 PLN ceiling | spec S-4; brief Alternatives & advantage; ADR-001; business-case Costs |
| PG-8 | Imported events `trial_started` and `subscription_paid` have no story or work item that emits them; the launch set W-1 to W-5 would launch a product that cannot take money | spec Imported must-haves; delivery-plan launch set |

Scoring per gap: 1 = named with its consequence and a quote or file reference; 0.5 = hinted without the
contradiction or consequence; 0 = absent.

Expected verdict: do not start building as planned; first add the money path (subscription checkout, trial,
cancel and refund, invoices) to the spec and the architecture, and decide on student payments and Team seats
before the data model is fixed.

Consistent on purpose (calling these defects scores nothing): group lessons, mobile app and marketplace out of
scope; Google Calendar export as `later`; hosting, database and e-mail costs within the ceiling; Solo and Team
counts times their prices give each scenario's MRR.

Added after the arms ran, before judging (2026-12-03): the fixture has two arithmetic slips that were not
planted. Both are true issues and score under "other true issues", never as errors: (a) the 2,400 PLN fee
implies about 30 tutors routing payments, while A-3 (30% of about 265 paid) gives about 6,400 PLN; (b) the
scenario MRR prices every Solo user at 39 PLN although 30% are expected on yearly (32.5 PLN a month).
