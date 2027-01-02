# Tests for server queries

Read before the plan check when the change adds or alters a query to a server or a database. Queries are guarded by
tests, not by memory.

- **Number of requests.** A browser test (or the closest level the repository has) counts the requests the changed
  screen or action sends and compares them with a fixed number.
- **Query plan.** A database test fills the table with years of made-up data, runs `EXPLAIN` as an ordinary user with
  the access rules on, and fails on a full scan of a table that grows. It rolls everything back and never runs against
  a production database.
- **No such tests yet.** The plan check proposes them with the first query, as small as the stack allows; what the
  stack cannot do is said there, not skipped silently.
- **No milliseconds in CI.** Never assert on time there; real times come from the production database's own statistics.
