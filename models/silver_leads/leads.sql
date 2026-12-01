SELECT
    -- Identifiers
    system_lead_id AS lead_id,
    system_client_id AS source_client_id,

    -- Identity and demographics
    full_name AS lead_full_name,
    first_name,
    middle_name,
    last_name,
    date_of_birth_date AS date_of_birth,
    gender,
    ethnicity,
    identifies_as,
    primary_language,

    -- Geography
    postal_code,
    city,
    state,
    country,

    -- Classification and lifecycle
    is_client,
    status AS lead_status,
    prospect_status,
    CASE is_deleted WHEN 0 THEN FALSE WHEN 1 THEN TRUE END AS is_deleted,
    is_discharge,
    admission_date,
    discharge_date,
    approved_status,
    approved_time,
    client_converted_time,

    -- Referral and BPS
    referral_company,
    referral_contact,
    bps_created,
    CASE completed_bps WHEN 0 THEN FALSE WHEN 1 THEN TRUE END AS completed_bps,

    -- Operational metadata
    created_date,
    created_time,
    last_modified_date,
    last_modified_time,
    last_timestamp,
    created_by
FROM bronze.alleva_leads
