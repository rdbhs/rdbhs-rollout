SELECT
    client.client_id,
    client.client_full_name,
    client.first_name,
    client.last_name,
    client.age,
    nullif(concat_ws(', ',
        nullif(trim(client.address1), ''),
        nullif(trim(client.address2), ''),
        nullif(trim(client.city), ''),
        nullif(concat_ws(' ',
            nullif(trim(client.state), ''),
            nullif(nullif(trim(client.postal_code), ''), 'Not Specified')
        ), ''),
        nullif(trim(client.country), '')
    ), '') AS client_address,
    nullif(trim(contact.name), '') AS contact_name,
    nullif(trim(contact.relationship), '') AS relationship,
    coalesce(
        nullif(trim(contact.mobile), ''),
        nullif(trim(contact.home_number), '')
    ) AS phone_number,
    nullif(trim(contact.email_address), '') AS email_address
FROM silver_clients.clients AS client
INNER JOIN bronze.alleva_contacts AS contact
    ON contact.system_lead_id = client.client_id
    AND contact.is_deleted = 0
WHERE
    client.client_status = 'Active'
    AND client.is_deleted IS FALSE
    AND client.is_discharge IS FALSE
