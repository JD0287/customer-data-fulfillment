# Implementation and support runbook

1. Review the fictional request and confirm campaign region, allowed fields and consent rule in requirements.
2. Confirm the input schema and use only the provided synthetic fixture.
3. Install R dependencies, run the fixture test, and record outcomes.
4. Run fulfillment to a new output directory. Review run_summary, test_results and quarantine report before sharing the synthetic delivery.
5. If validation fails, withhold delivery. Compare SQL classification and R reference, inspect row IDs and reason codes, fix the relevant rule or data issue, rerun tests and publish to a fresh directory.
6. For a campaign change, document the request, test the new configuration and reconcile counts. Retain the last successful run for comparison.

| Issue | Action |
|---|---|
| Rscript not found | Install R and ensure Rscript is available in the terminal PATH |
| DBI or RSQLite missing | Install packages in R; rerun |
| Output directory exists | Choose another output path; do not silently overwrite |
| Schema or config invalid | Verify exact headers and region; correct input |
| Acceptance checks fail | Investigate rules, source data and expected outputs; no delivery |
| Invalid or duplicate records | Review quarantine reason codes; resolve upstream rather than bypass rules |

For a production implementation, unresolved issues would be escalated to the request owner and the relevant engineering or privacy team.
