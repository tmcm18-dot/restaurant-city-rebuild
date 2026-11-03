# Phase 2 — Block 30: customer feedback, complaints and resolution

## Purpose

Optional reconstruction capability for feedback during or after a restaurant visit. This does not assert that the original Restaurant City had public reviews, star ratings, complaint tickets or a support inbox.

## Dependencies reviewed

- Block 8: `customer_visits`, `customer_satisfaction_events`, `customer_visit_behavior`.
- Block 3: service and actor event history.
- Block 29: customer service outcomes, service metrics and popularity observations.

The design reuses canonical visits and satisfaction events. It does not duplicate those records or the service/popularity projections.

## New tables

- `customer_feedback_categories`: version-scoped topic taxonomy with evidence status.
- `customer_feedback_submissions`: optional rating/comment, source, locale and moderation status.
- `customer_complaint_cases`: case status, assignment, severity and resolution.
- `customer_complaint_events`: append-only audit trail of case actions and transitions.

## Workflow

1. A canonical customer visit exists.
2. Feedback may be submitted, imported or explicitly derived by a configured simulation workflow.
3. A complaint case may reference a feedback submission or an existing satisfaction complaint event.
4. Assignment, acknowledgement, investigation and resolution are recorded in the event log.
5. The case row stores current status; the event table preserves history.

A satisfaction event with type `complaint` is not automatically a customer-authored review. Its relationship is recorded separately.

## Integrity and privacy

- Rating minimum and maximum are stored per submission; no historic 1–5 scale is assumed.
- Categories, severity, moderation and resolution codes are configurable proposals.
- Idempotency keys prevent duplicate submissions and workflow events.
- Case state changes and event insertion must be transactional.
- Message text is optional and length-limited. Prefer structured categories; define moderation and retention before enabling free text.
- Complaint volume, feedback sentiment, satisfaction, service outcomes and popularity remain distinct metrics.
- No automatic reputation, demand, wallet or progression effect is implied.

## Historical evidence status

No version-specific primary evidence has been established here for public reviews, star ratings, complaint tickets, moderator tools or customer support workflows in Restaurant City. This is a modern reconstruction proposal, not a recovered historical feature. Do not seed historical categories or values without sources.

## Validation status

- [x] Dependency schemas retrieved before design.
- [x] Existing visit and satisfaction records reused.
- [x] Feedback, complaint case and event history separated.
- [x] Provenance and idempotency fields included.
- [ ] Execute migration in PostgreSQL and validate all foreign keys.
- [ ] Test duplicate events, concurrent status changes and transaction rollback.
- [ ] Define privacy, moderation and retention policies.
- [ ] Verify any claimed historical feature against version-specific sources.

## Files

- `database/schema/phase-2-customer-feedback-complaints.sql`
- `docs/architecture/phase-2-customer-feedback-complaints.md`

## Acceptance checklist

- [x] Optional feedback linked to canonical visits.
- [x] Complaint cases can originate from feedback or satisfaction events.
- [x] Current case status and append-only history are separate.
- [x] Rating scales are explicit, not historically assumed.
- [ ] PostgreSQL migration and constraint validation.
- [ ] Runtime workflow, moderation interface and analytics remain unimplemented.
