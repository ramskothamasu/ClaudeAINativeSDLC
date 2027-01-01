# Spec: claims status self-service

Status: draft for engineering review. Source: intent.md (J. Ortiz, claims operations).
Policies applied: claims-brand, claims-security, claims-compliance, claims-ux.

## 1. Read this first

- **The policies are drafts, not approved company policy.** They were written as a starting point. Brand, security, compliance and UX owners must confirm them.
- **The codebase has not been inspected.** Components, endpoints and claims-core behavior below are proposed or assumed (section 9).
- **Four decisions block release:** C1, C2, C3 and C4 in section 8.

## 2. Goal and scope

Signed-in customers see the status, next step and expected date of their own claims in the portal, so that fewer customers phone to ask.

**In scope:** claim status in the existing portal, for the policyholder or claimant already able to sign in.

**Out of scope for the first release:** third-party loss adjuster access, notifications, document upload, claim editing, new authentication.

**Success measure:** status-only calls per 100 open claims. Baseline: measure before launch (handlers currently report roughly a third of call time on status-only queries). Target: to be set by claims operations.

## 3. Requirements

| ID | Requirement | Acceptance criterion | Policy |
| --- | --- | --- | --- |
| R1 | A customer sees a list of their own claims | Only claims linked to the signed-in identity appear | Security |
| R2 | Each claim shows status, next step, expected date and last-updated time together | All four visible without further clicks | UX, compliance |
| R3 | Each claim shows who acts next | "You" or "us"; customer actions are most prominent | UX, brand |
| R4 | Only approved wording is shown | No internal codes or handler free text reach the browser | Brand, security |
| R5 | The expected date is labelled as an estimate | Past or missing dates show the fallback message, never the date or a blank | Compliance, UX |
| R6 | Every request is authorized on the server | Another customer's claim ID returns the same 404 as an unknown ID | Security |
| R7 | Views are auditable | Each view creates an audit record in the audit store | Compliance |
| R8 | Failures are handled | Loading, empty, error, stale and unknown-date states exist; error and delayed states give a contact route | UX |
| R9 | The page is accessible | WCAG 2.2 AA, keyboard and screen reader tested, no color-only meaning | UX |
| R10 | Complaint and contact routes stay visible | Present on list and detail views | Compliance |

## 4. Design

### 4.1 Flow

Browser → portal backend (existing session) → claims-core API

The browser never calls claims-core directly. The portal backend authorizes, maps and filters.

### 4.2 Portal endpoints (proposed)

- `GET /api/claim-status`: the customer's claims.
- `GET /api/claim-status/{opaqueId}`: one claim.

`opaqueId` is a random or keyed identifier that does not reveal the claim reference. The claim reference is returned in the response body only, because claim data must stay out of URLs.

```json
{
  "id": "k3f9…",
  "claimReference": "…",
  "status": "ASSESSING",
  "statusLabel": "We are assessing your claim",
  "nextStep": "We will review the information you sent",
  "actionBy": "INSURER",
  "expectedDate": "2027-01-20",
  "expectedDateState": "ESTIMATED",
  "lastUpdated": "2027-01-01T11:00:00Z",
  "stale": false
}
```

`status` is a portal code, not a claims-core code. `expectedDate` is omitted unless `expectedDateState` is `ESTIMATED`. The other states are `UNKNOWN` and `BEING_UPDATED`.

### 4.3 Status mapping (proposed, needs approval)

Keep this in one versioned configuration owned by claims operations.

| Portal status | Customer wording | Who acts |
| --- | --- | --- |
| RECEIVED | We have your claim | Us |
| INFO_NEEDED | We need something from you | You |
| ASSESSING | We are assessing your claim | Us |
| DECIDED | We have sent you our decision | You (read it) |
| PAYMENT | Your payment is being processed | Us |
| CLOSED | This claim is closed | Nobody |

- Fraud reviews, investigations and undecided coverage map to `ASSESSING`, with no distinguishing field, text or timing hint in the response.
- A decision shows as `DECIDED` only after it has been communicated.
- An unmapped claims-core state shows "Contact us for an update" and raises an alert. It is never passed through.
- `nextStep` comes from approved templates, not from claims-core free text.

### 4.4 Data, caching and resilience

- Allowlist the claims-core fields read and the fields returned.
- Add nothing to the session. Resolve claim ownership server-side from the identity already there.
- No shared caching. Send `Cache-Control: no-store`.
- If claims-core fails, show the error state and contact route. Do not serve old data in the first release. `stale` is true when the source record has not been updated within an agreed period.
- Set timeouts and rate limits with the claims-core team.

### 4.5 Audit and telemetry

- **Audit store (restricted):** internal customer ID, claim reference, time, action. Retention set by compliance.
- **Application logs and analytics:** endpoint, result code, latency, correlation ID. No claim reference, customer ID or claim content.

### 4.6 Screens

- **List:** one card per claim with the R2 and R3 fields.
- **Detail:** the same fields, plus contact and complaint routes.
- Mobile first, using existing portal components and brand styling.

## 5. Security checks

- Cross-customer access test on both endpoints.
- Contract test proving that only allowlisted fields are returned.
- Test proving that sensitive states are indistinguishable from `ASSESSING`.
- Review of logs and analytics for claim data.
- Rate limit test.

## 6. Delivery

1. Discovery: answer section 9.
2. Approve the status mapping and wording.
3. Build the backend adapter, authorization and audit behind a feature flag.
4. Build the screens.
5. Security, privacy, accessibility and content review.
6. Pilot with a small customer group, compare call volumes, then widen.

Rollback: turn off the feature flag.

## 7. Release gate

Release needs sign-off from security, compliance, UX, brand and claims operations, and decisions on C1 to C4.

## 8. Areas of concern and policy conflicts

| ID | Conflict or concern | Proposed handling | What remains unsatisfied | Decider |
| --- | --- | --- | --- | --- |
| C1 | Compliance requires accurate status but forbids disclosing fraud reviews and investigations | Show them as `ASSESSING` | The status is deliberately incomplete, and a long "assessing" may itself prompt calls or suspicion | Compliance |
| C2 | Accurate and current status conflicts with not letting the portal deliver a decline first | Hold at `ASSESSING` until the decision is communicated | The portal lags claims-core, so both rules cannot be fully met | Compliance |
| C3 | Compliance needs a record of who viewed which claim; security keeps claim data out of logs | Separate restricted audit store | Only works if security agrees the audit store is not an application log | Security, compliance |
| C4 | UX wants next step and expected date always shown; sensitive or unpredictable claims may have neither | Neutral next step and "We are updating the date" | Customers do not get a date, which weakens the main outcome | UX, claims operations |
| C5 | "No new PII" while showing new claim information | No new session data; templated text only | Claim status may itself count as personal data | Privacy |
| C6 | Loss adjusters may want access; only existing authentication is allowed | Exclude from first release | Adjusters without accounts cannot be served | Claims operations |
| C7 | Brand wants the same status names everywhere; emails and contact center are outside this build | Share the mapping with both teams | Consistency is not guaranteed at launch | Brand, claims operations |
| C8 | `secure-api-review` requires a gateway JWT on every endpoint; the intent allows existing authentication only and this spec assumes the portal session | Confirm whether the portal already uses a gateway JWT | If it does not, the two rules conflict | Security, portal team |

**Other risks**

- Expected dates may not exist or may be unreliable in claims-core. This is the largest delivery risk.
- Wrong or stale information could increase calls rather than reduce them.
- The existing portal may not link every claimant to the claims they should see.

## 9. Assumptions to verify in the codebase

- [ ] The portal has a server-side layer that can call claims-core.
- [ ] The session identity can be mapped to claim ownership, including joint and third-party claimants.
- [ ] Claims-core exposes state, expected date and last-updated time.
- [ ] Claims-core supports listing claims by customer.
- [ ] A restricted audit store, feature flags and reusable accessible components exist.
- [ ] Current rate limits and availability of claims-core are acceptable.
