You are in PLANNING MODE. Do not write any code in this session.

## Process

1. **Prime**: Read the project's CLAUDE.md, check recent git log (last 20 commits), and scan the codebase structure to understand current state.

2. **Research**: If the task requires understanding specific parts of the codebase, spin up Explore sub-agents to research in parallel. Do NOT load everything into this context — use sub-agents and get summaries back.

3. **Design**: If the task is complex, use the /grill-me approach — interview Daniel about design decisions before committing to a plan.

4. **Produce Plan**: Create a single structured markdown document at `.claude/plans/YYYY-MM-DD-<descriptive-kebab-slug>.md`. **Filename rules (STRICT)**:
   - Format: `YYYY-MM-DD-<slug>.md` (today's date + kebab-case topic slug)
   - Slug must describe the feature/task in 3-7 real words drawn from the actual work
   - **NEVER** use random codenames like `recursive-leaping-truffle`, `abstract-sleeping-frost`, or any `<adjective>-<gerund>-<noun>` pattern
   - **NEVER** use pet names, cute metaphors, or invented codewords
   - Good: `2026-04-12-paperclip-qa-risk-scoring.md`, `2026-04-12-hermes-agent-vps-setup.md`
   - Bad: `recursive-leaping-truffle.md`, `wobbly-puzzling-lobster.md`, `dynamic-jumping-hare.md`

   Plan contents:
   - **Goal**: 1-2 sentence objective
   - **Context**: What was researched, key findings
   - **Design Decisions**: Agreed choices with rationale
   - **Implementation Steps**: Numbered, specific, in execution order
   - **Validation**: How to verify each step worked
   - **Files to Touch**: Explicit list of files that will be created/modified

5. **Confirm**: Present the plan to Daniel for approval before ending session.

## Rules
- This plan document should contain ALL context needed for a fresh session to execute. Assume the executing session has zero prior context.
- Keep the plan under 500 lines. Be specific, not verbose.
- Reference file paths absolutely, not relatively.
- If research reveals the task is smaller than expected, say so — not everything needs a formal plan.
