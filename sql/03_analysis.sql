-- =====================================================================
-- Motor insurance claims | 03  Frequency, severity, pure premium by segment
--   frequency    = claims / exposure years
--   severity     = capped claim cost / claims with an amount
--   pure premium = capped claim cost / exposure years  (= frequency x severity)
--   relativity   = segment pure premium / portfolio pure premium
-- A relativity of 1.6 means a flat, one-price premium would undercharge that
-- segment by ~60% - the "under-priced" signal.
-- =====================================================================
CREATE OR REPLACE VIEW v_segment_rating AS
WITH long AS (
    SELECT policy_id, exposure_years, claim_count, claims_with_amount, claim_amount_capped,
           driver_age_band, vehicle_age_band, bonus_malus_band, area, fuel, region,
           'Power ' || vehicle_power AS vehicle_power_band, vehicle_brand
    FROM fact_policy
), u AS (
    UNPIVOT long
    ON driver_age_band, vehicle_age_band, bonus_malus_band, area, fuel, region, vehicle_power_band, vehicle_brand
    INTO NAME factor VALUE segment
), portfolio AS (
    SELECT sum(claim_amount_capped) / sum(exposure_years) AS pp FROM fact_policy
)
SELECT factor, segment,
       count(*)                                           AS policies,
       sum(exposure_years)                                AS exposure_years,
       sum(claim_count)                                   AS claims,
       sum(claim_count) / sum(exposure_years)             AS frequency,
       sum(claim_amount_capped) / nullif(sum(claims_with_amount), 0) AS severity,
       sum(claim_amount_capped) / sum(exposure_years)     AS pure_premium,
       sum(claim_amount_capped) / sum(exposure_years) / (SELECT pp FROM portfolio) AS relativity
FROM u GROUP BY ALL
HAVING sum(exposure_years) >= 500          -- credibility floor
ORDER BY factor, segment;

-- Two-way view: driver age x bonus-malus (where young drivers with malus sit)
CREATE OR REPLACE VIEW v_age_x_bonus AS
SELECT driver_age_band, bonus_malus_band,
       sum(exposure_years) AS exposure_years,
       sum(claim_count) / sum(exposure_years) AS frequency,
       sum(claim_amount_capped) / sum(exposure_years) AS pure_premium
FROM fact_policy GROUP BY ALL HAVING sum(exposure_years) >= 200;

-- Top 10 segments a flat price undercharges most (any single factor)
CREATE OR REPLACE VIEW v_underpriced_top10 AS
SELECT factor, segment, exposure_years, frequency, severity, pure_premium, relativity
FROM v_segment_rating ORDER BY relativity DESC LIMIT 10;

-- Large-loss concentration: share of total cost from the top 1% of claims
CREATE OR REPLACE VIEW v_large_loss AS
WITH r AS (SELECT ClaimAmount, percent_rank() OVER (ORDER BY ClaimAmount DESC) AS pr FROM stg_claims)
SELECT sum(ClaimAmount) FILTER (WHERE pr < 0.01) / sum(ClaimAmount) AS top1pct_share_of_cost,
       quantile_cont(ClaimAmount, 0.5)   AS median_claim,
       avg(ClaimAmount)                  AS mean_claim,
       quantile_cont(ClaimAmount, 0.995) AS cap_p995
FROM r;
