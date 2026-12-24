-- Confido's public deduction guides checked against the retailers' published rules.
-- PostgreSQL. Run from this folder: psql -f queries.sql
DROP TABLE IF EXISTS retailer_rules;
CREATE TABLE retailer_rules (
  retailer text, rule text, guide_says text, source_says text,
  guide_days int, source_days int,
  source_doc text, source_ref text, source_type text, result text,
  PRIMARY KEY (retailer, rule)
);
\copy retailer_rules FROM 'retailer_rules.csv' CSV HEADER

-- 1. Coverage by retailer: how many rules match, differ, or could not be checked
SELECT COALESCE(retailer, 'All') AS retailer,
       COUNT(*) AS rules,
       COUNT(*) FILTER (WHERE result = 'match') AS match,
       COUNT(*) FILTER (WHERE result NOT IN ('match', 'not_checked')) AS differ,
       COUNT(*) FILTER (WHERE result NOT IN ('match', 'not_checked')
                          AND source_type = 'third_party') AS differ_third_party_only,
       COUNT(*) FILTER (WHERE result = 'not_checked') AS not_checked
FROM retailer_rules
GROUP BY ROLLUP (retailer)
ORDER BY GROUPING(retailer), differ DESC, retailer;

-- 2. What each difference does to a dispute decision
SELECT result, COUNT(*) AS rules,
       STRING_AGG(retailer || ': ' || rule, '; ' ORDER BY retailer, rule) AS which
FROM retailer_rules
WHERE result NOT IN ('match', 'not_checked')
GROUP BY result
ORDER BY rules DESC, result;

-- 3. CVS: oldest charge a brand can still dispute on a given day
\set as_of '2026-12-24'
SELECT rule,
       CASE WHEN guide_days IS NULL THEN (DATE :'as_of' - INTERVAL '6 months')::date
            ELSE DATE :'as_of' - guide_days END AS oldest_open_per_guide,
       DATE :'as_of' - source_days AS oldest_open_per_cvs
FROM retailer_rules
WHERE retailer = 'CVS' AND source_days IS NOT NULL
ORDER BY rule;

-- 4. KeHE Extra Performance: where the old and new fee limits part ways
WITH base(billed) AS (VALUES (200), (437.50), (6250), (7500), (8750), (12000)),
fees AS (
  SELECT billed,
         LEAST(billed * 0.08, 500) AS fee_per_guide,
         LEAST(GREATEST(billed * 0.08, 35), 700) AS fee_reported_now
  FROM base
)
SELECT billed, ROUND(fee_per_guide, 2) AS fee_per_guide,
       ROUND(fee_reported_now, 2) AS fee_reported_now,
       ROUND(fee_reported_now - fee_per_guide, 2) AS gap
FROM fees ORDER BY billed;
