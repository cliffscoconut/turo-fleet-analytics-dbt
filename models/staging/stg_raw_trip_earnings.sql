with source as (

    select *
    from {{ source('raw', 'RAW_TRIP_EARNINGS_20251116') }}

),

renamed as (

    select
        "RESERVATION_ID" as reservation_id,
        "GUEST" as guest,
        "VEHICLE" as vehicle,
        "VEHICLE_NAME" as vehicle_name,
        "VEHICLE_ID" as vehicle_id,
        "VIN" as vin,

        "TRIP_START" as trip_start_raw,
        try_to_timestamp_ntz("TRIP_START") as trip_start_ts,
        to_date(try_to_timestamp_ntz("TRIP_START")) as trip_start_date,

        "TRIP_END" as trip_end_raw,
        try_to_timestamp_ntz("TRIP_END") as trip_end_ts,
        to_date(try_to_timestamp_ntz("TRIP_END")) as trip_end_date,

        "TRIP_STATUS" as trip_status,

        -- prices / totals (raw + parsed)
        "TRIP_PRICE" as trip_price_raw,
        {{ money_to_decimal('"TRIP_PRICE"') }} as trip_price_amt,

        "BOOST_PRICE" as boost_price_raw,
        {{ money_to_decimal('"BOOST_PRICE"') }} as boost_price_amt,

        "TOTAL_EARNINGS" as total_earnings_raw,
        {{ money_to_decimal('"TOTAL_EARNINGS"') }} as total_earnings_amt,

        -- discounts (raw + parsed)
        "3-day discount" as three_day_discount_raw,
        {{ money_to_decimal('"3-day discount"') }} as three_day_discount_amt,

        "1-week discount" as one_week_discount_raw,
        {{ money_to_decimal('"1-week discount"') }} as one_week_discount_amt,

        "2-week discount" as two_week_discount_raw,
        {{ money_to_decimal('"2-week discount"') }} as two_week_discount_amt,

        "3-week discount" as three_week_discount_raw,
        {{ money_to_decimal('"3-week discount"') }} as three_week_discount_amt,

        "1-month discount" as one_month_discount_raw,
        {{ money_to_decimal('"1-month discount"') }} as one_month_discount_amt,

        "2-month discount" as two_month_discount_raw,
        {{ money_to_decimal('"2-month discount"') }} as two_month_discount_amt,

        "3-month discount" as three_month_discount_raw,
        {{ money_to_decimal('"3-month discount"') }} as three_month_discount_amt,

        "Non-refundable discount" as non_refundable_discount_raw,
        {{ money_to_decimal('"Non-refundable discount"') }} as non_refundable_discount_amt,

        "EARLY_BIRD_DISCOUNT" as early_bird_discount_raw,
        {{ money_to_decimal('"EARLY_BIRD_DISCOUNT"') }} as early_bird_discount_amt,

        -- credits / fees / adjustments (raw + parsed)
        "HOST_PROMOTIONAL_CREDIT" as host_promotional_credit_raw,
        {{ money_to_decimal('"HOST_PROMOTIONAL_CREDIT"') }} as host_promotional_credit_amt,

        "DELIVERY" as delivery_raw,
        {{ money_to_decimal('"DELIVERY"') }} as delivery_amt,

        "EXCESS_DISTANCE" as excess_distance_raw,
        {{ money_to_decimal('"EXCESS_DISTANCE"') }} as excess_distance_amt,

        "EXTRAS" as extras_raw,
        {{ money_to_decimal('"EXTRAS"') }} as extras_amt,

        "CANCELLATION_FEE" as cancellation_fee_raw,
        {{ money_to_decimal('"CANCELLATION_FEE"') }} as cancellation_fee_amt,

        "ADDITIONAL_USAGE" as additional_usage_raw,
        {{ money_to_decimal('"ADDITIONAL_USAGE"') }} as additional_usage_amt,

        "LATE_FEE" as late_fee_raw,
        {{ money_to_decimal('"LATE_FEE"') }} as late_fee_amt,

        "IMPROPER_RETURN_FEE" as improper_return_fee_raw,
        {{ money_to_decimal('"IMPROPER_RETURN_FEE"') }} as improper_return_fee_amt,

        "AIRPORT_OPERATIONS_FEE" as airport_operations_fee_raw,
        {{ money_to_decimal('"AIRPORT_OPERATIONS_FEE"') }} as airport_operations_fee_amt,

        "AIRPORT_PARKING_CREDIT" as airport_parking_credit_raw,
        {{ money_to_decimal('"AIRPORT_PARKING_CREDIT"') }} as airport_parking_credit_amt,

        "Tolls & tickets" as tolls_and_tickets_raw,
        {{ money_to_decimal('"Tolls & tickets"') }} as tolls_and_tickets_amt,

        "On-trip EV charging" as on_trip_ev_charging_raw,
        {{ money_to_decimal('"On-trip EV charging"') }} as on_trip_ev_charging_amt,

        "Post-trip EV charging" as post_trip_ev_charging_raw,
        {{ money_to_decimal('"Post-trip EV charging"') }} as post_trip_ev_charging_amt,

        "SMOKING" as smoking_raw,
        {{ money_to_decimal('"SMOKING"') }} as smoking_amt,

        "CLEANING" as cleaning_raw,
        {{ money_to_decimal('"CLEANING"') }} as cleaning_amt,

        "Fines (paid to host)" as fines_paid_to_host_raw,
        {{ money_to_decimal('"Fines (paid to host)"') }} as fines_paid_to_host_amt,

        "GAS_REIMBURSEMENT" as gas_reimbursement_raw,
        {{ money_to_decimal('"GAS_REIMBURSEMENT"') }} as gas_reimbursement_amt,

        "GAS_FEE" as gas_fee_raw,
        {{ money_to_decimal('"GAS_FEE"') }} as gas_fee_amt,

        "OTHER_FEES" as other_fees_raw,
        {{ money_to_decimal('"OTHER_FEES"') }} as other_fees_amt,

        "SALES_TAX" as sales_tax_raw,
        {{ money_to_decimal('"SALES_TAX"') }} as sales_tax_amt,

        -- trip metrics
        "DISTANCE_TRAVELED" as distance_traveled,
        "TRIP_DAYS" as trip_days

    from source

)

select *
from renamed