-- Project : Healthcare Patient Analysis
-- Author  : Yohana Hiruy
-- Date    : December 2026
-- Tool    : MySQL 8

USE healthcare_db;

-- 1. Data cleaning (I rebuilt the clean table from the raw data)
DROP TABLE IF EXISTS healthcare_clean;

CREATE TABLE healthcare_clean AS
SELECT
    UPPER(TRIM(`Name`)) AS patient_name,
    `Age` AS age, `Gender` AS gender,
    `Blood Type` AS blood_type,
    `Medical Condition` AS medical_condition,
    CAST(`Date of Admission` AS DATE) AS admission_date,
    CAST(`Discharge Date` AS DATE) AS discharge_date,
    DATEDIFF(`Discharge Date`, `Date of Admission`) AS stay_days,
    `Doctor` AS doctor, `Hospital` AS hospital,
    `Insurance Provider` AS insurer,
    `Billing Amount` AS billing_amount,
    `Admission Type` AS admission_type,
    `Medication` AS medication,
    `Test Results` AS test_result,
    CASE WHEN `Age` < 18 THEN '0-17'
         WHEN `Age` < 36 THEN '18-35'
         WHEN `Age` < 56 THEN '36-55'
         WHEN `Age` < 76 THEN '56-75'
         ELSE '76+' END AS age_group,
    CASE WHEN `Billing Amount` < 0 THEN 'Negative'
         ELSE 'Valid' END AS billing_flag
FROM (SELECT DISTINCT * FROM healthcare_raw) AS d;

SELECT COUNT(*) AS clean_records FROM healthcare_clean;

-- Q1. Which age group is admitted most?
SELECT age_group, COUNT(*) AS admissions,
       ROUND(AVG(billing_amount), 2) AS avg_bill
FROM healthcare_clean
GROUP BY age_group
ORDER BY admissions DESC;

-- Q2. Do stay and cost differ by admission type?
SELECT admission_type,
       ROUND(AVG(stay_days), 1) AS avg_stay,
       ROUND(AVG(billing_amount), 2) AS avg_bill
FROM healthcare_clean
GROUP BY admission_type;

-- Q3. Which 10 hospitals bill the most?
SELECT hospital, COUNT(*) AS admissions,
       ROUND(SUM(billing_amount), 2) AS total_billing
FROM healthcare_clean
GROUP BY hospital
ORDER BY total_billing DESC
LIMIT 10;

-- Q4. Share of abnormal test results by condition
SELECT medical_condition,
       ROUND(100 * AVG(test_result = 'Abnormal'), 1) AS abnormal_pct
FROM healthcare_clean
GROUP BY medical_condition
ORDER BY abnormal_pct DESC;

-- Q5. How many bills are negative?
SELECT COUNT(*) AS negative_bills,
       ROUND(SUM(billing_amount), 2) AS negative_total
FROM healthcare_clean
WHERE billing_flag = 'Negative';