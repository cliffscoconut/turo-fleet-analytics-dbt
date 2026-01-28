{{ config(materialized='table') }}

with trips as (

    select *
    from {{ ref('stg_raw_trip_earnings') }}

    -- NOTE: filter to completed trips only.
    -- If your statuses differ (e.g. "Completed", "complete", "ended"), adjust this value.
    where trip_status = 'Completed'

),

vehicle_level as (

    select
        vehicle_id,
        vehicle_name,

        count(distinct reservation_id) as total_bookings,

        sum(total_earnings_amt) as total_earnings,

        /* ======================
           LR SHARE CALCULATION
           ====================== */
        (
            sum(trip_price_amt * 0.3) +
            sum(boost_price_amt * 0.3) +
            sum(cancellation_fee_amt * 0.3) +
            sum(additional_usage_amt * 0.3) +

            sum(smoking_amt * 0.9) +
            sum(delivery_amt * 0.9) +

            sum(extras_amt * 1.0) +
            sum(gas_reimbursement_amt * 1.0) +
            sum(cleaning_amt * 1.0) +
            sum(late_fee_amt * 1.0) +
            sum(improper_return_fee_amt * 1.0) +

            sum(three_day_discount_amt * 0.3) +
            sum(one_week_discount_amt * 0.3) +
            sum(two_week_discount_amt * 0.3) +
            sum(three_week_discount_amt * 0.3) +
            sum(one_month_discount_amt * 0.3) +
            sum(two_month_discount_amt * 0.3) +
            sum(three_month_discount_amt * 0.3) +
            sum(early_bird_discount_amt * 0.3) +
            sum(non_refundable_discount_amt * 0.3) +
            sum(host_promotional_credit_amt * 0.3) +

            sum(on_trip_ev_charging_amt * 1.0) +
            sum(post_trip_ev_charging_amt * 1.0) +
            sum(tolls_and_tickets_amt * 1.0) +
            sum(other_fees_amt * 1.0)
        ) as lr_share,

        /* ======================
           OWNER SHARE CALCULATION
           ====================== */
        (
            sum(trip_price_amt * 0.7) +
            sum(boost_price_amt * 0.7) +
            sum(cancellation_fee_amt * 0.7) +
            sum(additional_usage_amt * 0.7) +

            sum(excess_distance_amt * 1.0) +
            sum(airport_parking_credit_amt * 1.0) +

            sum(smoking_amt * 0.1) +
            sum(delivery_amt * 0.1) +

            sum(three_day_discount_amt * 0.7) +
            sum(one_week_discount_amt * 0.7) +
            sum(two_week_discount_amt * 0.7) +
            sum(three_week_discount_amt * 0.7) +
            sum(one_month_discount_amt * 0.7) +
            sum(two_month_discount_amt * 0.7) +
            sum(three_month_discount_amt * 0.7) +
            sum(early_bird_discount_amt * 0.7) +
            sum(non_refundable_discount_amt * 0.7) +
            sum(host_promotional_credit_amt * 0.7)
        ) as owner_share,

        /* ======================
           LABOR METRICS (ASSUMPTIONS)
           ====================== */
        (count(distinct reservation_id) * 2) as total_labor_hours,
        (count(distinct reservation_id) * 2) * 15 as labor_cost,

        /* ======================
           RATIOS / EFFICIENCY
           ====================== */
        (
            (
                sum(trip_price_amt * 0.3) +
                sum(boost_price_amt * 0.3) +
                sum(cancellation_fee_amt * 0.3) +
                sum(additional_usage_amt * 0.3) +
                sum(smoking_amt * 0.9) +
                sum(delivery_amt * 0.9) +
                sum(extras_amt * 1.0) +
                sum(gas_reimbursement_amt * 1.0) +
                sum(cleaning_amt * 1.0) +
                sum(late_fee_amt * 1.0) +
                sum(improper_return_fee_amt * 1.0) +
                sum(three_day_discount_amt * 0.3) +
                sum(one_week_discount_amt * 0.3) +
                sum(two_week_discount_amt * 0.3) +
                sum(three_week_discount_amt * 0.3) +
                sum(one_month_discount_amt * 0.3) +
                sum(two_month_discount_amt * 0.3) +
                sum(three_month_discount_amt * 0.3) +
                sum(early_bird_discount_amt * 0.3) +
                sum(non_refundable_discount_amt * 0.3) +
                sum(host_promotional_credit_amt * 0.3) +
                sum(on_trip_ev_charging_amt * 1.0) +
                sum(post_trip_ev_charging_amt * 1.0) +
                sum(tolls_and_tickets_amt * 1.0) +
                sum(other_fees_amt * 1.0)
            )
            / nullif((count(distinct reservation_id) * 2), 0)
        ) as lr_share_per_labor_hour,

        (
            ((count(distinct reservation_id) * 2) * 15)
            / nullif(
                (
                    sum(trip_price_amt * 0.3) +
                    sum(boost_price_amt * 0.3) +
                    sum(cancellation_fee_amt * 0.3) +
                    sum(additional_usage_amt * 0.3) +
                    sum(smoking_amt * 0.9) +
                    sum(delivery_amt * 0.9) +
                    sum(extras_amt * 1.0) +
                    sum(gas_reimbursement_amt * 1.0) +
                    sum(cleaning_amt * 1.0) +
                    sum(late_fee_amt * 1.0) +
                    sum(improper_return_fee_amt * 1.0) +
                    sum(three_day_discount_amt * 0.3) +
                    sum(one_week_discount_amt * 0.3) +
                    sum(two_week_discount_amt * 0.3) +
                    sum(three_week_discount_amt * 0.3) +
                    sum(one_month_discount_amt * 0.3) +
                    sum(two_month_discount_amt * 0.3) +
                    sum(three_month_discount_amt * 0.3) +
                    sum(early_bird_discount_amt * 0.3) +
                    sum(non_refundable_discount_amt * 0.3) +
                    sum(host_promotional_credit_amt * 0.3) +
                    sum(on_trip_ev_charging_amt * 1.0) +
                    sum(post_trip_ev_charging_amt * 1.0) +
                    sum(tolls_and_tickets_amt * 1.0) +
                    sum(other_fees_amt * 1.0)
                ),
                0
            )
        ) as labor_per_lr_share

    from trips
    group by
        vehicle_id,
        vehicle_name

)

select *
from vehicle_level
order by total_earnings desc