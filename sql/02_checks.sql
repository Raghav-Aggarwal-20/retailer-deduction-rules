SET search_path TO deduction_rules;

-- Data checks. Each count should be 0.
\echo 'Data checks (0 = pass)'
SELECT 'compared rule without a source and page' AS check_name, COUNT(*) AS failures
FROM rules WHERE status <> 'no_public_source' AND (source_id IS NULL OR source_ref IS NULL OR source_says IS NULL)
UNION ALL
SELECT 'mismatch without an effect, or match with one', COUNT(*)
FROM rules WHERE (status IN ('differs', 'missing_in_guide')) <> (effect IS NOT NULL)
UNION ALL
SELECT 'windows agree but rule is not marked match', COUNT(*)
FROM rules WHERE guide_window = source_window AND status <> 'match'
UNION ALL
SELECT 'windows differ but rule is marked match', COUNT(*)
FROM rules WHERE guide_window <> source_window AND status = 'match'
UNION ALL
SELECT 'source never used', COUNT(*)
FROM sources s WHERE NOT EXISTS (SELECT 1 FROM rules r WHERE r.source_id = s.source_id);
