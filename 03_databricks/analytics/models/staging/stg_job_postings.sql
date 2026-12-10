{% set extension_keywords = [
    "No degree mentioned", 
    "Paid time off", 
    "Dental insurance",
    "Health insurance" 
    ]
%}

with source as (
    select *
    from {{ source('jobs', 'raw_job_postings') }}
    where error is not true
),
parsed as (
    select
        *,
        from_json(job_extensions_raw, 'array<string>') as job_extensions
    from source
)
,
cleaned as (
select
    job_id,
    job_title,
    TRIM(company_name) as company_name,
    job_location,
    REGEXP_REPLACE(job_via, '^via ','') as source_platform,
    job_posted_at,
    job_salary,
    job_schedule_type,
    job_work_from_home,
    search_time as searched_at,
    search_date,
    search_term,
    search_location,
    {%for keyword in extension_keywords-%}
    array_contains(
        job_extensions,
        "{{keyword}}") as has_{{keyword|lower|replace(' ','_')}}
    {{-',' if not loop.last}}
    {%endfor%}
from parsed
)

select * from cleaned
