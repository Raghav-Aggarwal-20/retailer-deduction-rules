# Which retailer deduction rules are out of date?

When a retailer deducts a fee from a payment, the brand has to answer two questions: is the charge right, and is there still time to dispute it? Both depend on the retailer's rules, and those change.

I took 25 rules from [Confido](https://www.confidotech.com/resources)'s public retailer guides and looked for each one in the retailers' own documents. **7 match, 15 differ or are missing, and 3 have no public source I could find.** All 10 CVS rules are among the 15.

![Dispute windows in the guide and in the retailer's document](charts/dispute_windows.png)

## What I found

| What a brand would get wrong | Rules | Example |
|---|---|---|
| Disputes a correct charge | 7 | CVS charges $500 for a missed delivery appointment. The guide says $275, so a correct charge looks $225 too high. |
| Disputes too late | 5 | CVS closes On Time disputes after 45 days. The guide says 90. On December 24, 2026, half of the guide's window had already closed. |
| Sends it to the wrong place | 2 | CVS takes Appointment Integrity disputes by email. The guide says the Traverse portal. |
| Accepts a wrong charge | 1 | KeHE's $40 product image fee is reported as removed. |

For UNFI, 4 of 5 rules match. For KeHE, 3 of 7 do.

## What I would fix first

1. **The five deadlines.** CVS turns off late disputes in its portal and KeHE waives them, so a missed deadline can't be fixed afterwards. This is a few lines of text in two guides.
2. **The other CVS rules.** They all come from one current CVS document, so one pass updates the whole guide.
3. **The UNFI discount days and two KeHE fees, after confirming them.** My UNFI source is no longer online and the KeHE fees come from a third party. Someone with portal access can check all three.

## Choices I made

- **I grouped mismatches by consequence, not by retailer.** A late dispute loses money. A wrong email address costs a resend. A count by retailer hides that.
- **A missing rule counts as a mismatch when the retailer publishes one.** That covers the KeHE and CVS ASN deadlines and two CVS charge codes.
- **A match means the amount, the unit and the time limit all agree.** The ASN amounts are the same in both places, but the guide charges two of them per shipment and CVS charges per PO, so that rule differs.
- **Evidence is graded.** 12 of the 15 mismatches come from a retailer document anyone can open. One comes from a UNFI document that is no longer online, and 2 from SPS Commerce. The queries keep those apart.
- **I put no dollar value on the total.** That needs real deduction data, which I don't have.

## What this doesn't show

- 15 of 25 is not an error rate. I picked rules about deadlines, amounts, filing channels and payment terms, not a random sample.
- I only read public guides. Confido's product may already have the current rules.
- The UNFI document is from December 2024 and its link no longer opens, so all five UNFI rows need a fresh check. The KeHE one is from November 2025, and I couldn't open its July 2026 revision.
- I found no public rule for brands on dispute windows at Kroger, Target or Walmart. Kroger publishes a 180-day limit, but in a document for its packaging and raw material suppliers.
- Terms agreed with a single brand can differ from the published ones.

## With real deduction data

I would add start and end dates to each rule and join it to disputes by charge date. That would show how many were filed after the real deadline, how many challenged a correct charge, and what both cost.

## Run it

You need PostgreSQL. The chart also needs Python and matplotlib.

```bash
createdb rules
./run.sh
python3 charts/dispute_windows.py
```

To see which charges are still open on another date:

```bash
psql -d rules -v as_of=2027-01-31 -f sql/03_analysis.sql
```

| Path | Contents |
|---|---|
| `data/rules.csv` | One row per rule: guide, source, page, status, effect |
| `data/sources.csv` | The four documents, with version dates and links |
| `sql/01_load.sql` | Tables and constraints |
| `sql/02_checks.sql` | Five data checks, all expected to return 0 |
| `sql/03_analysis.sql` | Five queries behind the findings |
| `results/` | Saved output from the last run |

## Sources

- [CVS Supply Chain Performance Program Instructions, version 8, October 2026](https://www.cvssuppliers.com/content/dam/enterprise/cvs-suppliers/plan-documents/topics/CVS%20Supply%20Chain%20Performance%20Program%20Instructions.pdf)
- [KeHE Supplier Policies & Procedures, November 2025](https://us-east-1.graphassets.com/AaZQD68KNQ46abk6wQUdWz/cmox8mhkjb3ha07k5xeill5pr)
- UNFI Supplier Policies & Guidelines, December 2024 (no longer online)
- [SPS Commerce, 2025 KeHE documentation updates](https://www.spscommerce.com/community/articles/2025-kehe-supplier-documentation-updates)
- Confido guides: [CVS](https://www.confidotech.com/resources/managing-deductions-and-disputes-for-cvs-pharmacy), [KeHE](https://www.confidotech.com/resources/launching-into-kehe-deductions-and-cash-application), [UNFI cash application](https://www.confidotech.com/resources/a-complete-guide-to-unfi-cash-application-and-deductions), [UNFI disputes](https://www.confidotech.com/resources/unfi-dispute-guide), [Kroger](https://www.confidotech.com/resources/kroger-an-in-depth-guide-to-deductions-and-disputes), [Target](https://www.confidotech.com/resources/target-managing-deductions-and-disputes), [Walmart](https://www.confidotech.com/resources/walmart-deduction-guide)
