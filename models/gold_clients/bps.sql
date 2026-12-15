-- Calendar-day intervals measured from BPS creation.
-- The ICANotes indicator provisionally identifies the July 21, 2025 creation batch.
-- Clinical assignments reflect current source values.
WITH appointments AS (
    SELECT
        system_lead_id,
        start_datetime,
        appointment_id,
        modified_time,
        created_time,
        appointment_topic,
        appointment_status,
        attendance_status,
        "user",
        user_email
    FROM bronze.alleva_appointments
    WHERE
        is_deleted = 0
        AND attendance_status IS DISTINCT FROM 'DELETED'
),

first_completed_appointments AS (
    SELECT
        appointment.system_lead_id,
        appointment.start_datetime,
        appointment.appointment_topic,
        appointment.attendance_status,
        appointment."user" AS appointment_provider
    FROM appointments AS appointment
    INNER JOIN bronze.alleva_leads AS lead
        ON appointment.system_lead_id = lead.system_lead_id
    WHERE
        appointment.appointment_status = 'COMPLETED'
        AND CAST(appointment.start_datetime AS DATE) > lead.bps_created
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY appointment.system_lead_id
        ORDER BY
            appointment.start_datetime NULLS LAST,
            appointment.appointment_id,
            appointment.modified_time DESC NULLS LAST,
            appointment.created_time DESC NULLS LAST,
            appointment.appointment_topic,
            appointment.appointment_status,
            appointment.attendance_status,
            appointment."user",
            appointment.user_email
    ) = 1
),

clinical_team AS (
    SELECT
        system_lead_id,
        STRING_AGG(
            DISTINCT NULLIF(TRIM(case_manager_full_name), ''), ', '
            ORDER BY NULLIF(TRIM(case_manager_full_name), '')
        ) AS case_manager,
        STRING_AGG(
            DISTINCT NULLIF(TRIM(primary_clinicia_full_name), ''), ', '
            ORDER BY NULLIF(TRIM(primary_clinicia_full_name), '')
        ) AS primary_clinician
    FROM bronze.alleva_case_managers_primary_clinicians
    GROUP BY system_lead_id
)
SELECT
    lead.system_lead_id AS lead_id,
    lead.full_name,
    lead.created_date AS lead_created,
    lead.is_client,
    lead.created_date = DATE '2025-07-21' AS imported_from_icanotes,
    lead.admission_date,
    lead.completed_bps = 1 AS bps_completed,
    lead.bps_created,
    CAST(first_appointment.start_datetime AS DATE) AS first_completed_appointment,
    DATE_DIFF('day', lead.bps_created, first_appointment.start_datetime) AS days_to_appointment,
    first_appointment.appointment_topic,
    first_appointment.attendance_status,
    first_appointment.appointment_provider,
    COALESCE(team.case_manager, NULLIF(TRIM(lead.case_manager_name), '')) AS case_manager,
    team.primary_clinician
FROM bronze.alleva_leads AS lead
LEFT JOIN first_completed_appointments AS first_appointment
    ON lead.system_lead_id = first_appointment.system_lead_id
LEFT JOIN clinical_team AS team
    ON lead.system_lead_id = team.system_lead_id
