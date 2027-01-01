# Review instructions

## Passes
Run three passes and tag each finding with its pass:
- Bugs: logic errors, broken edge cases, subtle regressions
- Security: injection risks, authentication and authorization gaps, PII in logs
- Compliance: the change matches spec.md, plan.md and the policy skills in
  .claude/skills/

## What Important means here
Reserve Important for findings that would break behavior, leak data
or breach a policy. Style and naming are nits. Tag any other real
problem as Moderate.

## Cap the nits
Report at most five nits per review; summarize the rest as a count.

## Do not report
Generated files under src/gen/ and anything CI already enforces.
