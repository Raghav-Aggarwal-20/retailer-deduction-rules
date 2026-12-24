# Retailer deduction rules

Retailers and distributors deduct fees from what they pay consumer brands. A brand can dispute a wrong deduction, but only inside a deadline, and each retailer sets its own rules.

I compared 24 rules in [Confido](https://www.confidotech.com/resources)'s public guides with the documents the retailers publish, then queried the differences in PostgreSQL. Checked December 24, 2026.

| Retailer | Rules | Match | Differ or missing | Not checked |
|---|---|---|---|---|
| CVS | 9 | 1 | 8 | 0 |
| KeHE | 7 | 3 | 4 | 0 |
| UNFI | 5 | 4 | 1 | 0 |
| Kroger | 1 | 1 | 0 | 0 |
| Target | 1 | 0 | 0 | 1 |
| Walmart | 1 | 0 | 0 | 1 |
| **All** | **24** | **9** | **13** | **2** |

## What the 13 differences do to a dispute

| Effect | Rules | Example |
|---|---|---|
| A correct charge looks wrong | 6 | UNFI's 2% cash discount applies within 20 days by check and 25 by ACH. The guide says 10. |
| The dispute goes in too late | 4 | CVS allows 45 calendar days for On Time charges. The guide says 90. |
| It goes to the wrong place | 2 | CVS takes Appointment Integrity disputes by email. The guide says the Traverse portal. |
| A wrong charge looks correct | 1 | KeHE's $40 product image fee is reported as removed. |

On December 24, 2026, the guide's 90 days reaches back to On Time charges from September 25. CVS had closed everything sent before November 9.

## Files

- `retailer_rules.csv` has one row per rule: what the guide says, what the source says, the document, the page or section, and the result.
- `queries.sql` loads the CSV and runs four queries: matches by retailer, differences by effect, the oldest CVS charge still open on a chosen date, and the KeHE Extra Performance fee under the old and new limits.

## Run it

```
createdb rules
psql -d rules -f queries.sql
```

## Sources

- [CVS Supply Chain Performance Program Instructions, version 8, October 2026](https://www.cvssuppliers.com/content/dam/enterprise/cvs-suppliers/plan-documents/topics/CVS%20Supply%20Chain%20Performance%20Program%20Instructions.pdf)
- [KeHE Supplier Policies & Procedures, November 2025](https://us-east-1.graphassets.com/AaZQD68KNQ46abk6wQUdWz/cmox8mhkjb3ha07k5xeill5pr)
- [UNFI Supplier Policies & Guidelines, December 2024](https://unfinc.zendesk.com/hc/en-us/article_attachments/36312020410387)
- [SPS Commerce, 2025 KeHE documentation updates](https://www.spscommerce.com/community/articles/2025-kehe-supplier-documentation-updates)
- Kroger claims guide for manufacturing suppliers

## Limits

- This covers public guides only. Confido's product may already have these rules.
- Two KeHE fee rows come from SPS Commerce, because KeHE's fee schedule isn't public.
- KeHE has a July 2026 revision I couldn't open.
- I found no public Target or Walmart document for their dispute windows.
- Terms agreed with a single brand can differ.
