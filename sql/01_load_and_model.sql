-- =====================================================================
-- Motor insurance claims | 01  Load + clean
-- Source: freMTPL2freq / freMTPL2sev (French motor third-party liability,
-- ~678k policies, one year) via OpenML. Engine: DuckDB.
--   duckdb motor.duckdb -c ".read sql/01_load_and_model.sql"
-- =====================================================================
CREATE OR REPLACE TABLE stg_policies AS
SELECT * FROM read_csv('data/raw/freMTPL2freq.csv', header = true, quote = '''');

CREATE OR REPLACE TABLE stg_claims AS
SELECT * FROM read_csv('data/raw/freMTPL2sev.csv', header = true);

-- Standard actuarial clean-up of this dataset:
--   * exposure > 1 year is a data error -> capped at 1
--   * a handful of policies show 5-16 claims in a year -> capped at 4
CREATE OR REPLACE TABLE policies AS
SELECT
    IDpol::BIGINT                       AS policy_id,
    least(ClaimNb, 4)                   AS claim_count,
    least(Exposure, 1.0)                AS exposure_years,
    Area                                AS area,
    VehPower                            AS vehicle_power,
    VehAge                              AS vehicle_age,
    DrivAge                             AS driver_age,
    BonusMalus                          AS bonus_malus,
    VehBrand                            AS vehicle_brand,
    VehGas                              AS fuel,
    Density                             AS population_density,
    Region                              AS region,
    CASE WHEN DrivAge < 21 THEN '1. 18-20' WHEN DrivAge < 26 THEN '2. 21-25' WHEN DrivAge < 31 THEN '3. 26-30'
         WHEN DrivAge < 41 THEN '4. 31-40' WHEN DrivAge < 51 THEN '5. 41-50' WHEN DrivAge < 66 THEN '6. 51-65'
         ELSE '7. 66+' END              AS driver_age_band,
    CASE WHEN VehAge = 0 THEN '1. New' WHEN VehAge <= 3 THEN '2. 1-3 yrs' WHEN VehAge <= 9 THEN '3. 4-9 yrs'
         WHEN VehAge <= 15 THEN '4. 10-15 yrs' ELSE '5. 16+ yrs' END AS vehicle_age_band,
    CASE WHEN BonusMalus <= 50 THEN '1. 50 (max bonus)' WHEN BonusMalus <= 70 THEN '2. 51-70'
         WHEN BonusMalus <= 100 THEN '3. 71-100' ELSE '4. 100+ (malus)' END AS bonus_malus_band
FROM stg_policies;

-- Claim amounts summed to policy level; large claims capped at the 99.5th
-- percentile so a few huge losses don't dominate segment averages.
CREATE OR REPLACE TABLE claims AS
WITH cap AS (SELECT quantile_cont(ClaimAmount, 0.995) AS p995 FROM stg_claims)
SELECT IDpol::BIGINT AS policy_id,
       count(*)                                   AS claims_with_amount,
       sum(ClaimAmount)                           AS claim_amount,
       sum(least(ClaimAmount, cap.p995))          AS claim_amount_capped
FROM stg_claims, cap GROUP BY IDpol;

CREATE OR REPLACE TABLE fact_policy AS
SELECT p.*, coalesce(c.claims_with_amount, 0) AS claims_with_amount,
       coalesce(c.claim_amount, 0) AS claim_amount,
       coalesce(c.claim_amount_capped, 0) AS claim_amount_capped
FROM policies p LEFT JOIN claims c USING (policy_id);

SELECT count(*) AS policies, sum(exposure_years) AS exposure_years,
       sum(claim_count) AS claims, sum(claim_count) / sum(exposure_years) AS frequency
FROM fact_policy;
