-- Motor insurance claims | 02  Data quality checks
CREATE OR REPLACE TABLE dq_results AS
SELECT 'Policies with exposure > 1 year (capped)' AS check_name, count(*) AS failures FROM stg_policies WHERE Exposure > 1
UNION ALL SELECT 'Policies with 5+ claims in a year (capped at 4)', count(*) FROM stg_policies WHERE ClaimNb > 4
UNION ALL SELECT 'Duplicate policy IDs', count(*) - count(DISTINCT IDpol) FROM stg_policies
UNION ALL SELECT 'Claim amounts with no matching policy (orphans, excluded)', count(*)
          FROM stg_claims c WHERE NOT EXISTS (SELECT 1 FROM stg_policies p WHERE p.IDpol = c.IDpol)
UNION ALL SELECT 'Policies with claims but no claim amount recorded', count(*)
          FROM fact_policy WHERE claim_count > 0 AND claims_with_amount = 0
UNION ALL SELECT 'Non-positive claim amounts', count(*) FROM stg_claims WHERE ClaimAmount <= 0;

SELECT * FROM dq_results;
