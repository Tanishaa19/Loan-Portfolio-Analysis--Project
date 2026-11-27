use dummy;

/*
STR_TO_DATE(issue_date, '%d-%m-%Y') everywhere.
MTD  = December (month 12)
PMTD = November (month 11)
*/


---------- A. TOTAL LOAN APPLICATIONS ----------

-- Total Loan Applications
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_data;

-- MTD Loan Applications
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12;

-- PMTD Loan Applications
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 11;


---------- B. TOTAL FUNDED AMOUNT ----------

-- Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount
FROM bank_loan_data;

-- MTD Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12;

-- PMTD Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 11;


---------- C. TOTAL AMOUNT RECEIVED ----------

-- Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Collected
FROM bank_loan_data;

-- MTD Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Collected
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12;

-- PMTD Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Collected
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 11;


---------- D. AVERAGE INTEREST RATE ----------

-- Average Interest Rate
SELECT AVG(int_rate) * 100 AS Avg_Int_Rate
FROM bank_loan_data;

-- MTD Average Interest Rate
SELECT AVG(int_rate) * 100 AS MTD_Avg_Int_Rate
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12;

-- PMTD Average Interest Rate
SELECT AVG(int_rate) * 100 AS PMTD_Avg_Int_Rate
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 11;


---------- E. AVERAGE DTI ----------

-- Average DTI
SELECT AVG(dti) * 100 AS Avg_DTI
FROM bank_loan_data;

-- MTD Average DTI
SELECT AVG(dti) * 100 AS MTD_Avg_DTI
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12;

-- PMTD Average DTI
SELECT AVG(dti) * 100 AS PMTD_Avg_DTI
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 11;


---------- F. LOAN STATUS GRID (MTD version) ----------

SELECT
    loan_status,
    SUM(total_payment) AS MTD_Total_Amount_Received,
    SUM(loan_amount)   AS MTD_Total_Funded_Amount
FROM bank_loan_data
WHERE MONTH(STR_TO_DATE(issue_date, '%d-%m-%Y')) = 12
GROUP BY loan_status;



/*

Expected results matching the tutorial:
    MTD Loan Applications  = 4314
    PMTD Loan Applications = 4035
    */

