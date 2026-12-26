# Moving a repo from the layout before 0.22.0

Read this only when `docs/product/delivery-plan.md` or `docs/product/journey.md` still holds content. Until
0.22.0 the roadmap and the navigator's state were separate files; now `spec.md` holds the roadmap and
`.agent-army/journey.md` the navigator's state.

1. **Offer it once.** Show what moves where, in a few lines, and wait for a yes. A no is recorded under Settled in
   the navigator's state (the old `docs/product/journey.md` then stays that file), and the old files stay in use as
   they are; do not offer it again. Never move while another change to these files is uncommitted: say so and wait.
2. **The roadmap** (`docs/product/delivery-plan.md` → `spec.md`):
   - the diagram, milestones and later stories → Roadmap; ideas without a place in the order → Someday;
   - `Do not lose` lists and the open questions of later stories → Do not lose, by story;
   - questions about the order and the next step → Open matters; what a story, a work item, an ADR or a design doc
     already says is not copied, and neither is the change log, except a reason an undelivered story depends on;
   - a work items table kept in the repo → `docs/product/work-items.md`, delivered rows →
     `docs/product/archive/work-items.md`. Later items without acceptance become roadmap lines; their `W-n` is
     never used again for something else.
3. **The other sections of `spec.md`:** an Imported must-haves entry goes into the story it belongs to, Open
   questions and Conversation state merge into Open matters. A story with a milestone and no work item becomes
   `planned (M<n>)`.
4. **The navigator's state** (`docs/product/journey.md` → `.agent-army/journey.md`, with `git mv`): keep the skips
   and every settled point, name each stage beside its number, and drop the old states (`done`, `partial`,
   `missing`): the map is judged again from the records.
5. **Links.** `docs/product/delivery-plan.md` stays as one line pointing to the Roadmap in `spec.md`, because ADRs
   and design docs link to it. Fix the paths in the repo's `AGENTS.md` or `CLAUDE.md` and in
   `docs/product/README.md`.
6. **Check.** `S-n`, `W-n` and `M<n>` numbers are unchanged; every story and every open question of the old files
   is found in the new place. Name anything you left out and why.
