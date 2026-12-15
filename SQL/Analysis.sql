USE ShopEase_Reconciliation;

-- Gateway Fee & Financial Leakage --
SELECT
    Gateway_ID,
    COUNT(*) AS Settlement_Records,
    SUM(Gross_Amount_INR) AS Total_Gross_Amount,
    SUM(Processing_Fee_INR) AS Total_Processing_Fee,
    SUM(GST_On_Fee_INR) AS Total_GST,
    SUM(Processing_Fee_INR + GST_On_Fee_INR)
        AS Total_Fee_And_GST
FROM Gateway_Settlements
GROUP BY Gateway_ID
ORDER BY Gateway_ID;


-- compare actual fees with contractual fees --

SELECT TOP 20
    P.Payment_ID,
    P.Gateway_ID,
    P.Payment_Method,
    P.Payment_Date,
    P.Payment_Amount_INR,
    S.Processing_Fee_INR AS Actual_Processing_Fee,
    F.Fee_Rate AS Contractual_Fee_Rate,
    P.Payment_Amount_INR * F.Fee_Rate
        AS Expected_Processing_Fee
FROM Payment_Transactions P
INNER JOIN Gateway_Settlements S
    ON P.Payment_ID = S.Payment_ID
INNER JOIN Gateway_Fee_Schedule F
    ON P.Gateway_ID = F.Gateway_ID
   AND P.Payment_Method = F.Payment_Method
   AND P.Payment_Date >= F.Effective_From
   AND P.Payment_Date <= F.Effective_To
WHERE P.Payment_Status = 'Successful'
ORDER BY P.Payment_Date;


WITH Fee_Comparison AS
(
    SELECT
        P.Payment_ID,
        P.Gateway_ID,
        P.Payment_Method,
        S.Processing_Fee_INR AS Actual_Fee,
        ROUND(
            P.Payment_Amount_INR * F.Fee_Rate,
            2
        ) AS Expected_Fee
    FROM Payment_Transactions P
    INNER JOIN Gateway_Settlements S
        ON P.Payment_ID = S.Payment_ID
    INNER JOIN Gateway_Fee_Schedule F
        ON P.Gateway_ID = F.Gateway_ID
       AND P.Payment_Method = F.Payment_Method
       AND P.Payment_Date >= F.Effective_From
       AND P.Payment_Date <= F.Effective_To
    WHERE P.Payment_Status = 'Successful'
)
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN ABS(Actual_Fee - Expected_Fee) <= 0.01
        THEN 1 ELSE 0
    END) AS Correct_Fee_Records,
    SUM(CASE
        WHEN Actual_Fee > Expected_Fee + 0.01
        THEN 1 ELSE 0
    END) AS Excess_Fee_Records,
    SUM(CASE
        WHEN Actual_Fee < Expected_Fee - 0.01
        THEN 1 ELSE 0
    END) AS Lower_Fee_Records,
    SUM(CASE
        WHEN Actual_Fee > Expected_Fee + 0.01
        THEN Actual_Fee - Expected_Fee
        ELSE 0
    END) AS Total_Excess_Fee
FROM Fee_Comparison;



-- identify which gateway has the excess fees --

WITH Fee_Comparison AS
(
    SELECT
        P.Payment_ID,
        P.Gateway_ID,
        S.Processing_Fee_INR AS Actual_Fee,
        ROUND(
            P.Payment_Amount_INR * F.Fee_Rate,
            2
        ) AS Expected_Fee
    FROM Payment_Transactions P
    INNER JOIN Gateway_Settlements S
        ON P.Payment_ID = S.Payment_ID
    INNER JOIN Gateway_Fee_Schedule F
        ON P.Gateway_ID = F.Gateway_ID
       AND P.Payment_Method = F.Payment_Method
       AND P.Payment_Date >= F.Effective_From
       AND P.Payment_Date <= F.Effective_To
    WHERE P.Payment_Status = 'Successful'
)
SELECT
    Gateway_ID,
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN Actual_Fee > Expected_Fee + 0.01
        THEN 1 ELSE 0
    END) AS Excess_Fee_Records,
    SUM(CASE
        WHEN Actual_Fee > Expected_Fee + 0.01
        THEN Actual_Fee - Expected_Fee
        ELSE 0
    END) AS Excess_Fee_Amount
FROM Fee_Comparison
GROUP BY Gateway_ID
ORDER BY Excess_Fee_Amount DESC;




-- Analysis 4: Refund Reconciliation --

SELECT
    COUNT(*) AS Successful_Refund_Records,
    SUM(Refund_Amount_INR) AS Total_Successful_Refund_Amount,
    SUM(CASE
        WHEN Bank_Debit_Reference IS NOT NULL
             AND Bank_Debit_Reference <> 'MISSING-BANK-DEBIT'
        THEN 1 ELSE 0
    END) AS Refunds_With_Bank_Reference,
    SUM(CASE
        WHEN Bank_Debit_Reference = 'MISSING-BANK-DEBIT'
        THEN 1 ELSE 0
    END) AS Refunds_With_Missing_Bank_Reference
FROM Refunds
WHERE Refund_Status = 'Successful';


-- calculate the refund amount associated with those 375 missing references.--

SELECT
    COUNT(*) AS Missing_Bank_Debit_Records,
    SUM(Refund_Amount_INR) AS Missing_Bank_Debit_Amount,
    AVG(Refund_Amount_INR) AS Average_Refund_Amount,
    MIN(Refund_Processed_Date) AS First_Refund_Date,
    MAX(Refund_Processed_Date) AS Last_Refund_Date
FROM Refunds
WHERE Refund_Status = 'Successful'
  AND Bank_Debit_Reference = 'MISSING-BANK-DEBIT';


-- Match refunds against actual bank debits --


SELECT TOP 10
    Bank_Entry_ID,
    Bank_Date,
    Entry_Type,
    Signed_Amount_INR,
    Bank_Reference,
    Description
FROM Bank_Statements
WHERE Entry_Type = 'Debit'
ORDER BY Bank_Date;


SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Bank_Statements'
ORDER BY ORDINAL_POSITION;


--- Identify refund-related bank debits ---

SELECT
    Description,
    COUNT(*) AS Debit_Records,
    SUM(ABS(Signed_Amount_INR)) AS Total_Debit_Amount
FROM Bank_Statements
WHERE Entry_Type = 'Debit'
GROUP BY Description
ORDER BY Debit_Records DESC;


-- Check the 375 missing-reference refunds --

SELECT
    COUNT(*) AS Total_Refund_Debits,
    SUM(ABS(Signed_Amount_INR)) AS Total_Refund_Debit_Amount,
    COUNT(DISTINCT Bank_Reference) AS Unique_Bank_References,
    MIN(Bank_Date) AS First_Bank_Debit_Date,
    MAX(Bank_Date) AS Last_Bank_Debit_Date
FROM Bank_Statements
WHERE Entry_Type = 'Debit'
  AND Description = 'Customer refund debit';


-- Match refunds with bank debits --

SELECT
    Refund_Amount_INR,
    COUNT(*) AS Refund_Count
FROM Refunds
WHERE Refund_Status = 'Successful'
  AND Bank_Debit_Reference = 'MISSING-BANK-DEBIT'
GROUP BY Refund_Amount_INR
HAVING COUNT(*) > 1
ORDER BY Refund_Count DESC;


-- Match the 375 refunds to bank debits --

SELECT
    COUNT(*) AS Possible_Matches,
    SUM(R.Refund_Amount_INR) AS Matched_Refund_Amount
FROM Refunds R
INNER JOIN Bank_Statements B
    ON R.Refund_Amount_INR = ABS(B.Signed_Amount_INR)
   AND B.Entry_Type = 'Debit'
   AND B.Description = 'Customer refund debit'
WHERE R.Refund_Status = 'Successful'
  AND R.Bank_Debit_Reference = 'MISSING-BANK-DEBIT'
  AND B.Bank_Date BETWEEN R.Refund_Processed_Date
                      AND DATEADD(DAY, 3, R.Refund_Processed_Date);



SELECT
    COUNT(*) AS Possible_Matches,
    SUM(R.Refund_Amount_INR) AS Matched_Refund_Amount
FROM Refunds R
INNER JOIN Bank_Statements B
    ON R.Refund_Amount_INR = ABS(B.Signed_Amount_INR)
   AND B.Entry_Type = 'Debit'
   AND B.Description = 'Customer refund debit'
   AND B.Bank_Date BETWEEN
       DATEADD(DAY, -7, R.Refund_Processed_Date)
       AND DATEADD(DAY, 7, R.Refund_Processed_Date)
WHERE R.Refund_Status = 'Successful'
  AND R.Bank_Debit_Reference = 'MISSING-BANK-DEBIT';



SELECT
    R.Payment_ID,
    R.Refund_Amount_INR,
    R.Refund_Processed_Date,
    B.Bank_Entry_ID,
    B.Bank_Date,
    B.Signed_Amount_INR,
    B.Bank_Reference
FROM Refunds R
INNER JOIN Bank_Statements B
    ON R.Refund_Amount_INR = ABS(B.Signed_Amount_INR)
   AND B.Entry_Type = 'Debit'
   AND B.Description = 'Customer refund debit'
   AND B.Bank_Date BETWEEN
       DATEADD(DAY, -7, R.Refund_Processed_Date)
       AND DATEADD(DAY, 7, R.Refund_Processed_Date)
WHERE R.Refund_Status = 'Successful'
  AND R.Bank_Debit_Reference = 'MISSING-BANK-DEBIT';



  SELECT *
FROM Refunds
WHERE Payment_ID IN
(
    'PAY0062353',
    'PAY0038044'
);




-- Analysis 5 — Financial Impact & Root Cause --

-- Payment settlement exposure --

WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Payment_Amount_INR,
        P.Payment_Date,
        P.Gateway_ID
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM Payment_Transactions OP
          INNER JOIN Gateway_Settlements OS
              ON OP.Payment_ID = OS.Payment_ID
          WHERE OP.Order_ID = P.Order_ID
            AND OP.Payment_ID <> P.Payment_ID
            AND OP.Payment_Status = 'Successful'
      )
)
SELECT
    COUNT(*) AS Missing_Settlement_Payments,
    SUM(M.Payment_Amount_INR) AS Total_Payment_Amount,
    MIN(M.Payment_Date) AS First_Payment_Date,
    MAX(M.Payment_Date) AS Last_Payment_Date
FROM Missing_Settlements M
WHERE NOT EXISTS
(
    SELECT 1
    FROM Gateway_Settlements S
    WHERE S.Payment_ID = M.Payment_ID
);




WITH Missing_Settlements AS
(
    SELECT P.Payment_ID
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM Payment_Transactions OP
          INNER JOIN Gateway_Settlements OS
              ON OP.Payment_ID = OS.Payment_ID
          WHERE OP.Order_ID = P.Order_ID
            AND OP.Payment_ID <> P.Payment_ID
            AND OP.Payment_Status = 'Successful'
      )
)
SELECT
    COUNT(DISTINCT M.Payment_ID) AS Payments_Settled_After_Sep30,
    SUM(S.Net_Settlement_INR) AS Later_Settlement_Amount
FROM Missing_Settlements M
INNER JOIN Gateway_Settlements S
    ON M.Payment_ID = S.Payment_ID
WHERE S.Settlement_Date >= '2026-10-01';




-- Break down the discrepancy by gateway --

WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Gateway_ID,
        P.Payment_Amount_INR
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM Payment_Transactions OP
          INNER JOIN Gateway_Settlements OS
              ON OP.Payment_ID = OS.Payment_ID
          WHERE OP.Order_ID = P.Order_ID
            AND OP.Payment_ID <> P.Payment_ID
            AND OP.Payment_Status = 'Successful'
      )
)
SELECT
    Gateway_ID,
    COUNT(*) AS Missing_Settlement_Count,
    SUM(Payment_Amount_INR) AS Unresolved_Amount,
    AVG(Payment_Amount_INR) AS Average_Payment_Amount
FROM Missing_Settlements
GROUP BY Gateway_ID
ORDER BY Unresolved_Amount DESC;



WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Gateway_ID,
        P.Payment_Date,
        P.Payment_Amount_INR
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
      AND NOT EXISTS
      (
          SELECT 1
          FROM Payment_Transactions OP
          INNER JOIN Gateway_Settlements OS
              ON OP.Payment_ID = OS.Payment_ID
          WHERE OP.Order_ID = P.Order_ID
            AND OP.Payment_ID <> P.Payment_ID
            AND OP.Payment_Status = 'Successful'
      )
)
SELECT
    Gateway_ID,
    YEAR(Payment_Date) AS Payment_Year,
    MONTH(Payment_Date) AS Payment_Month,
    COUNT(*) AS Missing_Settlement_Count,
    SUM(Payment_Amount_INR) AS Unresolved_Amount
FROM Missing_Settlements
GROUP BY
    Gateway_ID,
    YEAR(Payment_Date),
    MONTH(Payment_Date)
ORDER BY
    Gateway_ID,
    Payment_Year,
    Payment_Month;


-- Compare missing settlement rate by gateway --


WITH Payment_Status AS
(
    SELECT
        P.Payment_ID,
        P.Gateway_ID,
        P.Order_ID,
        P.Payment_Amount_INR,
        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM Gateway_Settlements S
                WHERE S.Payment_ID = P.Payment_ID
            )
            THEN 0

            WHEN EXISTS
            (
                SELECT 1
                FROM Payment_Transactions OP
                INNER JOIN Gateway_Settlements OS
                    ON OP.Payment_ID = OS.Payment_ID
                WHERE OP.Order_ID = P.Order_ID
                  AND OP.Payment_ID <> P.Payment_ID
                  AND OP.Payment_Status = 'Successful'
            )
            THEN 0

            ELSE 1
        END AS Is_Missing_Settlement
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
),
Gateway_Summary AS
(
    SELECT
        Gateway_ID,
        COUNT(*) AS Total_Successful_Payments,
        SUM(Is_Missing_Settlement) AS Missing_Settlements
    FROM Payment_Status
    GROUP BY Gateway_ID
)
SELECT
    Gateway_ID,
    Total_Successful_Payments,
    Missing_Settlements,
    CAST(
        Missing_Settlements * 100.0 /
        Total_Successful_Payments
        AS DECIMAL(10,2)
    ) AS Missing_Settlement_Rate
FROM Gateway_Summary
ORDER BY Missing_Settlement_Rate DESC;


-- Investigate unsupported adjustments --

SELECT
    Adjustment_Reason,
    COUNT(*) AS Adjustment_Records,
    SUM(Adjustment_INR) AS Total_Adjustment_Amount
FROM Gateway_Settlements
WHERE Adjustment_Reason = 'Manual adjustment - no supporting reference'
GROUP BY Adjustment_Reason;

-- Identify which gateway has these adjustments --

SELECT
    Gateway_ID,
    COUNT(*) AS Adjustment_Records,
    SUM(Adjustment_INR) AS Total_Adjustment_Amount
FROM Gateway_Settlements
WHERE Adjustment_Reason = 'Manual adjustment - no supporting reference'
GROUP BY Gateway_ID
ORDER BY Total_Adjustment_Amount DESC;


-- Final investigation of excess gateway fees --

SELECT
    Gateway_ID,
    COUNT(*) AS Excess_Fee_Records,
    SUM(Actual_Processing_Fee - Expected_Processing_Fee)
        AS Total_Excess_Fee
FROM
(
    SELECT
        S.Gateway_ID,
        S.Processing_Fee_INR AS Actual_Processing_Fee,
        ROUND(
            P.Payment_Amount_INR * F.Fee_Rate / 100,
            2
        ) AS Expected_Processing_Fee
    FROM Gateway_Settlements S
    INNER JOIN Payment_Transactions P
        ON S.Payment_ID = P.Payment_ID
    INNER JOIN Gateway_Fee_Schedule F
        ON P.Gateway_ID = F.Gateway_ID
       AND P.Payment_Method = F.Payment_Method
       AND P.Payment_Date >= F.Effective_From
       AND P.Payment_Date < DATEADD(DAY, 1, F.Effective_To)
) Fee_Comparison
WHERE Actual_Processing_Fee > Expected_Processing_Fee
GROUP BY Gateway_ID
ORDER BY Total_Excess_Fee DESC;




SELECT TOP 20
    P.Payment_ID,
    P.Gateway_ID,
    P.Payment_Amount_INR,
    F.Fee_Rate,
    S.Processing_Fee_INR AS Actual_Processing_Fee,
    ROUND(
        P.Payment_Amount_INR * F.Fee_Rate / 100,
        2
    ) AS Expected_Processing_Fee
FROM Gateway_Settlements S
INNER JOIN Payment_Transactions P
    ON S.Payment_ID = P.Payment_ID
INNER JOIN Gateway_Fee_Schedule F
    ON P.Gateway_ID = F.Gateway_ID
   AND P.Payment_Method = F.Payment_Method
   AND P.Payment_Date >= F.Effective_From
   AND P.Payment_Date < DATEADD(DAY, 1, F.Effective_To);


   SELECT *
FROM Gateway_Fee_Schedule
ORDER BY Gateway_ID, Payment_Method;


SELECT
    P.Payment_ID,
    P.Payment_Amount_INR,
    P.Payment_Method,
    S.Gross_Amount_INR,
    S.Processing_Fee_INR,
    S.GST_On_Fee_INR,
    F.Fee_Rate,
    ROUND(
        S.Gross_Amount_INR * F.Fee_Rate,
        2
    ) AS Expected_Fee
FROM Payment_Transactions P
INNER JOIN Gateway_Settlements S
    ON P.Payment_ID = S.Payment_ID
INNER JOIN Gateway_Fee_Schedule F
    ON P.Gateway_ID = F.Gateway_ID
   AND P.Payment_Method = F.Payment_Method
   AND P.Payment_Date >= F.Effective_From
   AND P.Payment_Date < DATEADD(DAY, 1, F.Effective_To)
WHERE P.Payment_ID = 'PAY0037376';




WITH Fee_Comparison AS
(
    SELECT
        P.Payment_Method,
        S.Processing_Fee_INR AS Actual_Fee,
        ROUND(S.Gross_Amount_INR * F.Fee_Rate, 2) AS Expected_Fee
    FROM Payment_Transactions P
    INNER JOIN Gateway_Settlements S
        ON P.Payment_ID = S.Payment_ID
    INNER JOIN Gateway_Fee_Schedule F
        ON P.Gateway_ID = F.Gateway_ID
       AND P.Payment_Method = F.Payment_Method
       AND P.Payment_Date >= F.Effective_From
       AND P.Payment_Date < DATEADD(DAY, 1, F.Effective_To)
)
SELECT
    Payment_Method,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Actual_Fee > Expected_Fee
             THEN 1 ELSE 0 END) AS Excess_Fee_Records,
    SUM(CASE WHEN Actual_Fee > Expected_Fee
             THEN Actual_Fee - Expected_Fee
             ELSE 0 END) AS Total_Excess_Fee
FROM Fee_Comparison
GROUP BY Payment_Method
ORDER BY Total_Excess_Fee DESC;



-- Final refund financial impact--

SELECT
    Gateway_ID,
    COUNT(*) AS Missing_Refund_Records,
    SUM(Refund_Amount_INR) AS Unreconciled_Refund_Amount
FROM Refunds
WHERE Refund_Status = 'Successful'
  AND Bank_Debit_Reference = 'MISSING-BANK-DEBIT'
GROUP BY Gateway_ID
ORDER BY Unreconciled_Refund_Amount DESC;



---------------------------------------------------------
SELECT
    COUNT(*) AS Total_Payment_Attempts,

    SUM(CASE
        WHEN Payment_Status = 'Successful'
        THEN 1 ELSE 0
    END) AS Successful_Payments,

    SUM(CASE
        WHEN Payment_Status = 'Failed'
        THEN 1 ELSE 0
    END) AS Failed_Payments,

    SUM(CASE
        WHEN Payment_Status = 'Pending'
        THEN 1 ELSE 0
    END) AS Pending_Payments,

    SUM(CASE
        WHEN Payment_Status = 'Successful'
        THEN Captured_Amount_INR
        ELSE 0
    END) AS Successful_Payment_Value_INR

FROM Payment_Transactions
WHERE Payment_Date >= '2026-07-01'
  AND Payment_Date < '2026-10-01';



  SELECT
    COUNT(*) AS Total_Settlement_Records,

    SUM(Net_Settlement_INR) AS Total_Gateway_Settlement_INR,

    SUM(Gross_Amount_INR) AS Total_Gross_Amount_INR,

    SUM(Processing_Fee_INR) AS Total_Processing_Fee_INR,

    SUM(GST_On_Fee_INR) AS Total_GST_INR,

    SUM(Adjustment_INR) AS Total_Adjustment_INR

FROM Gateway_Settlements
WHERE Settlement_Date >= '2026-07-01'
  AND Settlement_Date < '2026-10-01';




  SELECT
    COUNT(*) AS Total_Batches,

    SUM(Transaction_Count) AS Total_Transactions,

    SUM(Gross_Amount_INR) AS Total_Gross_Amount_INR,

    SUM(Processing_Fee_INR) AS Total_Processing_Fee_INR,

    SUM(GST_On_Fee_INR) AS Total_GST_INR,

    SUM(Adjustment_INR) AS Total_Adjustment_INR,

    SUM(Net_Settlement_INR) AS Expected_Settlement_Value_INR

FROM Settlement_Batches
WHERE Batch_Date >= '2026-07-01'
  AND Batch_Date < '2026-10-01';






  SELECT
    COUNT(*) AS Total_Credit_Entries,
    SUM(Signed_Amount_INR) AS Total_Bank_Credit_INR
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Bank_Date >= '2026-07-01'
  AND Bank_Date < '2026-10-01';



  SELECT
    COUNT(*) AS Total_Batches,
    SUM(Net_Settlement_INR) AS Expected_Settlement_INR
FROM Settlement_Batches
WHERE Batch_Date >= '2026-07-02'
  AND Batch_Date < '2026-10-09';




  SELECT
    COUNT(*) AS Total_Credit_Entries,
    SUM(Signed_Amount_INR) AS Total_Bank_Credit_INR
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Bank_Date >= '2026-07-02'
  AND Bank_Date < '2026-10-09';



  SELECT
    COUNT(*) AS Total_Settlement_Records,
    SUM(Net_Settlement_INR) AS Actual_Gateway_Settlement_INR
FROM Gateway_Settlements
WHERE Settlement_Date >= '2026-07-02'
  AND Settlement_Date < '2026-10-09';




 WITH BankCreditClassification AS
(
    SELECT
        bs.Bank_Entry_ID,
        bs.Settlement_Batch_ID,
        bs.Signed_Amount_INR,

        CASE
            WHEN NULLIF(
                LTRIM(RTRIM(bs.Settlement_Batch_ID)), ''
            ) IS NULL
                THEN 'Missing Batch ID'

            WHEN EXISTS
            (
                SELECT 1
                FROM Settlement_Batches sb
                WHERE sb.Settlement_Batch_ID =
                      bs.Settlement_Batch_ID
            )
                THEN 'Matched Batch ID'

            ELSE 'Batch ID Not Found'
        END AS Reconciliation_Status

    FROM Bank_Statements bs
    WHERE bs.Entry_Type = 'Credit'
      AND bs.Bank_Date >= '2026-07-02'
      AND bs.Bank_Date < '2026-10-09'
)

SELECT
    Reconciliation_Status,
    COUNT(*) AS Credit_Entries,
    SUM(Signed_Amount_INR) AS Total_Credit_INR
FROM BankCreditClassification
GROUP BY Reconciliation_Status
ORDER BY Reconciliation_Status;






WITH BankBatchSummary AS
(
    SELECT
        Settlement_Batch_ID,
        COUNT(*) AS Bank_Credit_Entries,
        SUM(Signed_Amount_INR) AS Bank_Credit_INR
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Bank_Date >= '2026-07-02'
      AND Bank_Date < '2026-10-09'
      AND NULLIF(
          LTRIM(RTRIM(Settlement_Batch_ID)), ''
      ) IS NOT NULL
    GROUP BY Settlement_Batch_ID
)
SELECT
    sb.Settlement_Batch_ID,
    sb.Net_Settlement_INR AS Expected_Batch_Amount_INR,
    COALESCE(b.Bank_Credit_INR, 0) AS Actual_Bank_Credit_INR,
    COALESCE(b.Bank_Credit_Entries, 0) AS Bank_Credit_Entries,
    COALESCE(b.Bank_Credit_INR, 0)
        - sb.Net_Settlement_INR AS Difference_INR
FROM Settlement_Batches sb
LEFT JOIN BankBatchSummary b
    ON sb.Settlement_Batch_ID = b.Settlement_Batch_ID
WHERE sb.Batch_Date >= '2026-07-02'
  AND sb.Batch_Date < '2026-10-09'
ORDER BY ABS(
    COALESCE(b.Bank_Credit_INR, 0)
        - sb.Net_Settlement_INR
) DESC;