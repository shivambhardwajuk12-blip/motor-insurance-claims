# Building the Tableau Public dashboard (about 2 hours)

Connect Tableau Public to `data/processed/segment_rating.csv`, then add `age_x_bonus.csv`, `underpriced_top10.csv` and `large_loss.csv` as separate data sources.

## Sheets
| Sheet | Build |
|---|---|
| **Relativity by factor** | Filter `factor` (single-value dropdown shown on the dashboard). Rows `segment`, columns `relativity` bars, colour diverging around 1 (blue below, red above). Reference line at 1.0 labelled "Portfolio average". |
| **Frequency vs severity** | Scatter: columns `frequency`, rows `severity`, size `exposure_years`, colour `factor`, label `segment` |
| **Age × bonus-malus heatmap** | (age_x_bonus) Rows `driver_age_band`, columns `bonus_malus_band`, colour `pure_premium` (sequential red), text label `pure_premium` |
| **Top 10 undercharged** | (underpriced_top10) Rows `factor` + `segment`, columns `relativity`, sorted descending |
| **KPI tiles** | (large_loss) Text: `top1pct_share_of_cost` as %, `median_claim`, `mean_claim` |

## Dashboard
- Title: *"Where a flat motor premium loses money: claim history and young drivers cost 4–5× average"*
- Top: KPI tiles. Left: Relativity by factor with the factor dropdown. Right: heatmap. Bottom: Top 10 + scatter.
- Caption: "Source: freMTPL2 (OpenML). 678k policies. Claims capped at P99.5."

## Publish
**File → Save to Tableau Public As…**, copy the link into the README and the portfolio site, and save a screenshot as `tableau/screenshots/dashboard.png`.
