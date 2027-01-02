# Closing review of a milestone

Read when the last item of a milestone is `delivered` and `docs/product/milestone-review.md` has no complete section
for it. It comes before the release the milestone unblocks and before anything of the next milestone. For milestones
delivered before this record existed, review only the latest one.

1. **One go covers all three reviews.** Before it, settle with the user what they need: how to start the production
   build locally with test data, and the paths and the go-ahead `references/ux-review.md` asks for (its rules 3–5).
2. **Run each in a fresh context** (a subagent where the tool has them, otherwise one after another, labelled `not
   independent`). Each gets its file and the facts it needs, never your opinion of the product:
   - UX, when the product has a user interface: `references/ux-review.md`, on the paths of the milestone's stories;
   - performance: `../deliver/roles/perf-auditor.md` in its whole-app mode, with the repository's own measuring
     command when it has one and the numbers of the last milestone; without a user interface, its normal mode on the
     milestone's change;
   - security: `../deliver/roles/security-auditor.md` on the change since the commit the milestone started from.

   A missing role file means `/deliver` is not installed: say so, and that review stays open.
3. **One short list.** Merge the findings into one list, worst first, with your recommendation, and let the user pick.
   Each picked one becomes a `fix` work item with its place on the roadmap; write down why the others were left.
4. **Record** one section per milestone in `docs/product/milestone-review.md`: date; per review `done`, `skipped
   (reason)` or `open (what is missing)`; the performance numbers with their conditions, so the next review can compare;
   each finding with its `W-n` or the reason it was left. UX findings stay in `ux-review.md`, linked from here.

A milestone is closed when none of the three is `open`. Until then the map shows its closing review as the next step
(under 7 build) and the milestone as not closed. The user may skip a review with a reason; you warn, never block.
