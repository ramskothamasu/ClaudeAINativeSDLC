# Plan: claims status self-service

Source: intent.md and spec.md. Status: draft. No application code exists yet.

## Blockers to settle first

- C1 to C4 and C8 in section 8 of spec.md.
- The status list. spec.md proposes six; an earlier plan mentioned four.
- The stack and file layout. The paths below are proposals.
- The assumptions in section 9 of spec.md.

## Files

| Path | Purpose |
| --- | --- |
| `openapi.json` | Contract for both endpoints, with `pii` fields tagged |
| `claims-api/routes/status.py` | Endpoints, ownership check, field allowlist, audit |
| `claims-api/status_map.py` | Approved statuses and wording |
| `claims-api/tests/test_status.py` | API tests |
| `portal/src/claims/StatusPanel.tsx` | List and detail views with all states |
| `Makefile` | Real `run` target |

The portal navigation file and feature flag location are unknown until the portal code is available.

## Order of work

1. Write `openapi.json` and run `scripts/check-endpoints.sh`.
2. Add the status mapping.
3. Add the endpoints behind existing authentication and a feature flag, with ownership checks, audit and rate limiting. Write tests alongside.
4. Replace the `make run` placeholder.
5. Build the panel, including loading, empty, error, stale and unknown-date states.
6. Add it to the portal navigation.
7. Run the verifier, then security, privacy, accessibility and content review.

## Proof

- Every approved status is covered by a test.
- Another customer's claim returns the same 404 as an unknown one.
- Only allowlisted fields are returned.
- Sensitive states are indistinguishable from ordinary assessment.
- Each view creates an audit record; application logs hold no claim data.
- Keyboard and screen reader testing passes.

## Risks

- Claims-core is reported to limit requests to 50 rps. Confirm, then size throttling and any server-side cache.
- spec.md does not allow serving old data, so caching needs agreement first.
- Expected dates may be missing or unreliable.
