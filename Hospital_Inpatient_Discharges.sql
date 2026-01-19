SELECT *
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges]

-- 1.1 Overall Dataset Summary
SELECT 
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT [Facility_Id]) AS Unique_Facilities,
    COUNT(DISTINCT [Facility_Name]) AS Unique_Facility_Names,
    COUNT(DISTINCT [Hospital_County]) AS Unique_Counties,
    MIN([Discharge_Year]) AS Earliest_Year,
    MAX([Discharge_Year]) AS Latest_Year,
    COUNT(DISTINCT [APR_DRG_Description]) AS Unique_DRG_Descriptions,
    COUNT(DISTINCT [CCS_Diagnosis_Description]) AS Unique_Diagnosis_Codes
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges];


-- 1.2 Data Completeness Check by Column
SELECT 
    'Total_Charges' AS Field_Name,
    COUNT(*) AS Total_Records,
    COUNT([Total_Charges]) AS Non_Null_Records,
    CAST(COUNT([Total_Charges]) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Completeness_Pct
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges]

UNION ALL

SELECT 
    'Total_Costs', 
    COUNT(*), 
    COUNT([Total_Costs]), 
    CAST(COUNT([Total_Costs]) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges]

UNION ALL

SELECT 
    'Payment_Typology_1', 
    COUNT(*), 
    COUNT([Payment_Typology_1]), 
    CAST(COUNT([Payment_Typology_1]) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges]

UNION ALL

SELECT 
    'Birth_Weight', 
    COUNT(*), 
    COUNT([Birth_Weight]), 
    CAST(COUNT([Birth_Weight]) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges]

UNION ALL

SELECT 
    'Emergency_Department_Indicator', 
    COUNT(*), 
    COUNT([Emergency_Department_Indicator]), 
    CAST(COUNT([Emergency_Department_Indicator]) * 100.0 / COUNT(*) AS DECIMAL(5,2))
FROM [Healthcare ].[dbo].[Hospital_Inpatient_Discharges];


-- 1.3 Western NY Regional Overview
SELECT 
    [Health_Service_Area],
    COUNT(*) AS Total_Discharges,
    COUNT(DISTINCT [Facility_Name]) AS Unique_Facilities,
    COUNT(DISTINCT [Hospital_County]) AS Counties_Served
FROM Hospital_Inpatient_Discharges
GROUP BY [Health_Service_Area]
ORDER BY Total_Discharges DESC;

 SECTION 2: FINANCIAL ANALYSIS
-- ============================================================================

-- 2.1 Financial Metrics
SELECT 
    COUNT(*) AS Total_Discharges,
    SUM([Total_Charges]) AS Total_Charges,
    SUM([Total_Costs]) AS Total_Costs,
    AVG([Total_Charges]) AS Avg_Charges_Per_Discharge,
    AVG([Total_Costs]) AS Avg_Costs_Per_Discharge,
    AVG([Total_Charges] - [Total_Costs]) AS Avg_Charge_Cost_Gap,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Charge_To_Cost_Ratio,
    STDEV([Total_Charges]) AS StdDev_Charges,
    STDEV([Total_Costs]) AS StdDev_Costs,
    MIN([Total_Charges]) AS Min_Charges,
    MAX([Total_Charges]) AS Max_Charges,
    MIN([Total_Costs]) AS Min_Costs,
    MAX([Total_Costs]) AS Max_Costs
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0;


-- 2.2 Financial Metrics by Payment Type (Primary Payer)
SELECT 
    [Payment_Typology_1],
    COUNT(*) AS Discharge_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Of_Total,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] - [Total_Costs]) AS Avg_Margin,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Charge_To_Cost_Ratio,
    SUM([Total_Charges]) AS Total_Charges,
    SUM([Total_Costs]) AS Total_Costs
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
GROUP BY [Payment_Typology_1]
ORDER BY Discharge_Count DESC;

-- 2.3 Dual Payment Analysis (Primary + Secondary)
SELECT 
    [Payment_Typology_1],
    [Payment_Typology_2],
    COUNT(*) AS Case_Count,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] - [Total_Costs]) AS Avg_Margin,
    SUM([Total_Charges] - [Total_Costs]) AS Total_Margin
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
    AND [Payment_Typology_2] IS NOT NULL
GROUP BY [Payment_Typology_1], [Payment_Typology_2]
ORDER BY Case_Count DESC;


-- 2.4 Top 20 Most Expensive DRGs by Average Charges
SELECT TOP 20
    [APR_DRG_Description],
    COUNT(*) AS Discharge_Count,
    AVG([Total_Charges]) AS Avg_Total_Charges,
    AVG([Total_Costs]) AS Avg_Total_Costs,
    AVG([Total_Charges] - [Total_Costs]) AS Avg_Price_Variance,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup_Ratio,
    MIN([Total_Charges]) AS Min_Charges,
    MAX([Total_Charges]) AS Max_Charges,
    SUM([Total_Charges] - [Total_Costs]) AS Total_Revenue_Impact
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
GROUP BY [APR_DRG_Description]
HAVING COUNT(*) >= 30  -- Minimum volume threshold
ORDER BY Avg_Price_Variance DESC;


-- 2.5 Highest Markup Ratio Procedures
SELECT TOP 20
    [APR_DRG_Description],
    COUNT(*) AS Volume,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Markup_Ratio,
    SUM([Total_Charges] - [Total_Costs]) AS Total_Revenue_Impact,
    MIN([Total_Charges] / NULLIF([Total_Costs], 0)) AS Min_Markup,
    MAX([Total_Charges] / NULLIF([Total_Costs], 0)) AS Max_Markup
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
GROUP BY [APR_DRG_Description]
HAVING COUNT(*) >= 30
ORDER BY Markup_Ratio DESC;


-- 2.6 Financial Performance by Hospital
SELECT TOP 30
    [Facility_Name],
    [Health_Service_Area],
    [Hospital_County],
    COUNT(*) AS Total_Discharges,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] - [Total_Costs]) AS Avg_Margin,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Markup_Ratio,
    SUM([Total_Charges] - [Total_Costs]) AS Total_Margin,
    SUM([Total_Charges]) AS Total_Revenue
FROM Hospital_Inpatient_Discharges
WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
GROUP BY [Facility_Name], [Health_Service_Area], [Hospital_County]
HAVING COUNT(*) >= 50
ORDER BY Total_Margin DESC;

-- SECTION 3: CLINICAL ANALYSIS

-- 3.1 High Volume DRG Analysis
SELECT TOP 30
    [APR_DRG_Description],
    COUNT(*) AS Total_Discharges,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Of_Total_Volume,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_Length_Of_Stay,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Admissions,
    CAST(SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ED_Admission_Pct
FROM Hospital_Inpatient_Discharges
GROUP BY [APR_DRG_Description]
ORDER BY Total_Discharges DESC;


-- 3.2 Severity of Illness Analysis
SELECT 
    [APR_Severity_of_Illness_Description],
    COUNT(*) AS Discharge_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Cases,
    CAST(SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ED_Pct
FROM Hospital_Inpatient_Discharges
WHERE [APR_Severity_of_Illness_Description] IS NOT NULL
GROUP BY [APR_Severity_of_Illness_Description]
ORDER BY 
    CASE [APR_Severity_of_Illness_Description]
        WHEN 'Minor' THEN 1
        WHEN 'Moderate' THEN 2
        WHEN 'Major' THEN 3
        WHEN 'Extreme' THEN 4
        ELSE 5
    END;

-- 3.3 Risk of Mortality Analysis
SELECT 
    [APR_Risk_of_Mortality],
    COUNT(*) AS Patient_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup_Ratio
FROM Hospital_Inpatient_Discharges
WHERE [APR_Risk_of_Mortality] IS NOT NULL
GROUP BY [APR_Risk_of_Mortality]
ORDER BY 
    CASE [APR_Risk_of_Mortality]
        WHEN 'Minor' THEN 1
        WHEN 'Moderate' THEN 2
        WHEN 'Major' THEN 3
        WHEN 'Extreme' THEN 4
        ELSE 5
    END;

-- 3.4 Top Clinical Conditions by CCS Diagnosis
SELECT TOP 30
    [CCS_Diagnosis_Description],
    COUNT(*) AS Case_Count,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN [Type_of_Admission] = 'Emergency' THEN 1 ELSE 0 END) AS Emergency_Admissions,
    CAST(SUM(CASE WHEN [Type_of_Admission] = 'Emergency' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Emergency_Pct
FROM Hospital_Inpatient_Discharges
WHERE [CCS_Diagnosis_Description] IS NOT NULL
GROUP BY [CCS_Diagnosis_Description]
ORDER BY Case_Count DESC;

-- 3.5 Length of Stay Analysis by MDC
SELECT 
    [APR_MDC_Description],
    COUNT(*) AS Total_Cases,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    MIN(CAST([Length_of_Stay] AS FLOAT)) AS Min_LOS,
    MAX(CAST([Length_of_Stay] AS FLOAT)) AS Max_LOS,
    STDEV(CAST([Length_of_Stay] AS FLOAT)) AS StdDev_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) > 7 THEN 1 ELSE 0 END) AS Extended_Stay_Cases,
    CAST(SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) > 7 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Extended_Stay_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Length_of_Stay] IS NOT NULL AND [APR_MDC_Description] IS NOT NULL
GROUP BY [APR_MDC_Description]
ORDER BY Total_Cases DESC;

-- 3.6 Medical vs Surgical Cases Analysis
SELECT 
    [APR_Medical_Surgical_Description],
    COUNT(*) AS Case_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup_Ratio
FROM Hospital_Inpatient_Discharges
WHERE [APR_Medical_Surgical_Description] IS NOT NULL
GROUP BY [APR_Medical_Surgical_Description]
ORDER BY Case_Count DESC;


-- SECTION 4: DEMOGRAPHIC ANALYSIS

-- 4.1 Age Group Distribution and Financial Impact
SELECT 
    [Age_Group],
    COUNT(*) AS Patient_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Of_Total,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM([Total_Charges]) AS Total_Charges,
    SUM([Total_Costs]) AS Total_Costs
FROM Hospital_Inpatient_Discharges
WHERE [Age_Group] IS NOT NULL
GROUP BY [Age_Group]
ORDER BY Patient_Count DESC;

-- 4.2 Gender Analysis
SELECT 
    [Gender],
    COUNT(*) AS Patient_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs
FROM Hospital_Inpatient_Discharges
WHERE [Gender] IS NOT NULL
GROUP BY [Gender]
ORDER BY Patient_Count DESC;

-- 4.3 Race and Ethnicity Analysis
SELECT 
    [Race],
    [Ethnicity],
    COUNT(*) AS Patient_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Of_Total,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN [Type_of_Admission] = 'Emergency' THEN 1 ELSE 0 END) AS Emergency_Admissions,
    CAST(SUM(CASE WHEN [Type_of_Admission] = 'Emergency' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Emergency_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Race] IS NOT NULL AND [Ethnicity] IS NOT NULL
GROUP BY [Race], [Ethnicity]
ORDER BY Patient_Count DESC;

-- 4.4 Patient Disposition Analysis
SELECT 
    [Patient_Disposition],
    COUNT(*) AS Discharge_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs
FROM Hospital_Inpatient_Discharges
WHERE [Patient_Disposition] IS NOT NULL
GROUP BY [Patient_Disposition]
ORDER BY Discharge_Count DESC;

-- 4.5 Birth Weight Analysis (Neonatal Cases)
SELECT 
    CASE 
        WHEN [Birth_Weight] = 0 THEN 'Non-Neonatal'
        WHEN [Birth_Weight] < 1500 THEN 'Very Low (<1500g)'
        WHEN [Birth_Weight] < 2500 THEN 'Low (1500-2499g)'
        WHEN [Birth_Weight] < 4000 THEN 'Normal (2500-3999g)'
        ELSE 'High (>=4000g)'
    END AS Birth_Weight_Category,
    COUNT(*) AS Case_Count,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS
FROM Hospital_Inpatient_Discharges
WHERE [Birth_Weight] IS NOT NULL
GROUP BY 
    CASE 
        WHEN [Birth_Weight] = 0 THEN 'Non-Neonatal'
        WHEN [Birth_Weight] < 1500 THEN 'Very Low (<1500g)'
        WHEN [Birth_Weight] < 2500 THEN 'Low (1500-2499g)'
        WHEN [Birth_Weight] < 4000 THEN 'Normal (2500-3999g)'
        ELSE 'High (>=4000g)'
    END
ORDER BY Case_Count DESC;

-- SECTION 5: GEOGRAPHIC ANALYSIS
-- 5.1 Analysis by Health Service Area
SELECT 
    [Health_Service_Area],
    COUNT(*) AS Total_Discharges,
    COUNT(DISTINCT [Facility_Name]) AS Unique_Facilities,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM([Total_Charges]) AS Total_Regional_Charges,
    SUM([Total_Costs]) AS Total_Regional_Costs,
    SUM([Total_Charges] - [Total_Costs]) AS Total_Regional_Margin
FROM Hospital_Inpatient_Discharges
WHERE [Health_Service_Area] IS NOT NULL
GROUP BY [Health_Service_Area]
ORDER BY Total_Discharges DESC;

-- 5.2 County-Level Analysis
SELECT TOP 20
    [Hospital_County],
    COUNT(*) AS Total_Discharges,
    COUNT(DISTINCT [Facility_Name]) AS Unique_Facilities,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup_Ratio,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Cases,
    CAST(SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ED_Utilization_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Hospital_County] IS NOT NULL
GROUP BY [Hospital_County]
ORDER BY Total_Discharges DESC;

-- 5.3 Specific Hospital Performance - Buffalo General Hospital
SELECT 
    [Facility_Name],
    [Hospital_County],
    COUNT(*) AS Total_Discharges,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Markup_Ratio,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Admissions,
    COUNT(DISTINCT [APR_DRG_Description]) AS DRG_Diversity
FROM Hospital_Inpatient_Discharges
WHERE [Facility_Name] LIKE '%Buffalo General%'
GROUP BY [Facility_Name], [Hospital_County];

-- 5.4 Olean General Hospital Analysis
SELECT 
    [Facility_Name],
    [Hospital_County],
    COUNT(*) AS Total_Discharges,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Markup_Ratio,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Admissions,
    COUNT(DISTINCT [APR_DRG_Description]) AS DRG_Diversity
FROM Hospital_Inpatient_Discharges
WHERE [Facility_Name] LIKE '%Olean General%'
GROUP BY [Facility_Name], [Hospital_County];


-- SECTION 6: OPERATIONAL EFFICIENCY ANALYSIS
-- 6.1 Emergency Department Utilization
SELECT 
    [Emergency_Department_Indicator],
    COUNT(*) AS Total_Cases,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Of_Total,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup_Ratio
FROM Hospital_Inpatient_Discharges
WHERE [Emergency_Department_Indicator] IS NOT NULL
GROUP BY [Emergency_Department_Indicator];

-- 6.2 Type of Admission Analysis
SELECT 
    [Type_of_Admission],
    COUNT(*) AS Admission_Count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Pct_Distribution,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS Through_ED,
    CAST(SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ED_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Type_of_Admission] IS NOT NULL
GROUP BY [Type_of_Admission]
ORDER BY Admission_Count DESC;

-- 6.3 Facility Performance Comparison (Western NY)
SELECT TOP 30
    [Facility_Name],
    [Health_Service_Area],
    [Hospital_County],
    COUNT(*) AS Total_Volume,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Markup_Ratio,
    SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) > 10 THEN 1 ELSE 0 END) AS Long_Stay_Cases,
    CAST(SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) > 10 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Long_Stay_Pct,
    COUNT(DISTINCT [APR_DRG_Description]) AS Case_Mix_Diversity
FROM Hospital_Inpatient_Discharges
GROUP BY [Facility_Name], [Health_Service_Area], [Hospital_County]
HAVING COUNT(*) >= 50
ORDER BY Total_Volume DESC;

-- SECTION 7: ADVANCED ANALYTICS & OUTLIER DETECTION

-- 7.1 High-Cost Outlier Cases (Z-Score Analysis)
WITH CostStats AS (
    SELECT 
        AVG([Total_Costs]) AS Mean_Cost,
        STDEV([Total_Costs]) AS StdDev_Cost
    FROM Hospital_Inpatient_Discharges
    WHERE [Total_Costs] > 0
)
SELECT TOP 100
    d.[Facility_Name],
    d.[APR_DRG_Description],
    d.[APR_Severity_of_Illness_Description],
    d.[APR_Risk_of_Mortality],
    d.[Length_of_Stay],
    d.[Total_Charges],
    d.[Total_Costs],
    d.[Payment_Typology_1],
    (d.[Total_Costs] - cs.Mean_Cost) / NULLIF(cs.StdDev_Cost, 0) AS Cost_Z_Score
FROM Hospital_Inpatient_Discharges d
CROSS JOIN CostStats cs
WHERE d.[Total_Costs] > cs.Mean_Cost + (3 * cs.StdDev_Cost)  -- 3 standard deviations
ORDER BY d.[Total_Costs] DESC;

-- 7.2 Markup Ratio Outliers by DRG
WITH MarkupStats AS (
    SELECT 
        [APR_DRG_Description],
        COUNT(*) AS Case_Count,
        AVG([Total_Charges] / NULLIF([Total_Costs], 0)) AS Avg_Markup,
        STDEV([Total_Charges] / NULLIF([Total_Costs], 0)) AS StdDev_Markup
    FROM Hospital_Inpatient_Discharges
    WHERE [Total_Charges] > 0 AND [Total_Costs] > 0
    GROUP BY [APR_DRG_Description]
    HAVING COUNT(*) >= 30
)
SELECT TOP 30
    ms.[APR_DRG_Description],
    ms.Case_Count,
    ms.Avg_Markup,
    ms.StdDev_Markup,
    MAX(d.[Total_Charges] / NULLIF(d.[Total_Costs], 0)) AS Max_Markup,
    MIN(d.[Total_Charges] / NULLIF(d.[Total_Costs], 0)) AS Min_Markup
FROM MarkupStats ms
INNER JOIN Hospital_Inpatient_Discharges d 
    ON ms.[APR_DRG_Description] = d.[APR_DRG_Description]
WHERE d.[Total_Charges] > 0 AND d.[Total_Costs] > 0
GROUP BY ms.[APR_DRG_Description], ms.Case_Count, ms.Avg_Markup, ms.StdDev_Markup
ORDER BY ms.Avg_Markup DESC;

-- 7.3 Readmission Risk Indicators
SELECT TOP 30
    [APR_DRG_Description],
    [Patient_Disposition],
    COUNT(*) AS Case_Count,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    AVG([Total_Costs]) AS Avg_Costs,
    SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) < 2 THEN 1 ELSE 0 END) AS Short_Stay_Cases,
    CAST(SUM(CASE WHEN CAST([Length_of_Stay] AS FLOAT) < 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Short_Stay_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Patient_Disposition] IN ('Home or Self Care', 'Skilled Nursing Home')
GROUP BY [APR_DRG_Description], [Patient_Disposition]
HAVING COUNT(*) >= 30
ORDER BY Short_Stay_Pct DESC;

-- SECTION 8: YEAR-OVER-YEAR TRENDS (2015 Data)
-- 8.1 Monthly Discharge Patterns for 2015
SELECT 
    [Discharge_Year],
    COUNT(*) AS Total_Discharges,
    AVG([Total_Charges]) AS Avg_Charges,
    AVG([Total_Costs]) AS Avg_Costs,
    AVG(CAST([Length_of_Stay] AS FLOAT)) AS Avg_LOS,
    SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) AS ED_Admissions,
    CAST(SUM(CASE WHEN CAST([Emergency_Department_Indicator] AS VARCHAR) = 'Y' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS ED_Admission_Pct
FROM Hospital_Inpatient_Discharges
WHERE [Discharge_Year] = 2015
GROUP BY [Discharge_Year];