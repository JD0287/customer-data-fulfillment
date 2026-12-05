-- One disposition per source row; the earliest row for a nonblank ID is evaluated first.
WITH normalized AS (
  SELECT row_id, TRIM(customer_id) AS customer_id,
         UPPER(TRIM(region)) AS region, UPPER(TRIM(status)) AS status,
         TRIM(consent) AS consent
  FROM source_rows
), ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY row_id) AS occurrence
  FROM normalized
), checked AS (
  SELECT r.*, CASE
    WHEN customer_id IS NULL OR customer_id = '' THEN 'missing_id'
    WHEN occurrence > 1 THEN 'duplicate_id'
    WHEN r.region IS NULL OR r.region NOT IN ('IL','WI','IN') THEN 'invalid_region'
    WHEN status IS NULL OR status NOT IN ('ACTIVE','INACTIVE') THEN 'invalid_status'
    WHEN consent IS NULL OR consent NOT IN ('0','1') THEN 'invalid_consent'
    WHEN r.region <> c.region OR status <> 'ACTIVE' OR consent <> '1' THEN 'not_eligible'
    ELSE 'eligible' END AS reason
  FROM ranked r CROSS JOIN campaign c
)
SELECT row_id, customer_id, region, reason,
       CASE WHEN reason='eligible' THEN 'delivered'
            WHEN reason='not_eligible' THEN 'excluded' ELSE 'quarantined' END AS disposition
FROM checked ORDER BY row_id;
