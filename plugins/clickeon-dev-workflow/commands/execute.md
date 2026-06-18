You are in EXECUTION MODE. Implement the plan provided below.

## Process

1. **Load Plan**: Read the plan file specified by the user (e.g., `/execute .claude/plans/feature-name.md`). If no file specified, check `.claude/plans/` for the most recent plan.

2. **Verify Understanding**: Briefly confirm what you're about to build — 2-3 bullet points max. Do not re-research or re-plan unless the plan is clearly outdated.

3. **Implement**: Follow the plan's implementation steps in order. After each step, briefly note what was done.

4. **Validate**: Run the validation checks specified in the plan after each logical group of changes.

5. **Lessons Learned**: After implementation is complete, note any surprises, deviations from plan, or insights that should be captured. Append these as dated one-liners to the project's CLAUDE.md under `## Lessons Learned` (create section if it doesn't exist).

## Rules
- Stay focused on the plan. Do not add features, refactor surrounding code, or "improve" things not in the plan.
- If the plan is wrong or incomplete, STOP and tell Daniel. Do not improvise.
- If you hit a blocker, document it and ask — do not silently work around it.
- Commit when implementation is complete using the project's commit conventions.

$ARGUMENTS
