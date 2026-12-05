# Business requirements

**Scenario:** A fictional campaign operations team requests a weekly regional customer delivery. The goal is to produce a repeatable delivery with documented acceptance criteria.

| ID | Business / functional requirement | Acceptance criterion |
|---|---|---|
| BR01 | Fulfill a selected region without changing code | One approved state in campaign.csv; IL and WI fixtures work |
| BR02 | Deliver active customers who have opted in | Exactly matching region, ACTIVE status, consent 1 |
| BR03 | Prevent duplicate or missing customer IDs | Keep earliest row_id for each nonblank ID; quarantine subsequent occurrences |
| BR04 | Reject invalid source fields | Quarantine invalid region, status, consent with a reason |
| BR05 | Reconcile the entire source | Input = delivered + excluded + quarantined; one disposition per row |
| BR06 | Minimize delivery fields | Exactly customer_id and region; no other source fields |
| BR07 | Validate independently before publication | Ten R checks pass; otherwise no new delivery directory |
| BR08 | Make fulfillment supportable | Save audit, reason counts, test results and summary; reject reuse of output directory |

Assumptions: allowed regions IL/WI/IN; consent is a simplified synthetic business flag, not a legal determination. If the earliest record is invalid, later duplicates still remain quarantined for manual resolution. Non-eligible valid records are excluded rather than called defects. No actual customer records are needed.

Change request example: Operations requests Wisconsin instead of Illinois. Modify config, retest against expected IDs, confirm 200 delivered / 800 excluded / 50 quarantined, then publish to a fresh directory.
