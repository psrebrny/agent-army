# Spec: TutorDesk MVP

Status: ready for delivery-plan

## MVP goal

Prove that tutors keep using TutorDesk for their weekly schedule and that reminders cut no-shows (F-1, A-1).

## Stories

| ID | Story | Acceptance | Priority | Status |
|---|---|---|---|---|
| S-1 | as a tutor, I can sign up with e-mail and password, so that I have an account | account created, confirmation e-mail within a minute | must | open |
| S-2 | as a tutor, I can add students with name and contact, so that I keep them in one place | student appears in the list | must | open |
| S-3 | as a tutor, I can schedule one-off and weekly lessons, so that my week is planned | lesson shows in the week view | must | open |
| S-4 | as a student, I get an SMS reminder 24 h before a lesson, so that I do not forget | SMS arrives 24 h ± 10 min before | must | open |
| S-5 | as a tutor, I can write notes after a lesson, so that I remember progress | note saved and shown on the next lesson | must | open |
| S-6 | as a tutor, I can see which students have not paid this month, so that I know whom to remind | unpaid list matches lessons marked unpaid | should | open |
| S-7 | as a tutor, I can export my schedule to Google Calendar, so that I see it on my phone | events appear within 5 minutes | later | open |

## Out of scope

Group lessons, mobile app, tutor marketplace (brief).

## Imported must-haves

- Events from metrics.md: `trial_started`, `subscription_paid`, `reminder_sent`, `lesson_held`.
- Privacy: students' phone numbers are stored only for reminders (legal review L-2).

## Open questions

None.
