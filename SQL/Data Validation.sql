

USE ShopEase_Reconciliation;

SELECT
    COUNT(*) AS Total_Settlement_Records,

    SUM(CASE
        WHEN ABS(
            Net_Settlement_INR -
            (Gross_Amount_INR
             - Processing_Fee_INR
             - GST_On_Fee_INR
             + Adjustment_INR)
        ) > 0.01
        THEN 1 ELSE 0
    END) AS Incorrect_Net_Settlements,

    SUM(CASE
        WHEN ABS(
            Net_Settlement_INR -
            (Gross_Amount_INR
             - Processing_Fee_INR
             - GST_On_Fee_INR
             + Adjustment_INR)
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Correct_Net_Settlements

FROM Gateway_Settlements;

-- investigation of 281 incorrect records ---

SELECT TOP 20
    Settlement_ID,
    Gross_Amount_INR,
    Processing_Fee_INR,
    GST_On_Fee_INR,
    Adjustment_INR,
    Adjustment_Reason,
    Net_Settlement_INR,

    (
        Gross_Amount_INR
        - Processing_Fee_INR
        - GST_On_Fee_INR
        + Adjustment_INR
    ) AS Calculated_Net_Amount,

    (
        Net_Settlement_INR -
        (
            Gross_Amount_INR
            - Processing_Fee_INR
            - GST_On_Fee_INR
            + Adjustment_INR
        )
    ) AS Difference_INR

FROM Gateway_Settlements
WHERE ABS(
    Net_Settlement_INR -
    (
        Gross_Amount_INR
        - Processing_Fee_INR
        - GST_On_Fee_INR
        + Adjustment_INR
    )
) > 0.01
ORDER BY ABS(
    Net_Settlement_INR -
    (
        Gross_Amount_INR
        - Processing_Fee_INR
        - GST_On_Fee_INR
        + Adjustment_INR
    )
) DESC;

-- investigation of 281 incorrect records ---

SELECT
    Adjustment_Reason,

    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN ABS(
            Net_Settlement_INR -
            (Gross_Amount_INR
             - Processing_Fee_INR
             - GST_On_Fee_INR
             + Adjustment_INR)
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Match_With_Addition,

    SUM(CASE
        WHEN ABS(
            Net_Settlement_INR -
            (Gross_Amount_INR
             - Processing_Fee_INR
             - GST_On_Fee_INR
             - Adjustment_INR)
        ) <= 0.01
        THEN 1 ELSE 0
    END) AS Match_With_Subtraction

FROM Gateway_Settlements

WHERE ABS(
    Net_Settlement_INR -
    (Gross_Amount_INR
     - Processing_Fee_INR
     - GST_On_Fee_INR
     + Adjustment_INR)
) > 0.01

GROUP BY Adjustment_Reason
ORDER BY Total_Records DESC;



WITH Settlement_Aggregation AS
(
    SELECT
        Settlement_Batch_ID,
        COUNT(*) AS Actual_Transaction_Count,
        SUM(Gross_Amount_INR) AS Actual_Gross_Amount,
        SUM(Processing_Fee_INR) AS Actual_Processing_Fee,
        SUM(GST_On_Fee_INR) AS Actual_GST,
        SUM(Adjustment_INR) AS Actual_Adjustment,
        SUM(Net_Settlement_INR) AS Actual_Net_Settlement
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
)

SELECT
    COUNT(*) AS Total_Batches,

    SUM(CASE
        WHEN A.Settlement_Batch_ID IS NULL
        THEN 1 ELSE 0
    END) AS Batches_Without_Settlement_Lines,

    SUM(CASE
        WHEN A.Settlement_Batch_ID IS NOT NULL
         AND
         (
             B.Transaction_Count <> A.Actual_Transaction_Count
             OR ABS(B.Gross_Amount_INR - A.Actual_Gross_Amount) > 0.01
             OR ABS(B.Processing_Fee_INR - A.Actual_Processing_Fee) > 0.01
             OR ABS(B.GST_On_Fee_INR - A.Actual_GST) > 0.01
             OR ABS(B.Adjustment_INR - A.Actual_Adjustment) > 0.01
             OR ABS(B.Net_Settlement_INR - A.Actual_Net_Settlement) > 0.01
         )
        THEN 1 ELSE 0
    END) AS Mismatched_Batches,

    SUM(CASE
        WHEN A.Settlement_Batch_ID IS NOT NULL
         AND B.Transaction_Count = A.Actual_Transaction_Count
         AND ABS(B.Gross_Amount_INR - A.Actual_Gross_Amount) <= 0.01
         AND ABS(B.Processing_Fee_INR - A.Actual_Processing_Fee) <= 0.01
         AND ABS(B.GST_On_Fee_INR - A.Actual_GST) <= 0.01
         AND ABS(B.Adjustment_INR - A.Actual_Adjustment) <= 0.01
         AND ABS(B.Net_Settlement_INR - A.Actual_Net_Settlement) <= 0.01
        THEN 1 ELSE 0
    END) AS Matched_Batches

FROM Settlement_Batches B
LEFT JOIN Settlement_Aggregation A
    ON B.Settlement_Batch_ID = A.Settlement_Batch_ID;



    SELECT
    B.Settlement_Batch_ID,
    B.Gateway_ID,
    B.Batch_Date,
    B.Transaction_Count,
    B.Gross_Amount_INR,
    B.Net_Settlement_INR
FROM Settlement_Batches B
LEFT JOIN Gateway_Settlements S
    ON B.Settlement_Batch_ID = S.Settlement_Batch_ID
WHERE S.Settlement_ID IS NULL;




SELECT
    P.Payment_Status,

    COUNT(*) AS Total_Payments,

    SUM(CASE
        WHEN S.Payment_ID IS NOT NULL THEN 1
        ELSE 0
    END) AS Payments_With_Settlement,

    SUM(CASE
        WHEN S.Payment_ID IS NULL THEN 1
        ELSE 0
    END) AS Payments_Without_Settlement

FROM Payment_Transactions P

LEFT JOIN Gateway_Settlements S
    ON P.Payment_ID = S.Payment_ID

GROUP BY P.Payment_Status
ORDER BY P.Payment_Status;






