---
name: claims-security
description: Use when designing, coding or reviewing authentication, authorization, data flows, API calls or logging for claim status.
---

# Security policy: claim status

Status: draft. Confirm with the security team.

## Rules

- Use existing portal authentication only. Add no new login, token link or guest access.
- Add no new PII to the portal session.
- Check on the server, for every request, that the signed-in customer may view that claim.
- Return only the fields the screen needs: status, next step, expected date, last-updated time and a claim reference.
- Map claims-core data through an allowlist. Never pass through free-text handler notes.
- Keep claim data and PII out of URLs, analytics, application logs and error messages.
- Rate limit the status endpoint. [CONFIRM limits]
- Do not cache claim data in shared caches.

## Check before release

- A test proves one customer cannot read another customer's claim.
- A test proves unlisted API fields never reach the browser.
