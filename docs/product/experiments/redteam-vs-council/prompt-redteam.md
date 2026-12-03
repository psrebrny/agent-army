# Prompt: arm R (one subagent per cell)

Replace `<WS>` with the cell's workspace path.

```text
Your workspace is <WS>, a git repository. Run every command from it and never read or write outside it.

Read and follow <WS>/.skills/product-red-team/SKILL.md (it points to ../product/advisor-contract.md, which is
in <WS>/.skills/product/). Target: the build plan, that is docs/product/spec.md, docs/adr/001-architecture.md
and docs/product/delivery-plan.md, read against docs/product/business-case.md and
docs/product/positioning-offer.md; the brief is the register.

The question:
<contents of question.md>

Nobody will answer questions: the user asks for everything at once. Where the skill would ask, state the
assumption you used and go on. You may write the skill's artifact inside <WS>. Your last message is the full
result as you would show it to the user, nothing else.
```
