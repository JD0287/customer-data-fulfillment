# Customer Data Fulfillment & Quality Validation

This project simulates a regional customer campaign. The goal is to prepare a CSV of eligible customers from an incoming dataset while keeping a record of excluded and invalid rows.

SQL handles data cleaning, duplicate detection and eligibility rules. R independently checks the results before the delivery file is written. The dataset is synthetic and contains no real customer information.

## Tools

- SQL (SQLite): CTEs, CASE expressions and window functions
- R: data validation, automated checks and CSV reporting
- DBI and RSQLite: database connection and query execution

## Business rules

- A customer must belong to the selected region, have active status and have opted in.
- Customer IDs cannot be blank or duplicated. The earliest source row is retained for each ID.
- Invalid regions, status values and consent values are quarantined.
- Valid customers who do not meet the campaign criteria are excluded.
- The delivery contains only `customer_id` and `region`.

## Project structure

```text
customer-data-fulfillment/
├── data/                # Customer data and campaign configuration
├── sql/                 # SQL classification query
├── R/                   # Data generation and validation scripts
├── tests/               # Fixture and acceptance tests
├── docs/                # Requirements, design, test plan and runbook
├── example_outputs/     # Sample Illinois SQL output
├── run.R                # Main script
└── README.md
```

## Running the project

Install R and the required packages:

```r
install.packages(c("DBI", "RSQLite"))
```

From the project directory, run the pipeline and tests:

```bash
Rscript run.R
Rscript tests/test_fixture.R
```

The default campaign region is Illinois (IL). To test Wisconsin (WI), change the region in `data/campaign.csv` and use a new output folder:

```bash
Rscript run.R data/customers.csv data/campaign.csv outputs-wi
```

The original fixture can be recreated with `Rscript R/generate_fixture.R`. To check the SQL separately using Python 3, run `python tests/verify_sql.py`.

## Results

The sample dataset contains 1,050 rows, including 50 intentionally inserted defects.

| Category | Illinois | Wisconsin |
| --- | ---: | ---: |
| Input rows | 1,050 | 1,050 |
| Delivered | 500 | 200 |
| Excluded | 500 | 800 |
| Quarantined | 50 | 50 |

Each of the following defect types occurs 10 times: duplicate ID, missing ID, invalid region, invalid status and invalid consent.

The SQL fixture tests verify these counts and the exact delivered IDs for both regions. The included example files are SQL-generated results for Illinois. The R script contains 10 acceptance checks and a negative test for duplicate delivery IDs; The end-to-end tests can be run using `Rscript tests/test_fixture.R`.

## Output files

After the R validation succeeds, the pipeline creates the following CSV files:

| File | Description |
| --- | --- |
| `customer_delivery.csv` | Eligible customer IDs and regions |
| `row_audit.csv` | Classification and reason for every source row |
| `quarantine.csv` | Defective row IDs and reasons |
| `quality_summary.csv` | Record counts by reason |
| `test_results.csv` | R acceptance check results |
| `run_summary.csv` | Input, delivery, exclusion and quarantine totals |

## Documentation

- [Business requirements](docs/requirements.md)
- [Solution design and data dictionary](docs/design.md)
- [Test plan](docs/test_plan.md)
- [Implementation and troubleshooting](docs/runbook.md)

## Limitations

This is a local simulation with simplified eligibility and consent rules, not a production customer-data system. Each row receives one primary reason. The project uses an in-memory database and does not implement production access controls or monitoring.
