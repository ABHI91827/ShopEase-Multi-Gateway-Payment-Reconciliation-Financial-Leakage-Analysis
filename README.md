# ShopEase — Multi-Gateway Payment Reconciliation & Financial Leakage Analysis

**Portfolio project | FinTech / Payment Operations | SQL Server 2022 · Power BI**  
**Company:** ShopEase (fictional Indian e-commerce company)  
**Analysis period:** 1 July–30 September 2026  
**Currency:** Indian Rupees (INR, ₹)  
**Data type:** Business-realistic dataset

## 1. Executive summary

ShopEase accepts customer payments through multiple payment gateways. The finance team needs to confirm that successful customer payments are reflected in gateway settlement records and ultimately credited to the company’s bank account. It also needs to verify gateway fees, investigate settlement adjustments and reconcile refunds.

This project examines the payment lifecycle from order to payment, gateway settlement, bank movement and refund. The goal is to identify missing or duplicate records, timing differences, fee variances and unsupported adjustments, while separating confirmed findings from unresolved exceptions.

The analysis found several reconciliation issues requiring operational investigation:

- 937 successful payments had no corresponding settlement line in the settlement matching check.
- 937 settlement records were dated after 30 September 2026, outside the stated dataset analysis period.
- 656 settlement lines showed fee variances against the fee-validation logic.
- 281 settlement records contained the adjustment reason **“Manual adjustment - no supporting reference”**.
- 375 payment records had duplicate settlement lines.
- 12 duplicate bank-credit scenarios were identified in the bank-credit investigation.
- A refund-reference validation issue was found: the validation-only scenario file listed 375 refund discrepancy cases, but only 27 of those payment IDs appeared in the `Refunds` table.

These findings are not automatically equivalent to confirmed financial loss. Some may represent timing, reference, data-design or operational-control issues and require source-document confirmation.

## 2. Business problem

ShopEase is a fictional Indian e-commerce company using multiple payment gateways, represented in the dataset by Razorpay, Cashfree and PayU.

The payment operations process should follow this sequence:

1. A customer places an order.
2. ShopEase records one or more payment attempts.
3. A successful payment is captured by a gateway.
4. The gateway groups eligible transactions into settlement batches.
5. The gateway deducts applicable processing fees, tax on fees and documented adjustments.
6. The gateway transfers the net settlement amount to ShopEase’s bank.
7. Refunds, where applicable, are processed and should be traceable to the corresponding bank debit.

The finance team needs to answer:

**Did ShopEase receive the correct amount for successful payments, and can every difference between payment, settlement and bank credit be explained?**

### Project objectives

- Match successful payment transactions to gateway settlement lines.
- Identify successful payments with no settlement record.
- Detect duplicate settlement lines.
- Compare settlement records with bank statement movements, including split credits.
- Validate processing fees against the applicable gateway fee schedule.
- Investigate unsupported settlement adjustments.
- Reconcile successful refunds with their bank debit references.
- Quantify exceptions and classify them before describing any amount as financial leakage.
- Recommend practical reconciliation controls.

## 3. Dataset overview

The project uses eight related CSV tables. The latest recorded table counts are:

| Table | Rows | Purpose |
|---|---:|---|
| `Orders` | 200,000 | Customer orders, order dates, amounts and order status |
| `Payment_Transactions` | 207,000 | Payment attempts and gateway responses |
| `Gateway_Master` | 3 | Gateway reference information |
| `Gateway_Fee_Schedule` | 15 | Contractual fee rates and tax rules by gateway/payment method/effective period |
| `Settlement_Batches` | 552 | Gateway settlement batch summaries |
| `Gateway_Settlements` | 186,746 | Transaction-level settlement lines |
| `Bank_Statements` | 10,004 | Bank credits, debits and other bank movements |
| `Refunds` | 11,348 | Refund requests, statuses and processing references |
| **Total** | **615,668** | **Eight source tables** |

The dataset covers July–September 2026. Some settlement records extend into October; these were retained as a date-boundary exception for investigation rather than silently removed.

### Relational model — conceptual

- One order can have more than one payment attempt, for example when a customer retries a failed payment.
- A payment attempt belongs to an order and is associated with a gateway.
- Successful payments are candidates for settlement; failed attempts should not normally create settlement lines.
- A settlement batch can contain many transaction-level settlement lines.
- One settlement batch may be credited through more than one bank statement entry, so bank credits must be aggregated before comparing with the batch amount.
- A payment may have multiple partial refunds.
- Gateway fee calculations depend on the applicable fee schedule and effective date.

Use the actual SQL Server schema as the source of truth for exact key columns and relationships.

## 4. Tools and workflow

| Tool | Project role |
|---|---|
| SQL Server 2022 | CSV import, relational checks, payment-to-settlement matching, fee validation, bank reconciliation and exception analysis |
| Power BI | Reconciliation reporting and dashboard presentation |

The completed SQL investigation is the source of the reported findings in this document.

### Workflow

1. Define the business process and reconciliation rules.
2. Prepare the eight related source tables.
3. Run the dataset quality checks and retain the separate scenario-reference file for test validation.
4. Import the source tables into SQL Server 2022.
5. Validate row counts, keys, relationships, dates and business rules.
6. Reconcile successful payments to settlement lines.
7. Validate settlement fees and adjustments.
8. Aggregate bank statement credits at batch level and compare with gateway settlement totals.
9. Investigate refund status and bank debit references.
10. Summarise exceptions, quantify known amounts where supported, and document unresolved questions.

## 5. Data preparation and cleaning

### Confirmed preparation and handling

- Prepared eight separate source tables for the payment operations workflow.
- Preserved the relationship between orders, payment attempts, gateways, settlements, bank movements and refunds.
- Imported the source data into SQL Server 2022 for relational analysis.
- Retained records outside the July–September analysis window where they were relevant to settlement timing and date-boundary checks.
- Used the separate `Scenario_Validation_Only.csv` file as a validation reference only; it must not be imported into SQL Server or Power BI and must not be used as an analytical input for dashboard findings.
- Preserved exception records for investigation instead of automatically deleting them.

### Cleaning and transformation evidence

The project record confirms dataset generation, pre-import quality validation and SQL-based validation/investigation. It does not provide a complete column-by-column before-and-after cleaning log. Therefore, this README does not claim that missing values were imputed, duplicates were deleted, outliers were capped, or every date/text field was standardised.

Where a transformation is added or repeated, record:
- source table and column;
- issue identified;
- number of rows affected;
- transformation or rule applied;
- reason for the change;
- before-and-after row/value counts.

### Important date-boundary observations

- The fee schedule ended on 30 September 2026.
- 58 successful payment attempts were dated 1 October 2026 and therefore fell outside the available fee schedule period.
- 937 settlement records were dated after 30 September 2026.
- These are date-coverage and timing exceptions. They should be assessed against the intended reporting cut-off and settlement lag before being classified as invalid records.

## 6. Data validation

The dataset-generation specification included 14 pre-import data-quality checks, reported as passed (14/14). The intended checks covered primary-key uniqueness, foreign-key integrity, required fields, positive payment amounts, settlement arithmetic, fee-schedule consistency, refund limits, bank debit/credit signs, documented duplicates and date sequencing.

The SQL investigation then performed additional relational and business-rule checks.

### Main SQL validation results

| Validation area | Recorded result | Interpretation |
|---|---:|---|
| `Payment_Transactions` rows | 207,000 | Imported payment attempts |
| `Gateway_Settlements` rows | 186,746 | Transaction-level settlement records |
| Orphan order references in payment transactions | 0 | No unmatched order references in this check |
| Orphan payment references in settlement records | 0 | No unmatched payment references in this check |
| Settlement lines with fee variances | 656 | Require fee schedule and transaction-level review |
| Unsupported manual adjustment records | 281 | Reason recorded as “Manual adjustment - no supporting reference” |
| Payment records with duplicate settlement lines | 375 | Duplicate settlement movement risk; investigate before summing |
| Successful payments with no settlement line | 937 | Potential pending, missing or out-of-scope settlement |
| Settlement records dated after 30 September | 937 | Outside the stated analysis-period end date |
| Successful payments dated 1 October, beyond fee schedule end | 58 | Fee rule cannot be validated from the supplied schedule without an approved extension or other source |

### Settlement arithmetic and adjustment-sign investigation

The initial settlement validation formula was:

`Expected Net Settlement = Gross Amount - Processing Fee - GST on Fee + Adjustment`

The check used a ₹0.01 tolerance to allow for small decimal precision differences:

`ABS(Recorded Net Settlement - Expected Net Settlement) <= 0.01`

Of 186,746 settlement records:
- 186,465 matched the initial formula.
- 281 did not match.

Investigation showed that all 281 exception rows used the adjustment reason **“Manual adjustment - no supporting reference”**. For these rows, the observed calculation convention was:

`Net Settlement = Gross Amount - Processing Fee - GST on Fee - Adjustment`

This indicates that the original validation assumed one adjustment sign convention for every row, while these manual deduction records used the opposite sign in the stored amount. The formula change explains the arithmetic mismatch; it does **not** make the unsupported adjustment legitimate. The missing supporting reference still requires finance/gateway documentation.

### Fee schedule validation

- 656 settlement lines showed fee variances.
- The fee schedule covered dates only through 30 September 2026.
- 58 successful payment attempts occurred on 1 October 2026, so their expected fees could not be confirmed using the supplied schedule alone.
- Fee variance should be calculated using the applicable gateway, payment method, effective date, fee rate and GST rule. A variance is an investigation item, not automatically a confirmed loss.

### Refund validation exception

The separate `Scenario_Validation_Only.csv` file identified 375 refund discrepancy scenarios. However, only 27 of those payment IDs were present in the `Refunds` table. This is a mismatch between the validation reference and the source refund records. It should be treated as a dataset/reference-integrity issue requiring reconciliation of the scenario-generation logic, not as proof that 375 real refunds were unpaid.

The `Refunds` table contained:
- Successful: 9,414
- Pending: 1,072
- Failed: 862

Pending and failed refunds should not be counted as completed refunds. The 1,934 records without a processed date corresponded to pending and failed statuses in the validation reviewed.

### Bank statement interpretation

`Settlement_Batch_ID` was missing on 9,389 of 10,004 bank statement rows. A missing batch reference does not by itself prove a missing bank credit: bank statements can include split credits, unrelated operating credits, charges or entries that require reference/amount/date matching. Do not force-match such entries to a gateway batch without supporting evidence.

## 7. Reconciliation methodology

### A. Orders to payment transactions

- Confirm that payment attempts reference valid orders.
- Allow multiple attempts for an order where a customer retries payment.
- Distinguish successful, failed and pending attempts.
- Do not treat a failed attempt as captured cash or as eligible settlement.

### B. Successful payments to gateway settlements

- Match using payment identifiers and gateway context.
- Identify successful payments without settlement lines.
- Aggregate settlement lines by payment before deciding whether a payment is missing or duplicated.
- Check settlement dates and expected settlement lag before classifying a payment as overdue.

### C. Settlement batches to bank credits

- Compare at batch level, not by assuming one bank row equals one settlement batch.
- Aggregate split bank credits linked to the same batch.
- Separate credit entries from debit entries and unrelated bank movements.
- Investigate duplicate bank credits and short credits individually.
- Keep unreferenced bank credits in an unmatched/review category until supported by date, amount and reference evidence.

### D. Gateway fee verification

For each eligible settlement line:
1. Identify gateway and payment method.
2. Select the fee schedule effective on the transaction date.
3. Calculate expected processing fee.
4. Calculate GST on the processing fee according to the applicable schedule/rule.
5. Compare expected and recorded fee amounts using a small tolerance.
6. Investigate exceptions and retain the contractual evidence.

### E. Refund reconciliation

- Count only successful refunds as completed refund movements.
- Keep pending and failed refunds separate.
- Match successful refunds to payment IDs and gateway refund references.
- Check corresponding bank debit references where available.
- Investigate missing or inconsistent references rather than assuming every unmatched refund is unpaid.

## 8. Key findings and interpretation

### Settlement and payment matching

- 937 successful payments had no matching settlement line in the check performed.
- 937 settlement records were dated after 30 September 2026.
- 375 payment records had duplicate settlement lines.

These counts describe separate checks and should not be added together as a single loss total. Some exceptions may overlap, relate to settlement timing, or be affected by the reporting cut-off.

### Fees and adjustments

- 656 settlement lines showed fee variances.
- 281 records contained manual adjustments without supporting references.
- The 281 arithmetic mismatches were explained by a different adjustment sign convention, but the supporting documentation for the adjustments remained absent.

### Refunds

- The refund validation reference file listed 375 discrepancy cases.
- Only 27 corresponding payment IDs were found in the `Refunds` table.
- The mismatch limits the reliability of using the scenario file as a direct refund exception count. Reconcile the reference file and refund source data before publishing a final refund leakage amount.

### Bank statement references

- 9,389 bank statement rows had no `Settlement_Batch_ID`.
- Missing batch IDs require additional matching evidence; they are not automatically errors or missing credits.
- Split credits and unrelated operating entries must be classified before comparing bank totals with settlement batches.

## 9. Business recommendations

1. **Automate daily payment-to-settlement matching.** Flag successful captures that remain unmatched beyond the agreed settlement window.
2. **Reconcile at batch level.** Aggregate all bank credits for a batch before comparing with the gateway settlement amount so split credits are handled correctly.
3. **Create duplicate controls.** Flag repeated payment-to-settlement references and duplicate bank credits before aggregating amounts.
4. **Enforce adjustment documentation.** Require adjustment reason, supporting reference, approver and audit trail; do not accept free-text manual adjustments without evidence.
5. **Validate fees against an effective-dated rate card.** Maintain fee schedules covering the full transaction period and all relevant payment methods.
6. **Add date-boundary controls.** Define the reporting cut-off and settlement grace period; distinguish late settlements from genuinely missing settlements.
7. **Reconcile refunds with bank debits.** Use unique refund references and investigate reference mismatches between refund source data and bank records.
8. **Maintain exception ownership and ageing.** Assign each unresolved item to Finance or Payment Operations with status, value, owner and next action.

## 10. Limitations and assumptions

- ShopEase and all records are fictional and do not represent actual gateway or bank performance.
- The analysis period is 1 July–30 September 2026, but some records extend into October and require cut-off/settlement-lag treatment.
- The fee schedule ends on 30 September; 1 October payment attempts cannot be validated against that schedule without additional approved rate data.
- The 281 manual adjustment records lack supporting references. Correcting the sign convention resolves the arithmetic comparison but does not validate the business legitimacy of those adjustments.
- The 375 refund discrepancy scenarios in the validation-only file do not reconcile to the `Refunds` table: only 27 payment IDs overlap. A final refund exception amount should not be asserted until this is resolved.
- Missing `Settlement_Batch_ID` values in bank statements do not prove missing bank credits; split credits and non-gateway entries need separate treatment.
- No amount is labelled confirmed financial loss unless supported by source records and finance/gateway evidence.
- The dataset includes designed scenarios intended to test analytical controls. The separate validation-only reference must not be used as a dashboard input or presented as independent discovery evidence.

## 11. Repository contents and reproducibility

Suggested files to include when available:

- `data/` — the eight source CSV files (subject to file-size and sharing constraints)
- `sql/` — table creation, validation, payment matching, settlement reconciliation, fee validation and refund queries
- `powerbi/` — the final `.pbix` report, if completed
- `documentation/` — project documentation and data dictionary
- `validation/` — pre-import validation report and scenario-reference documentation

Do not include `Scenario_Validation_Only.csv` in the analytical model or dashboard. If retained in a repository for testing, keep it clearly separated from source data and explain its validation-only purpose.

## 12. Project conclusion

The ShopEase project demonstrates a practical payment-operations reconciliation workflow across orders, payment attempts, gateway settlements, bank statements, fees, adjustments and refunds. The strongest analytical lesson is that a mismatch is a starting point for investigation—not proof of financial loss. Correct reconciliation requires matching at the right grain, applying effective-dated fee rules, handling split credits, checking adjustment sign conventions and preserving unresolved exceptions for finance review.
