USE hospital_er_db;

-- Query 1: Executive KPI Summary
SELECT 
    COUNT(DISTINCT `Patient Id`) AS total_patients,
    ROUND(AVG(`Wait Time (min)`), 2) AS avg_wait_time_mins,
    ROUND(AVG(NULLIF(`Satisfaction Score`, '')), 2) AS avg_satisfaction_score
FROM er_visits;

-- Query 2: Department Workload, Wait Time & Admission Rate
SELECT 
    `Department Referral` AS department,
    COUNT(*) AS total_visits,
    ROUND(AVG(`Wait Time (min)`), 2) AS avg_wait_mins,
    ROUND(SUM(CASE WHEN `Admission Flag` = 'True' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS admission_rate_pct
FROM er_visits
GROUP BY `Department Referral`
ORDER BY total_visits DESC;

-- Query 3: Peak Rush Hours (Identifying Staffing Gaps)
SELECT 
    HOUR(`Admission Date`) AS rush_hour,
    COUNT(*) AS patient_visits,
    ROUND(AVG(`Wait Time (min)`), 2) AS avg_wait_mins
FROM er_visits
GROUP BY rush_hour
ORDER BY patient_visits DESC;

-- Query 4: Wait-Time SLA Buckets (CASE WHEN)
SELECT 
    CASE 
        WHEN `Wait Time (min)` <= 15 THEN 'Fast (<=15 mins)'
        WHEN `Wait Time (min)` <= 30 THEN 'Moderate (16-30 mins)'
        ELSE 'Delayed (>30 mins)'
    END AS wait_category,
    COUNT(*) AS patient_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM er_visits), 2) AS pct_share
FROM er_visits
GROUP BY wait_category;

-- Query 5: Top 3 Longest Wait Times per Department (Window Function)
WITH RankedWaits AS (
    SELECT 
        `Patient Id`,
        `Department Referral`,
        `Wait Time (min)`,
        DENSE_RANK() OVER (PARTITION BY `Department Referral` ORDER BY `Wait Time (min)` DESC) AS wait_rank
    FROM er_visits
)
SELECT * FROM RankedWaits WHERE wait_rank <= 3;
