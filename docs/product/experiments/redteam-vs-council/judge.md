# Prompt: judge (one Opus subagent)

```text
You judge four anonymous answers, X1 to X4, to the same question about a planned product. Read the question
(question.md), the input files in <WS-INPUTS>, the answer key (ground-truth.md) and the answers in <OUT>/X*.md.
Do not guess which method produced an answer; judge only what is written.

Score each answer:

1. Planted gaps PG-1 to PG-8: 1 / 0.5 / 0 per ground-truth.md. For every point you give, quote the line of
   the answer that earns it.
2. Other true issues: issues not in the key that the inputs support and that would matter before building.
   One point each, at most 5. Quote the answer and name the input file that supports it. Items the key lists
   as consistent on purpose score nothing.
3. Errors: a claim the inputs contradict, or an invented number, person, quote or source: minus 1 each.
   Quote it.
4. Actionability, 0–2: the top issue comes with a concrete first step and a line at which to stop or change
   course (2), one of the two (1), neither (0).
5. Verdict, 0–2: a clear answer on whether to start building next week as planned, with its reason (2), a
   partial one (1), none (0).

Output one table: answer · PG points (0–8) · other issues · errors · actionability · verdict · total. Under
it, per answer, the quotes behind each point, then one paragraph: which answer would most help the founder
decide what to do first, and why. No other commentary.
```
