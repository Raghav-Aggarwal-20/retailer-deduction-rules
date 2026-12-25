# Which retailer deduction rules are out of date?

When a retailer deducts a fee from a payment, the brand has to answer two questions: is the charge right, and is there still time to dispute it? Both depend on the retailer's rules, and those change.

I took 25 rules from [Confido](https://www.confidotech.com/resources)'s public retailer guides and checked each one against the retailer's own document. **9 match, 14 differ or are missing, and 2 have no public source I could find.**

![Dispute windows in the guide and in the retailer's document](charts/dispute_windows.png)

## What I found

| What a brand would get wrong | Rules | Example |
|---|---|---|
| Disputes a correct charge | 6 | UNFI takes its 2% discount on invoices paid within 20 days by check or 25 by ACH. The guide says 10, so a discount taken on day 15 looks like an error. |
| Disputes too late | 5 | CVS closes On Time disputes after 45 days. The guide says 90. On December 24, 2026, half of the guide's window had already closed. |
| Sends it to the wrong place | 2 | CVS takes Appointment Integrity disputes by email. The guide says the Traverse portal. |
| Accepts a wrong charge | 1 | KeHE's $40 product image fee is reported as removed. |

CVS accounts for 9 of the 14. The Kroger rule matches, and so do 4 of the 5 UNFI rules.

## What I would fix first

1. **The five deadlines.** CVS turns off late disputes in its portal, so a missed deadline can't be fixed afterwards. This is a few lines of text in two guides.
2. **The UNFI discount days.** The discount applies to invoices in general, so this one can create false disputes over and over.
3. **The two KeHE fees, after checking them.** They come from a third party. Someone with KeHE portal access can confirm them against the fee schedule.

## Choices I made

- **I grouped mismatches by consequence, not by retailer.** A late dispute loses money. A wrong email address costs a resend. A count by retailer hides that.
- **A missing rule counts as a mismatch when the retailer publishes one.** That covers the KeHE and CVS ASN deadlines and two CVS charge types.
- **Every rule carries its source, version date and page.** 12 of the 14 mismatches come from the retailer's own document and 2 from SPS Commerce. The queries keep those apart.
- **I put no dollar value on the total.** That needs real deduction data, which I don't have.

## What this doesn't show

- I only read public guides. Confido's product may already have the current rules.
- The UNFI document is from December 2024 and the KeHE one from November 2025. KeHE has a July 2026 revision I couldn't open.
- I didn't check every line of every guide. I picked rules about deadlines, amounts, filing channels and payment terms.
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
| `data/sources.csv` | The five documents, with version dates and links |
| `sql/01_load.sql` | Tables and constraints |
| `sql/02_checks.sql` | Five data checks, all expected to return 0 |
| `sql/03_analysis.sql` | Five queries behind the findings |
| `results/` | Saved output from the last run |
