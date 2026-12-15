CREATE DATABASE ShopEase_Reconciliation;
USE ShopEase_Reconciliation;


USE ShopEase_Reconciliation;
GO


--- Data structure ---

SELECT 'Orders' AS Table_Name, COUNT(*) AS Total_Rows
FROM Orders

UNION ALL
SELECT 'Payment_Transactions', COUNT(*)
FROM Payment_Transactions

UNION ALL
SELECT 'Gateway_Master', COUNT(*)
FROM Gateway_Master

UNION ALL
SELECT 'Gateway_Fee_Schedule', COUNT(*)
FROM Gateway_Fee_Schedule

UNION ALL
SELECT 'Settlement_Batches', COUNT(*)
FROM Settlement_Batches

UNION ALL
SELECT 'Gateway_Settlements', COUNT(*)
FROM Gateway_Settlements

UNION ALL
SELECT 'Bank_Statements', COUNT(*)
FROM Bank_Statements

UNION ALL
SELECT 'Refunds', COUNT(*)
FROM Refunds;



-- Duplicate primary key validation

SELECT 'Orders' AS Table_Name, Order_ID AS Duplicate_ID,
       COUNT(*) AS Duplicate_Count
FROM Orders
GROUP BY Order_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Payment_Transactions', Payment_ID, COUNT(*)
FROM Payment_Transactions
GROUP BY Payment_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Gateway_Master', Gateway_ID, COUNT(*)
FROM Gateway_Master
GROUP BY Gateway_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Gateway_Fee_Schedule', Fee_Schedule_ID, COUNT(*)
FROM Gateway_Fee_Schedule
GROUP BY Fee_Schedule_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Settlement_Batches', Settlement_Batch_ID, COUNT(*)
FROM Settlement_Batches
GROUP BY Settlement_Batch_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Gateway_Settlements', Settlement_ID, COUNT(*)
FROM Gateway_Settlements
GROUP BY Settlement_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Bank_Statements', Bank_Entry_ID, COUNT(*)
FROM Bank_Statements
GROUP BY Bank_Entry_ID
HAVING COUNT(*) > 1

UNION ALL

SELECT 'Refunds', Refund_ID, COUNT(*)
FROM Refunds
GROUP BY Refund_ID
HAVING COUNT(*) > 1;


--3.-- Null Validation 

SELECT
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Order_ID_Null,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Customer_ID_Null,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Order_Date_Null,
    SUM(CASE WHEN Order_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Order_Amount_Null,
    SUM(CASE WHEN Order_Status IS NULL THEN 1 ELSE 0 END) AS Order_Status_Null,
    SUM(CASE WHEN Currency IS NULL THEN 1 ELSE 0 END) AS Currency_Null,
    SUM(CASE WHEN Sales_Channel IS NULL THEN 1 ELSE 0 END) AS Sales_Channel_Null,
    SUM(CASE WHEN Order_City IS NULL THEN 1 ELSE 0 END) AS Order_City_Null
FROM Orders;


-- payment Transaction -- 
SELECT
    SUM(CASE WHEN Payment_ID IS NULL THEN 1 ELSE 0 END) AS Payment_ID_Null,
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Order_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Gateway_Transaction_Ref IS NULL THEN 1 ELSE 0 END) AS Gateway_Transaction_Ref_Null,
    SUM(CASE WHEN Payment_Attempt_No IS NULL THEN 1 ELSE 0 END) AS Payment_Attempt_No_Null,
    SUM(CASE WHEN Payment_Date IS NULL THEN 1 ELSE 0 END) AS Payment_Date_Null,
    SUM(CASE WHEN Payment_Method IS NULL THEN 1 ELSE 0 END) AS Payment_Method_Null,
    SUM(CASE WHEN Payment_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Payment_Amount_Null,
    SUM(CASE WHEN Payment_Status IS NULL THEN 1 ELSE 0 END) AS Payment_Status_Null,
    SUM(CASE WHEN Captured_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Captured_Amount_Null
FROM Payment_Transactions;

--Gateway Master--
SELECT
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Gateway_Name IS NULL THEN 1 ELSE 0 END) AS Gateway_Name_Null,
    SUM(CASE WHEN Status IS NULL THEN 1 ELSE 0 END) AS Gateway_Status_Null,
    SUM(CASE WHEN Currency IS NULL THEN 1 ELSE 0 END) AS Gateway_Status_Null
FROM Gateway_Master;

--Gateway Fee schedule--
SELECT
    SUM(CASE WHEN Fee_Schedule_ID IS NULL THEN 1 ELSE 0 END) AS Fee_Schedule_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Payment_Method IS NULL THEN 1 ELSE 0 END) AS Payment_Method_Null,
    SUM(CASE WHEN Fee_Rate IS NULL THEN 1 ELSE 0 END) AS Fee_Rate_Null,
    SUM(CASE WHEN GST_Rate IS NULL THEN 1 ELSE 0 END) AS GST_Rate_Null,
    SUM(CASE WHEN Effective_From IS NULL THEN 1 ELSE 0 END) AS Effective_From_Null,
    SUM(CASE WHEN Effective_To IS NULL THEN 1 ELSE 0 END) AS Effective_To_Null
FROM Gateway_Fee_Schedule;

--Settlement Batches---
SELECT
    SUM(CASE WHEN Settlement_Batch_ID IS NULL THEN 1 ELSE 0 END) AS Batch_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Batch_Date IS NULL THEN 1 ELSE 0 END) AS Batch_Date_Null,
    SUM(CASE WHEN Gateway_Batch_Ref IS NULL THEN 1 ELSE 0 END) AS Gateway_Batch_Ref_Null,
    SUM(CASE WHEN Batch_Slot IS NULL THEN 1 ELSE 0 END) AS Batch_Slot_Null,
    SUM(CASE WHEN Expected_Settlement_Date IS NULL THEN 1 ELSE 0 END) AS Expected_Date_Null,
    SUM(CASE WHEN Transaction_Count IS NULL THEN 1 ELSE 0 END) AS Transaction_Count_Null,
    SUM(CASE WHEN Gross_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Gross_Amount_Null,
    SUM(CASE WHEN Processing_Fee_INR IS NULL THEN 1 ELSE 0 END) AS Processing_Fee_Null,
    SUM(CASE WHEN GST_On_Fee_INR IS NULL THEN 1 ELSE 0 END) AS GST_Null,
    SUM(CASE WHEN Adjustment_INR IS NULL THEN 1 ELSE 0 END) AS Adjustment_Null,
    SUM(CASE WHEN Net_Settlement_INR IS NULL THEN 1 ELSE 0 END) AS Net_Settlement_Null
FROM Settlement_Batches;


--Gateway Settlements---

SELECT
    SUM(CASE WHEN Settlement_ID IS NULL THEN 1 ELSE 0 END) AS Settlement_ID_Null,
    SUM(CASE WHEN Payment_ID IS NULL THEN 1 ELSE 0 END) AS Payment_ID_Null,
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Order_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Settlement_Batch_ID IS NULL THEN 1 ELSE 0 END) AS Batch_ID_Null,
    SUM(CASE WHEN Settlement_Date IS NULL THEN 1 ELSE 0 END) AS Settlement_Date_Null,
    SUM(CASE WHEN Gross_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Gross_Amount_Null,
    SUM(CASE WHEN Processing_Fee_INR IS NULL THEN 1 ELSE 0 END) AS Processing_Fee_Null,
    SUM(CASE WHEN GST_On_Fee_INR IS NULL THEN 1 ELSE 0 END) AS GST_Null,
    SUM(CASE WHEN Adjustment_INR IS NULL THEN 1 ELSE 0 END) AS Adjustment_Null,
    SUM(CASE WHEN Adjustment_Reason IS NULL THEN 1 ELSE 0 END) AS Adjustment_Reason_Null,
    SUM(CASE WHEN Net_Settlement_INR IS NULL THEN 1 ELSE 0 END) AS Net_Settlement_Null
FROM Gateway_Settlements;

--bank_stmnts --
SELECT
    SUM(CASE WHEN Bank_Entry_ID IS NULL THEN 1 ELSE 0 END) AS Bank_Entry_ID_Null,
    SUM(CASE WHEN Bank_Account_ID IS NULL THEN 1 ELSE 0 END) AS Bank_Account_ID_Null,
    SUM(CASE WHEN Bank_Date IS NULL THEN 1 ELSE 0 END) AS Bank_Date_Null,
    SUM(CASE WHEN Entry_Type IS NULL THEN 1 ELSE 0 END) AS Entry_Type_Null,
    SUM(CASE WHEN Signed_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Signed_Amount_Null,
    SUM(CASE WHEN Bank_Reference IS NULL THEN 1 ELSE 0 END) AS Bank_Reference_Null,
    SUM(CASE WHEN Settlement_Batch_ID IS NULL THEN 1 ELSE 0 END) AS Batch_ID_Null,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Description_Null
FROM Bank_Statements;

-- Investigate the 9,389 missing batch IDs --- 
SELECT
    Entry_Type,
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN Settlement_Batch_ID IS NULL THEN 1
        ELSE 0
    END) AS Missing_Batch_ID,
    SUM(CASE
        WHEN Settlement_Batch_ID IS NOT NULL THEN 1
        ELSE 0
    END) AS Available_Batch_ID
FROM Bank_Statements
GROUP BY Entry_Type
ORDER BY Total_Records DESC;


-- Investigation of 53 missing records in credit -- 
SELECT
    Bank_Entry_ID,
    Bank_Date,
    Bank_Reference,
    Signed_Amount_INR,
    Description,
    Entry_Type
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
AND Settlement_Batch_ID IS NULL
ORDER BY Bank_Date;

--Settlement_Batches--

SELECT
    SUM(CASE WHEN Settlement_Batch_ID IS NULL THEN 1 ELSE 0 END) AS Batch_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Batch_Date IS NULL THEN 1 ELSE 0 END) AS Batch_Date_Null,
    SUM(CASE WHEN Gateway_Batch_Ref IS NULL THEN 1 ELSE 0 END) AS Gateway_Batch_Ref_Null,
    SUM(CASE WHEN Batch_Slot IS NULL THEN 1 ELSE 0 END) AS Batch_Slot_Null,
    SUM(CASE WHEN Expected_Settlement_Date IS NULL THEN 1 ELSE 0 END) AS Expected_Date_Null,
    SUM(CASE WHEN Transaction_Count IS NULL THEN 1 ELSE 0 END) AS Transaction_Count_Null,
    SUM(CASE WHEN Gross_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Gross_Amount_Null,
    SUM(CASE WHEN Processing_Fee_INR IS NULL THEN 1 ELSE 0 END) AS Processing_Fee_Null,
    SUM(CASE WHEN GST_On_Fee_INR IS NULL THEN 1 ELSE 0 END) AS GST_Null,
    SUM(CASE WHEN Adjustment_INR IS NULL THEN 1 ELSE 0 END) AS Adjustment_Null,
    SUM(CASE WHEN Net_Settlement_INR IS NULL THEN 1 ELSE 0 END) AS Net_Settlement_Null
FROM Settlement_Batches;

--refund--
SELECT
    SUM(CASE WHEN Refund_ID IS NULL THEN 1 ELSE 0 END) AS Refund_ID_Null,
    SUM(CASE WHEN Payment_ID IS NULL THEN 1 ELSE 0 END) AS Payment_ID_Null,
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Order_ID_Null,
    SUM(CASE WHEN Gateway_ID IS NULL THEN 1 ELSE 0 END) AS Gateway_ID_Null,
    SUM(CASE WHEN Gateway_Refund_Ref IS NULL THEN 1 ELSE 0 END) AS Gateway_Refund_Ref_Null,
    SUM(CASE WHEN Refund_Request_Date IS NULL THEN 1 ELSE 0 END) AS Request_Date_Null,
    SUM(CASE WHEN Refund_Processed_Date IS NULL THEN 1 ELSE 0 END) AS Processed_Date_Null,
    SUM(CASE WHEN Refund_Amount_INR IS NULL THEN 1 ELSE 0 END) AS Refund_Amount_Null,
    SUM(CASE WHEN Refund_Status IS NULL THEN 1 ELSE 0 END) AS Refund_Status_Null,
    SUM(CASE WHEN Bank_Debit_Reference IS NULL THEN 1 ELSE 0 END) AS Bank_Debit_Reference_Null,
    SUM(CASE WHEN Refund_Reason IS NULL THEN 1 ELSE 0 END) AS Refund_Reason_Null
FROM Refunds;

--Investigation of Processed Date null-- 
SELECT
    Refund_Status,
    COUNT(*) AS Total_Refunds,
    SUM(CASE
        WHEN Refund_Processed_Date IS NULL THEN 1
        ELSE 0
    END) AS Missing_Processed_Date,
    SUM(CASE
        WHEN Refund_Processed_Date IS NOT NULL THEN 1
        ELSE 0
    END) AS Available_Processed_Date
FROM Refunds
GROUP BY Refund_Status
ORDER BY Total_Refunds DESC;


-- Foreign-key validation --
SELECT
    COUNT(*) AS Total_Payment_Records,
    SUM(CASE
        WHEN O.Order_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Order_References
FROM Payment_Transactions P
LEFT JOIN Orders O
    ON P.Order_ID = O.Order_ID;


-- Gateway_Settlements ? Payment_Transactions --
SELECT
    COUNT(*) AS Total_Settlement_Records,
    SUM(CASE
        WHEN P.Payment_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Payment_References
FROM Gateway_Settlements S
LEFT JOIN Payment_Transactions P
    ON S.Payment_ID = P.Payment_ID;

 -- Gateway_Settlements ? Settlement_Batches --
 SELECT
    COUNT(*) AS Total_Settlement_Records,
    SUM(CASE
        WHEN B.Settlement_Batch_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Batch_References
FROM Gateway_Settlements S
LEFT JOIN Settlement_Batches B
    ON S.Settlement_Batch_ID = B.Settlement_Batch_ID;

-- Payment_Transactions ? Gateway_Master --
SELECT
    COUNT(*) AS Total_Payment_Records,
    SUM(CASE
        WHEN G.Gateway_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Gateway_References
FROM Payment_Transactions P
LEFT JOIN Gateway_Master G
    ON P.Gateway_ID = G.Gateway_ID;

-- Refunds ? Payment_Transactions --
SELECT
    COUNT(*) AS Total_Refund_Records,
    SUM(CASE
        WHEN P.Payment_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Payment_References
FROM Refunds R
LEFT JOIN Payment_Transactions P
    ON R.Payment_ID = P.Payment_ID;

-- Refunds ? Gateway_Master --
SELECT
    COUNT(*) AS Total_Refund_Records,
    SUM(CASE
        WHEN G.Gateway_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Gateway_References
FROM Refunds R
LEFT JOIN Gateway_Master G
    ON R.Gateway_ID = G.Gateway_ID;


-- Gateway_Settlements ? Gateway_Master --
SELECT
    COUNT(*) AS Total_Settlement_Records,
    SUM(CASE
        WHEN G.Gateway_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Gateway_References
FROM Gateway_Settlements S
LEFT JOIN Gateway_Master G
    ON S.Gateway_ID = G.Gateway_ID;

-- Fee Schedule ? Gateway Master --
SELECT
    COUNT(*) AS Total_Fee_Records,
    SUM(CASE
        WHEN G.Gateway_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Gateway_References
FROM Gateway_Fee_Schedule F
LEFT JOIN Gateway_Master G
    ON F.Gateway_ID = G.Gateway_ID;

-- Settlement_Batches ? Gateway_Master --

SELECT
    COUNT(*) AS Total_Batch_Records,
    SUM(CASE
        WHEN G.Gateway_ID IS NULL THEN 1
        ELSE 0
    END) AS Orphan_Gateway_References
FROM Settlement_Batches B
LEFT JOIN Gateway_Master G
    ON B.Gateway_ID = G.Gateway_ID;




    select 
         tc.Table_name,
         tc.constraint_name,
         kcu.column_name
   from INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
   join INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
   on tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
   and tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
   WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY';
     




SELECT
    fk.name AS Foreign_Key_Name,
    OBJECT_NAME(fk.parent_object_id) AS Child_Table,
    c1.name AS Child_Column,
    OBJECT_NAME(fk.referenced_object_id) AS Parent_Table,
    c2.name AS Parent_Column
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
JOIN sys.columns c1
    ON c1.object_id = fkc.parent_object_id
    AND c1.column_id = fkc.parent_column_id
JOIN sys.columns c2
    ON c2.object_id = fkc.referenced_object_id
    AND c2.column_id = fkc.referenced_column_id;


    --- investigation of 998 records --

    SELECT
    P.Payment_ID,
    P.Order_ID,
    P.Gateway_ID,
    P.Payment_Date,
    P.Payment_Amount_INR,
    P.Payment_Status
FROM Payment_Transactions P
LEFT JOIN Gateway_Settlements S
    ON P.Payment_ID = S.Payment_ID
WHERE P.Payment_Status = 'Successful'
  AND S.Payment_ID IS NULL
ORDER BY P.Payment_Date;




WITH Missing_Settlements AS
(
    SELECT P.Payment_ID, P.Order_ID
    FROM Payment_Transactions P
    LEFT JOIN Gateway_Settlements S
        ON P.Payment_ID = S.Payment_ID
    WHERE P.Payment_Status = 'Successful'
      AND S.Payment_ID IS NULL
)
SELECT
    COUNT(*) AS Missing_Payment_Records,
    COUNT(DISTINCT M.Order_ID) AS Unique_Orders,
    SUM(CASE
        WHEN Other_P.Payment_ID IS NOT NULL THEN 1
        ELSE 0
    END) AS Orders_With_Another_Successful_Payment,
    SUM(CASE
        WHEN Other_S.Payment_ID IS NOT NULL THEN 1
        ELSE 0
    END) AS Orders_With_Another_Settled_Payment
FROM Missing_Settlements M
LEFT JOIN Payment_Transactions Other_P
    ON M.Order_ID = Other_P.Order_ID
   AND M.Payment_ID <> Other_P.Payment_ID
   AND Other_P.Payment_Status = 'Successful'
LEFT JOIN Gateway_Settlements Other_S
    ON Other_P.Payment_ID = Other_S.Payment_ID;




    WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Order_ID,
        P.Payment_Amount_INR
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
      AND EXISTS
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
    M.Payment_ID,
    M.Order_ID,
    M.Payment_Amount_INR,
    COUNT(R.Refund_ID) AS Refund_Records,
    SUM(CASE
        WHEN R.Refund_Status = 'Successful' THEN 1
        ELSE 0
    END) AS Successful_Refunds,
    COALESCE(SUM(
        CASE
            WHEN R.Refund_Status = 'Successful'
            THEN R.Refund_Amount_INR
            ELSE 0
        END
    ), 0) AS Successful_Refund_Amount
FROM Missing_Settlements M
LEFT JOIN Refunds R
    ON M.Payment_ID = R.Payment_ID
GROUP BY
    M.Payment_ID,
    M.Order_ID,
    M.Payment_Amount_INR
ORDER BY M.Order_ID;


-- check the payment details of all 56 orders -- 

WITH Missing_Settlements AS
(
    SELECT P.Payment_ID, P.Order_ID
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
)
SELECT
    M.Order_ID,
    M.Payment_ID AS Missing_Settlement_Payment_ID,
    M2.Payment_ID AS Other_Settled_Payment_ID,
    M2.Payment_Amount_INR AS Other_Payment_Amount,
    M2.Gateway_ID,
    M2.Payment_Date,
    M2.Payment_Status
FROM Missing_Settlements M
INNER JOIN Payment_Transactions M2
    ON M.Order_ID = M2.Order_ID
   AND M.Payment_ID <> M2.Payment_ID
   AND M2.Payment_Status = 'Successful'
WHERE EXISTS
(
    SELECT 1
    FROM Gateway_Settlements S
    WHERE S.Payment_ID = M2.Payment_ID
)
ORDER BY M.Order_ID;


-- compare both payment amounts ---

WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Order_ID,
        P.Payment_Amount_INR
    FROM Payment_Transactions P
    WHERE P.Payment_Status = 'Successful'
      AND NOT EXISTS
      (
          SELECT 1
          FROM Gateway_Settlements S
          WHERE S.Payment_ID = P.Payment_ID
      )
)
SELECT
    M.Order_ID,
    M.Payment_ID AS Missing_Payment_ID,
    M.Payment_Amount_INR AS Missing_Payment_Amount,
    OP.Payment_ID AS Settled_Payment_ID,
    OP.Payment_Amount_INR AS Settled_Payment_Amount,
    M.Payment_Amount_INR - OP.Payment_Amount_INR AS Amount_Difference
FROM Missing_Settlements M
INNER JOIN Payment_Transactions OP
    ON M.Order_ID = OP.Order_ID
   AND M.Payment_ID <> OP.Payment_ID
   AND OP.Payment_Status = 'Successful'
WHERE EXISTS
(
    SELECT 1
    FROM Gateway_Settlements S
    WHERE S.Payment_ID = OP.Payment_ID
)
ORDER BY M.Order_ID;

-- same gateway or different gateways.----


WITH Missing_Settlements AS
(
    SELECT
        P.Payment_ID,
        P.Order_ID,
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
)
SELECT
    M.Order_ID,
    M.Payment_ID AS Missing_Payment_ID,
    M.Gateway_ID AS Missing_Payment_Gateway,
    OP.Payment_ID AS Settled_Payment_ID,
    OP.Gateway_ID AS Settled_Payment_Gateway,
    CASE
        WHEN M.Gateway_ID = OP.Gateway_ID
            THEN 'Same Gateway'
        ELSE 'Different Gateway'
    END AS Gateway_Comparison
FROM Missing_Settlements M
INNER JOIN Payment_Transactions OP
    ON M.Order_ID = OP.Order_ID
   AND M.Payment_ID <> OP.Payment_ID
   AND OP.Payment_Status = 'Successful'
WHERE EXISTS
(
    SELECT 1
    FROM Gateway_Settlements S
    WHERE S.Payment_ID = OP.Payment_ID
)
ORDER BY M.Order_ID;


-- investigate the remaining 881 payments --

SELECT
    P.Gateway_ID,
    COUNT(*) AS Missing_Settlement_Count,
    SUM(P.Payment_Amount_INR) AS Missing_Settlement_Amount,
    AVG(P.Payment_Amount_INR) AS Average_Payment_Amount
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
GROUP BY P.Gateway_ID
ORDER BY Missing_Settlement_Count DESC;


--- To identify whether missing settlements are concentrated in a particular month or gateway. --

SELECT
    P.Gateway_ID,
    YEAR(P.Payment_Date) AS Payment_Year,
    MONTH(P.Payment_Date) AS Payment_Month,
    COUNT(*) AS Missing_Settlement_Count,
    SUM(P.Payment_Amount_INR) AS Missing_Settlement_Amount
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
GROUP BY
    P.Gateway_ID,
    YEAR(P.Payment_Date),
    MONTH(P.Payment_Date)
ORDER BY
    Payment_Year,
    Payment_Month,
    P.Gateway_ID;



    -- check settlement timing --

    SELECT
    MIN(P.Payment_Date) AS First_Missing_Payment_Date,
    MAX(P.Payment_Date) AS Last_Missing_Payment_Date,
    COUNT(*) AS Missing_Payment_Count,
    SUM(P.Payment_Amount_INR) AS Missing_Payment_Amount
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
  );


  -- Gateway Settlement vs Bank --

  SELECT
    COUNT(*) AS Total_Bank_Credits,
    SUM(Signed_Amount_INR) AS Total_Bank_Credit_Amount
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Settlement_Batch_ID IS NOT NULL;



-- compare gateway settlement batches with bank credits --


WITH Gateway_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Net_Settlement_INR) AS Gateway_Net_Amount
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
),
Bank_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Signed_Amount_INR) AS Bank_Credit_Amount
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
    GROUP BY Settlement_Batch_ID
)
SELECT
    COUNT(*) AS Total_Gateway_Batches,
    SUM(CASE
        WHEN B.Settlement_Batch_ID IS NOT NULL THEN 1
        ELSE 0
    END) AS Batches_With_Bank_Credit,
    SUM(CASE
        WHEN B.Settlement_Batch_ID IS NULL THEN 1
        ELSE 0
    END) AS Batches_Without_Bank_Credit,
    SUM(G.Gateway_Net_Amount) AS Total_Gateway_Net_Amount,
    SUM(COALESCE(B.Bank_Credit_Amount, 0)) AS Total_Bank_Credit_Amount
FROM Gateway_Batch_Totals G
LEFT JOIN Bank_Batch_Totals B
    ON G.Settlement_Batch_ID = B.Settlement_Batch_ID;





    ------------------------------------

    WITH Gateway_By_Batch AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Net_Settlement_INR) AS Gateway_Net_Amount
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
),
Bank_By_Batch AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Signed_Amount_INR) AS Bank_Credit_Amount
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
    GROUP BY Settlement_Batch_ID
),
Batch_Comparison AS
(
    SELECT
        G.Settlement_Batch_ID,
        G.Gateway_Net_Amount,
        COALESCE(B.Bank_Credit_Amount, 0) AS Bank_Credit_Amount,
        CASE
            WHEN ABS(
                G.Gateway_Net_Amount -
                COALESCE(B.Bank_Credit_Amount, 0)
            ) <= 0.01 THEN 'Matched'

            WHEN G.Gateway_Net_Amount >
                 COALESCE(B.Bank_Credit_Amount, 0)
                 THEN 'Short Credit'

            ELSE 'Excess Credit'
        END AS Reconciliation_Status
    FROM Gateway_By_Batch G
    LEFT JOIN Bank_By_Batch B
        ON G.Settlement_Batch_ID = B.Settlement_Batch_ID
)
SELECT
    Reconciliation_Status,
    COUNT(*) AS Total_Batches,
    SUM(Gateway_Net_Amount) AS Gateway_Settlement_Amount,
    SUM(Bank_Credit_Amount) AS Bank_Credit_Amount,
    SUM(CASE
        WHEN Reconciliation_Status = 'Short Credit'
        THEN Gateway_Net_Amount - Bank_Credit_Amount
        ELSE 0
    END) AS Short_Credit_Amount,
    SUM(CASE
        WHEN Reconciliation_Status = 'Excess Credit'
        THEN Bank_Credit_Amount - Gateway_Net_Amount
        ELSE 0
    END) AS Excess_Credit_Amount
FROM Batch_Comparison
GROUP BY Reconciliation_Status
ORDER BY Reconciliation_Status;


--------------------------------------

WITH Gateway_By_Batch AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Net_Settlement_INR) AS Gateway_Amount
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
),
Bank_By_Batch AS
(
    SELECT
        Settlement_Batch_ID,
        COUNT(*) AS Bank_Credit_Records,
        SUM(Signed_Amount_INR) AS Bank_Amount
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
    GROUP BY Settlement_Batch_ID
)
SELECT
    G.Settlement_Batch_ID,
    G.Gateway_Amount,
    B.Bank_Amount,
    B.Bank_Credit_Records,
    B.Bank_Amount - G.Gateway_Amount AS Excess_Amount
FROM Gateway_By_Batch G
INNER JOIN Bank_By_Batch B
    ON G.Settlement_Batch_ID = B.Settlement_Batch_ID
WHERE B.Bank_Amount > G.Gateway_Amount + 0.01
ORDER BY Excess_Amount DESC;



----------------------------------------

SELECT
    Settlement_Batch_ID,
    Bank_Entry_ID,
    Bank_Date,
    Signed_Amount_INR,
    Bank_Reference,
    Description
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Settlement_Batch_ID IN
  (
      'BAT000230',
      'BAT000446',
      'BAT000050',
      'BAT000442',
      'BAT000339',
      'BAT000262',
      'BAT000076',
      'BAT000250',
      'BAT000209',
      'BAT000221',
      'BAT000348',
      'BAT000042'
  )
ORDER BY Settlement_Batch_ID, Bank_Date;


---- 69 additional bank credit records -----

SELECT
    Settlement_Batch_ID,
    COUNT(*) AS Bank_Credit_Records,
    SUM(Signed_Amount_INR) AS Total_Bank_Credit
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Settlement_Batch_ID IS NOT NULL
GROUP BY Settlement_Batch_ID
HAVING COUNT(*) > 1
ORDER BY COUNT(*) DESC;

--- identify the 57 records ---

SELECT
    Settlement_Batch_ID,
    Bank_Entry_ID,
    Bank_Date,
    Signed_Amount_INR,
    Bank_Reference,
    Description
FROM Bank_Statements
WHERE Entry_Type = 'Credit'
  AND Settlement_Batch_ID IN
  (
      SELECT Settlement_Batch_ID
      FROM Bank_Statements
      WHERE Entry_Type = 'Credit'
        AND Settlement_Batch_ID IS NOT NULL
      GROUP BY Settlement_Batch_ID
      HAVING COUNT(*) > 1
  )
  AND Settlement_Batch_ID NOT IN
  (
      'BAT000042','BAT000050','BAT000076','BAT000209',
      'BAT000221','BAT000230','BAT000250','BAT000262',
      'BAT000339','BAT000348','BAT000442','BAT000446'
  )
ORDER BY Settlement_Batch_ID, Bank_Date;


--- remainig 69 record amount ---


WITH RankedCredits AS
(
    SELECT
        Bank_Entry_ID,
        Settlement_Batch_ID,
        Signed_Amount_INR,
        ROW_NUMBER() OVER
        (
            PARTITION BY Settlement_Batch_ID
            ORDER BY Bank_Entry_ID
        ) AS Row_Num
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
)
SELECT
    COUNT(*) AS Additional_Credit_Records,
    SUM(Signed_Amount_INR) AS Additional_Credit_Amount
FROM RankedCredits
WHERE Row_Num > 1;

-- identify matched, short and excess batches --

WITH Gateway_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Net_Settlement_INR) AS Gateway_Net_Amount
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
),
Bank_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Signed_Amount_INR) AS Bank_Credit_Amount
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
    GROUP BY Settlement_Batch_ID
),
Comparison AS
(
    SELECT
        G.Settlement_Batch_ID,
        G.Gateway_Net_Amount,
        COALESCE(B.Bank_Credit_Amount, 0) AS Bank_Credit_Amount
    FROM Gateway_Batch_Totals G
    LEFT JOIN Bank_Batch_Totals B
        ON G.Settlement_Batch_ID = B.Settlement_Batch_ID
)
SELECT
    COUNT(*) AS Total_Batches,
    SUM(CASE
        WHEN ABS(Gateway_Net_Amount - Bank_Credit_Amount) <= 0.01
        THEN 1 ELSE 0
    END) AS Matched_Batches,
    SUM(CASE
        WHEN Bank_Credit_Amount < Gateway_Net_Amount - 0.01
        THEN 1 ELSE 0
    END) AS Short_Credit_Batches,
    SUM(CASE
        WHEN Bank_Credit_Amount > Gateway_Net_Amount + 0.01
        THEN 1 ELSE 0
    END) AS Excess_Credit_Batches,
    SUM(Gateway_Net_Amount - Bank_Credit_Amount) AS Net_Difference
FROM Comparison;


--- actual total short-credit amount and excess-credit amount separately ---

WITH Gateway_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Net_Settlement_INR) AS Gateway_Net_Amount
    FROM Gateway_Settlements
    GROUP BY Settlement_Batch_ID
),
Bank_Batch_Totals AS
(
    SELECT
        Settlement_Batch_ID,
        SUM(Signed_Amount_INR) AS Bank_Credit_Amount
    FROM Bank_Statements
    WHERE Entry_Type = 'Credit'
      AND Settlement_Batch_ID IS NOT NULL
    GROUP BY Settlement_Batch_ID
),
Comparison AS
(
    SELECT
        G.Settlement_Batch_ID,
        G.Gateway_Net_Amount,
        COALESCE(B.Bank_Credit_Amount, 0) AS Bank_Credit_Amount
    FROM Gateway_Batch_Totals G
    LEFT JOIN Bank_Batch_Totals B
        ON G.Settlement_Batch_ID = B.Settlement_Batch_ID
)
SELECT
    SUM(CASE
        WHEN Bank_Credit_Amount < Gateway_Net_Amount - 0.01
        THEN Gateway_Net_Amount - Bank_Credit_Amount
        ELSE 0
    END) AS Total_Short_Credit_Amount,

    SUM(CASE
        WHEN Bank_Credit_Amount > Gateway_Net_Amount + 0.01
        THEN Bank_Credit_Amount - Gateway_Net_Amount
        ELSE 0
    END) AS Total_Excess_Credit_Amount
FROM Comparison;