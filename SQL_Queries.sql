WITH sample_status AS (
    SELECT
        calendar_year,
        cddept AS department_code,
        inseecommuneprinc AS insee_commune_code,
        max(nomcommuneprinc) AS commune_name,
        source_year,
        referenceprel,
        bool_or(
            plvconformitebacterio = 'N'
            OR plvconformitereferencebact = 'N'
        ) AS has_bact_fail,
        bool_or(
            plvconformitechimique = 'N'
            OR plvconformitereferencechim = 'N'
        ) AS has_chem_fail,
        CASE
            WHEN bool_or(
                plvconformitebacterio = 'N'
                OR plvconformitechimique = 'N'
                OR plvconformitereferencebact = 'N'
                OR plvconformitereferencechim = 'N'
            ) THEN TRUE
            WHEN bool_and(
                plvconformitebacterio = 'C'
                AND plvconformitechimique = 'C'
                AND plvconformitereferencebact = 'C'
                AND plvconformitereferencechim = 'C'
            ) THEN FALSE
            ELSE NULL
        END AS is_non_compliant
    FROM fact_water_sample
    WHERE calendar_year IS NOT NULL
    GROUP BY
        calendar_year,
        cddept,
        inseecommuneprinc,
        source_year,
        referenceprel
),
commune_year AS (
    SELECT
        calendar_year,
        department_code,
        insee_commune_code,
        max(commune_name) AS commune_name,
        count(*) FILTER (WHERE is_non_compliant IS NOT NULL) AS assessed_samples,
        count(*) FILTER (WHERE is_non_compliant IS TRUE) AS non_compliant_samples,
        count(*) FILTER (WHERE has_bact_fail IS TRUE) AS bact_failed_samples,
        count(*) FILTER (WHERE has_chem_fail IS TRUE) AS chem_failed_samples,
        bool_or(is_non_compliant) AS failed_year
    FROM sample_status
    GROUP BY
        calendar_year,
        department_code,
        insee_commune_code
),
failed_years AS (
    SELECT
        *,
        calendar_year - row_number() OVER (
            PARTITION BY department_code, insee_commune_code
            ORDER BY calendar_year
        ) AS run_group
    FROM commune_year
    WHERE failed_year IS TRUE
)
SELECT
    department_code,
    insee_commune_code,
    commune_name,
    min(calendar_year) AS first_year,
    max(calendar_year) AS last_year,
    count(*) AS consecutive_failed_years,
    sum(assessed_samples) AS assessed_samples,
    sum(non_compliant_samples) AS non_compliant_samples,
    round(
        100.0 * sum(non_compliant_samples)
        / nullif(sum(assessed_samples), 0),
        2
    ) AS failure_rate_pct,
    CASE
        WHEN sum(bact_failed_samples) > 0 AND sum(chem_failed_samples) > 0
            THEN 'Bacteriological & Chemical'
        WHEN sum(bact_failed_samples) > 0
            THEN 'Bacteriological'
        WHEN sum(chem_failed_samples) > 0
            THEN 'Chemical'
        ELSE 'Unspecified'
    END AS failure_reason,
    sum(bact_failed_samples) AS bact_failed_samples,
    sum(chem_failed_samples) AS chem_failed_samples
FROM failed_years
GROUP BY
    department_code,
    insee_commune_code,
    commune_name,
    run_group
HAVING count(*) >= 3
ORDER BY
    department_code,
    insee_commune_code,
    first_year;