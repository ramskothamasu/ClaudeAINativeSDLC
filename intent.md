# Intent: claims status self-service

Author: J. Ortiz (claims operations). Status: draft.

## Problem

Customers phone the contact center to ask where their claim is.
Handlers spend roughly a third of call time on status-only queries.

## Proposed outcome

Customers see claim status, next step and expected date in the portal.

## Affected users and systems

Claims handlers, portal team, claims-core API. Customers are the portal users.

## Constraints

- No new PII in the portal session.
- Existing authentication only.

## Policies

Apply these skills when designing, building or reviewing this work:

| Skill | Use it for |
| --- | --- |
| [claims-brand](.claude/skills/claims-brand/SKILL.md) | Customer-facing wording and visual style |
| [claims-security](.claude/skills/claims-security/SKILL.md) | Access, data handling, API and logging |
| [claims-compliance](.claude/skills/claims-compliance/SKILL.md) | Privacy, fair treatment and audit |
| [claims-ux](.claude/skills/claims-ux/SKILL.md) | Screens, states and accessibility |

If two policies conflict, security and compliance take precedence over brand and UX.

## Open questions

- Do third-party loss adjusters need access too?
- Does the claims-core API return status, next step and expected date today?
- Who owns the expected date, and what is shown when it is unknown or missed?
- What target should status-only calls reach, and how will they be measured?
