# Tests for queries

Read before the plan check when the change adds or alters a query to a server or a database. Queries are guarded by
tests, not by memory. Two things are worth a test; take the level and the tools the repository already has:

- **How many requests.** One use of the changed entry point (a screen, an endpoint, a command, a job) sends a fixed
  number of requests or queries. Examples: a browser test counting network requests, an integration test counting
  database queries.
- **No full read of data that grows.** The query stays cheap when the data is large. Fill the store with a large amount
  of made-up data, look at how the query is executed and fail when it reads everything. Run it with the rights the app
  has, and undo the data afterwards; never against production. Example for SQL: `EXPLAIN` under the app's own role and
  access rules, in a transaction that is rolled back.

Skip the second test for data that stays small, and say so at the plan check. When the repository has no such tests
yet, the plan check proposes them with the first query, as small as the stack allows, and names what the stack cannot
do. Never assert on milliseconds in CI: real times come from production's own statistics.
