WITH pk_violations AS (
    SELECT 
        'Primary Key Completeness' AS check_name, 
        COUNT(*) AS violation_count
    FROM settlements_reconciled
    WHERE settlement_id IS NULL
),
domain_violations AS (
    SELECT 
        'Physical Domain Boundary' AS check_name, 
        COUNT(*) AS violation_count
    FROM settlements_reconciled
    WHERE package_count < 0
),
hygiene_violations AS (
    SELECT 
        'Ingestion Hygiene' AS check_name, 
        COUNT(*) AS violation_count
    FROM settlements_reconciled
    WHERE tracking_code != TRIM(tracking_code)
)
SELECT 
    check_name, 
    violation_count,
    CASE WHEN violation_count = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM pk_violations
UNION ALL
SELECT 
    check_name, 
    violation_count,
    CASE WHEN violation_count = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM domain_violations
UNION ALL
SELECT 
    check_name, 
    violation_count,
    CASE WHEN violation_count = 0 THEN 'PASS' ELSE 'FAIL' END AS status
FROM hygiene_violations;