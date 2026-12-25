-- Two tables: where a rule comes from, and what it says.
-- Everything lives in its own schema, so a rerun can't touch other tables.
DROP SCHEMA IF EXISTS deduction_rules CASCADE;
CREATE SCHEMA deduction_rules;
SET search_path TO deduction_rules;

CREATE TABLE sources (
  source_id    text PRIMARY KEY,
  publisher    text NOT NULL,
  title        text NOT NULL,
  version_date text NOT NULL,            -- YYYY-MM, or YYYY where no month is given
  source_type  text NOT NULL CHECK (source_type IN ('retailer', 'third_party')),
  url          text NOT NULL,
  link_opens   boolean NOT NULL          -- checked December 24, 2026
);

CREATE TABLE rules (
  retailer      text NOT NULL,
  rule          text NOT NULL,
  rule_type     text NOT NULL CHECK (rule_type IN ('deadline', 'amount', 'channel', 'terms')),
  guide_says    text NOT NULL,
  source_says   text,
  guide_window  interval,                -- dispute windows only
  source_window interval,
  source_id     text REFERENCES sources,
  source_ref    text,                    -- page or section
  status        text NOT NULL CHECK (status IN ('match', 'differs', 'missing_in_guide', 'no_public_source')),
  effect        text CHECK (effect IN ('late_dispute', 'valid_charge_disputed', 'sent_to_wrong_place', 'wrong_charge_accepted')),
  PRIMARY KEY (retailer, rule)
);

\copy sources FROM 'data/sources.csv' CSV HEADER
\copy rules FROM 'data/rules.csv' CSV HEADER
