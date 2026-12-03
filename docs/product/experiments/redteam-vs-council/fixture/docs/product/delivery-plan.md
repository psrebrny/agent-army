# Delivery plan: TutorDesk

Milestones: skeleton → first useful result → payment → launch-ready set.

| ID | Kind | Outcome | Acceptance | Stories | Metric/event | Depends on | Size | Status |
|---|---|---|---|---|---|---|---|---|
| W-1 | slice | the app is deployed with sign-up and a health page | health page 200, CI green | S-1 | — | ADR-001 | M | ready |
| W-2 | slice | a tutor can add students and schedule lessons | S-2, S-3 acceptance | S-2, S-3 | `lesson_held` | W-1 | M | ready |
| W-3 | slice | a student gets a reminder before a lesson | S-4 acceptance | S-4 | `reminder_sent` | W-2 | S | ready |
| W-4 | slice | a tutor can write lesson notes | S-5 acceptance | S-5 | — | W-2 | S | ready |
| W-5 | slice | a tutor sees unpaid students | S-6 acceptance | S-6 | — | W-2 | S | proposed |

Payment milestone: —

Launch set: W-1 to W-5.
