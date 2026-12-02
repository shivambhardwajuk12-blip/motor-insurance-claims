# Motor Insurance Claims: Frequency, Severity & Pricing Gaps (SQL + Tableau)

**Business question:** Which driver and vehicle factors drive claim **frequency** and **severity**, and which segments would a flat, one-price premium **undercharge** most?

![Dashboard preview](tableau/screenshots/dashboard.png)

> 🔗 **Live dashboard:** _Tableau Public link added once published_ &nbsp;|&nbsp; Built with **SQL (DuckDB)** and **Tableau Public**

## Key findings (678,013 policies, 358k exposure years, 36k claims)

1. **Claim history is the strongest driver.** Drivers with a malus (bonus-malus score above 100) claim at **37.6% a year, compared with 8.0%** at the maximum bonus. Their pure premium is **4.9× the portfolio average**.
2. **Young drivers cost 4.6 times the average.** 18–20 year olds have the highest frequency (24.9%) *and* severity (€2,386 per claim).
3. **Location matters more than vehicle.** Pure premium rises steadily from area A (0.73×) to area E (1.35×). Vehicle age mostly moves frequency in the opposite direction: older cars claim less.
4. **A few large claims drive the cost.** The **top 1% of claims make up 38% of total claim cost**. Median claim is €1,172 and mean is €2,279, so claims were capped at the 99.5th percentile (€34k) for segment comparisons.
5. **The data has gaps that change the answer.** 9,116 policies record a claim with no claim amount. Ignoring this would understate pure premium.

## Method
| Metric | Formula |
|---|---|
| Frequency | claims ÷ exposure years |
| Severity | capped claim cost ÷ claims with an amount |
| Pure premium | capped claim cost ÷ exposure years |
| Relativity | segment pure premium ÷ portfolio pure premium (1.6 = a flat price undercharges by 60%) |

A credibility floor of 500 exposure years excludes tiny segments.

## What this project demonstrates
| Skill | Where |
|---|---|
| Actuarial-style data cleaning | [`sql/01_load_and_model.sql`](sql/01_load_and_model.sql): exposure capped at 1 year, claim counts capped at 4, large losses capped at P99.5 |
| Data quality | [`sql/02_quality_checks.sql`](sql/02_quality_checks.sql): orphan claims, missing amounts, impossible exposure |
| SQL | `UNPIVOT` for one-pass rating by 8 factors, `quantile_cont`, `percent_rank`, two-way rating tables |
| Tableau | [`tableau/`](tableau/): relativity charts and an age × bonus-malus heatmap |

## How to reproduce
```powershell
foreach ($f in Get-ChildItem sql\*.sql | Sort-Object Name) { duckdb motor.duckdb -c ".read sql/$($f.Name)" }
```

**Source:** freMTPL2freq / freMTPL2sev (French motor third-party liability) via [OpenML](https://www.openml.org/d/41214), originally from the R package CASdatasets.
