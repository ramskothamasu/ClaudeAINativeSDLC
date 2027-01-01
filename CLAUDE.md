# CLAUDE.md

This file guides Claude Code when working in this repository.

## Project

Claims status self-service: customers see claim status, next step and expected date in the portal.
No application code exists yet. Do not assume a build system, framework or commands.

## Documents

- `intent.md`: the problem, outcome and constraints. Read first.
- `spec.md`: requirements, proposed design, policy conflicts and assumptions to verify.

## Policies

Follow the skills in `.claude/skills/`: `claims-brand`, `claims-security`, `claims-compliance`, `claims-ux`.
They are unapproved drafts. Security and compliance take precedence over brand and UX.

## Working rules

- Work in this order: intent, spec, plan, code with tests.
- Do not resolve a `[CONFIRM]` item or a conflict in section 8 of `spec.md` yourself. Ask.
- Use existing authentication only and add no new PII to the portal session.
- Use only made-up data in code, tests and examples.

## Commands

None yet. Add build, test and lint commands here when the code is set up.
