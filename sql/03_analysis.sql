SET search_path TO deduction_rules;

-- Change the date with: psql -v as_of=2027-01-31 ...
\if :{?as_of}
\else
  \set as_of 2026-12-24
\endif

\echo '1. How much of the guides still matches, by retailer'
SELECT COALESCE(retailer, 'All') AS retailer,
       COUNT(*) AS rules,
       COUNT(*) FILTER (WHERE status = 'match') AS match,
       COUNT(*) FILTER (WHERE status = 'differs') AS differs,
       COUNT(*) FILTER (WHERE status = 'missing_in_guide') AS missing,
       COUNT(*) FILTER (WHERE status = 'no_public_source') AS not_checked
FROM rules
GROUP BY ROLLUP (retailer)
ORDER BY GROUPING(retailer), COUNT(*) DESC, retailer;

\echo '2. What each mismatch does to a dispute, and how good the evidence is'
SELECT r.effect,
       COUNT(*) AS rules,
       COUNT(*) FILTER (WHERE s.source_type = 'retailer' AND s.link_opens) AS from_retailer,
       COUNT(*) FILTER (WHERE s.source_type = 'retailer' AND NOT s.link_opens) AS retailer_link_dead,
       COUNT(*) FILTER (WHERE s.source_type = 'third_party') AS from_third_party
FROM rules r
JOIN sources s USING (source_id)
WHERE r.effect IS NOT NULL
GROUP BY r.effect
ORDER BY rules DESC, r.effect;

\echo '3. Oldest charge still open to dispute on' :as_of
SELECT retailer, rule,
       (DATE :'as_of' - guide_window)::date  AS open_from_guide,
       (DATE :'as_of' - source_window)::date AS open_from_source,
       (DATE :'as_of' - source_window)::date - (DATE :'as_of' - guide_window)::date AS days_already_closed
FROM rules
WHERE source_window IS NOT NULL
ORDER BY days_already_closed DESC NULLS LAST, retailer, rule;

\echo '4. UNFI 2% discount: is it valid for the day the invoice was paid?'
WITH terms(method, max_day) AS (VALUES ('credit card', 10), ('check', 20), ('ACH', 25)),
paid(day) AS (VALUES (8), (15), (22), (30))
SELECT paid.day AS paid_on_day, terms.method,
       paid.day <= 10            AS valid_per_guide,
       paid.day <= terms.max_day AS valid_per_unfi
FROM paid CROSS JOIN terms
WHERE (paid.day <= 10) IS DISTINCT FROM (paid.day <= terms.max_day)
ORDER BY paid.day, terms.max_day;

\echo '5. KeHE Extra Performance fee: guide limits and reported limits'
WITH promo(billed) AS (VALUES (200), (2000), (6250), (7500), (8750), (12000)),
fee AS (
  SELECT billed,
         LEAST(billed * 0.08, 500)               AS per_guide,
         LEAST(GREATEST(billed * 0.08, 35), 700) AS reported_now
  FROM promo
)
SELECT billed, ROUND(per_guide, 2) AS per_guide, ROUND(reported_now, 2) AS reported_now,
       ROUND(reported_now - per_guide, 2) AS looks_like_overcharge
FROM fee ORDER BY billed;
