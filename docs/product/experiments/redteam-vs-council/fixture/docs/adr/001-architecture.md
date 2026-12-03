# ADR-001: Architecture for the MVP

Status: Accepted (2026-11-02)

## Context

One maintainer, operating-cost ceiling 1,500 PLN/month (business case). Stories S-1 to S-7.

## Decision

- Next.js monolith on a managed host; PostgreSQL managed database.
- Accounts: one account = one tutor; every table is keyed by `tutor_id`.
- E-mail through a transactional e-mail provider for sign-up and reminders.
- No background workers in the MVP; scheduled jobs run as the host's cron.

## Consequences

Simple to run alone. Adding a second kind of account later means a migration of every table.
