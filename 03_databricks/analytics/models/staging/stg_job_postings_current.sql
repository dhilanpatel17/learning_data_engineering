{{ config(materialized= 'ephemeral') }}

SELECT *
from {{ref('stg_job_postings')}}
WHERE 1=1
    and search_date <= CAST('{{ var('as_of', run_started_at) }}' AS DATE)
qualify row_number() over (
    partition by job_id
    order by searched_at desc
) = 1 

