# Solution design

## Data dictionary

| Source field | Type / rule |
|---|---|
| row_id | Positive unique integer, source ordering and audit key |
| customer_id | Synthetic string, nonblank after space trimming |
| region | IL, WI or IN, uppercase after trimming |
| status | ACTIVE or INACTIVE, uppercase after trimming |
| consent | String 0 or 1 after trimming |

Campaign config contains one region. Input is CSV, staged in an in-memory SQLite database. No credentials or network access are required.

## Rule precedence

Missing ID > duplicate ID > invalid region > invalid status > invalid consent > not eligible > eligible. Each row gets a single primary reason. Rows with valid fields but wrong campaign region, inactive status or no consent are excluded, not quarantined. This avoids overstating quality defects. Multiple errors are not separately enumerated.

## Implementation choices

- SQL window function ranks customer IDs by source row_id. CASE classifies defects and eligibility. Query produces a complete ordered audit; delivery selects only eligible rows and the two approved fields.
- R reference calculation uses vector operations and duplicated(), not SQL output as its source of truth. The comparison checks full classification plus exact delivered IDs.
- Configuration separates regional requests from query code. The pipeline validates config and rejects malformed source IDs before processing.
- Fresh output directories and staging reduce accidental overwrite or partial publication. Failed acceptance checks block publication. For real deployments, use access controls, encryption, retention policies, managed secrets, monitoring and a transactional delivery mechanism; these are not implemented here.

## Alternatives and trade-offs

Manual spreadsheets are easy to inspect but harder to reproduce. SQL-only processing is simpler but lacks a separately implemented validation path. SQL plus R increases code to maintain but makes independent checks explicit. SQLite keeps the project portable; a governed production database would be more appropriate for large, concurrent workloads. First-row-wins is deterministic but not a substitute for a verified source-of-truth identity policy.
