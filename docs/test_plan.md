# Test plan and verification record

| Test | Expected acceptance |
|---|---|
| source_row_count | 1,050 fixture rows classified |
| source_row_identity | Every original row ID in order |
| one_disposition_per_row | Only delivered, excluded, quarantined |
| independent_rule_match | R and SQL classifications match |
| delivery_count | Eligible audit count equals delivery count |
| unique_customer_ids | No duplicate delivered IDs |
| no_missing_ids | No blank delivered ID |
| target_region_only | All delivered rows match campaign region |
| approved_schema | Only customer_id, region |
| exact_delivery_match | Entire delivery matches R reference |

Fixture integration test: IL 500 delivered, WI 200 delivered; both quarantine 50 defects, ten of each reason. The test also injects a duplicate into the delivery and verifies that acceptance fails. `tests/verify_sql.py` independently checks SQL results and exact IDs for both campaigns.

## Verification status

SQL fixture tests pass for IL and WI. The repository includes SQL-generated examples. To verify the R integration and negative tests in your environment, run `Rscript tests/test_fixture.R`.

## Additional manual tests to perform

Try an unsupported campaign region, duplicate row_id, existing output directory and missing input file. Expected: nonzero exit and no new delivery publication. Try valid input with zero eligible rows: header-only delivery is permitted. For an approved production workflow, add load tests, access-control verification and stakeholder UAT.
