# Turo Fleet Analytics (dbt + Snowflake)

## Overview

This project uses dbt with Snowflake to transform raw Turo trip earnings data into
analytics-ready staging models and vehicle-level fleet performance marts.
The models include revenue splits, labor assumptions, and efficiency metrics
used for operational and financial analysis.

## What’s in here

### Staging
`stg_raw_trip_earnings`
- Cleans raw column names
- Parses trip timestamps into timestamp/date fields
- Casts `total_earnings` from currency text to a numeric type

### Mart
`mart_vehicle_fleet_breakdown` (materialized as a table)
- Grain: **one row per vehicle_id**
- Filters to **completed trips only**
- Outputs:
  - total_bookings (distinct reservations)
  - total_earnings
  - lr_share and owner_share (computed using item-level split ratios)
  - labor estimates:
    - total_labor_hours = total_bookings * 2
    - labor_cost = total_labor_hours * 15
  - efficiency ratios:
    - lr_share_per_labor_hour
    - labor_per_lr_share

## How to run

### 1) Install deps
```bash
dbt deps
dbt run
dbt test