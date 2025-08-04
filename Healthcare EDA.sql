-- Healthcare Project --

#Exploratory Data Analysis


Select*
from healthcare_dataset;

SHOW CREATE TABLE healthcare_dataset; 

SET GLOBAL local_infile = 1;

CREATE TABLE `healthcare_dataset` (
   `name` text,
   `age` int DEFAULT NULL,
   `gender` text,
   `blood_type` text,
   `medical_condition` text,
   `date_of_admission` text,
   `doctor` text,
   `hospital` text,
   `insurance_provider` text,
   `billing_amount` double DEFAULT NULL,
   `room_number` int DEFAULT NULL,
   `admission_type` text,
   `discharge_date` text,
   `medication` text,
   `test_results` text
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



SHOW VARIABLES LIKE 'secure_file_priv';


LOAD DATA LOCAL INFILE 'C:/Users/inqel/OneDrive/Desktop/Inqelab/Data analytics/Data Analytics-projects/HealthCare project/healthcare_dataset.csv'
INTO TABLE healthcare_dataset
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 LINES;                # Manual data loading

Select*
from healthcare_dataset;

#Staging- To create a duplicate dataset with a row number

CREATE TABLE `healthcare_dataset2` (
   `name` text,
   `age` int DEFAULT NULL,
   `gender` text,
   `blood_type` text,
   `medical_condition` text,
   `date_of_admission` text,
   `doctor` text,
   `hospital` text,
   `insurance_provider` text,
   `billing_amount` double DEFAULT NULL,
   `room_number` int DEFAULT NULL,
   `admission_type` text,
   `discharge_date` text,
   `medication` text,
   `test_results` text,
   `row_num` int
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


Select*
from healthcare_dataset2;

insert into healthcare_dataset2
select*,
row_number() over(
partition by name, age, gender, blood_type, medical_condition, date_of_admission, doctor, hospital, insurance_provider, billing_amount,
room_number, admission_type, discharge_date, medication, test_results) as row_num
from healthcare_dataset;

Select*
from healthcare_dataset2;

select*
from healthcare_dataset2   #Verifying if the table is created with row nums
where row_num > 1;

-- Retrieve Duplicates--

select name, age, gender, blood_type, medical_condition, date_of_admission, doctor, hospital, insurance_provider, billing_amount,
room_number, admission_type, discharge_date, medication, test_results, row_num, count(*)
from healthcare_dataset2
group by name, age, gender, blood_type, medical_condition, date_of_admission, doctor, hospital, insurance_provider, billing_amount,
room_number, admission_type, discharge_date, medication, test_results, row_num
having count(*) > 1;  #No Duplicates found

Select*
from healthcare_dataset2;


select date_of_admission,
str_to_date(date_of_admission,'%m-%d-%Y')
from healthcare_dataset2;

update healthcare_dataset2
set date_of_admission = str_to_date (date_of_admission,'%d-%m-%Y');

update healthcare_dataset2
set discharge_date = str_to_date(discharge_date,'%d-%m-%Y');

alter table healthcare_dataset2
modify column date_of_admission date;

alter table healthcare_dataset2
modify column discharge_date date;

Select*
from healthcare_dataset2;

-- Total number of records
SELECT COUNT(*) FROM healthcare_dataset2;

-- Distinct categories --

SELECT DISTINCT admission_type
FROM healthcare_dataset2;

SELECT DISTINCT medical_condition
FROM healthcare_dataset2;

SELECT DISTINCT medication
FROM healthcare_dataset2;

SELECT DISTINCT insurance_provider
FROM healthcare_dataset2;

-- Gender and Age distribution --
# First we split into age into brackets for male and female

SELECT
  gender,
  CASE
    WHEN age BETWEEN 0 AND 10 THEN '0-10'
    WHEN age BETWEEN 11 AND 20 THEN '11-20'
    WHEN age BETWEEN 21 AND 30 THEN '21-30'
    WHEN age BETWEEN 31 AND 40 THEN '31-40'
    WHEN age BETWEEN 41 AND 50 THEN '41-50'
    WHEN age BETWEEN 51 AND 60 THEN '51-60'
    WHEN age BETWEEN 61 AND 70 THEN '61-70'
    WHEN age BETWEEN 71 AND 80 THEN '71-80'
    WHEN age BETWEEN 81 AND 90 THEN '81-90'
    ELSE '90+'
  END AS age_group,
  COUNT(*) AS total_patients
FROM healthcare_dataset2
GROUP BY gender, age_group;


# Most common age group and medical condition

with age_gender_grouped as(
SELECT
  gender, 
  medical_condition,
  CASE
    WHEN age BETWEEN 0 AND 10 THEN '0-10'
    WHEN age BETWEEN 11 AND 20 THEN '11-20'
    WHEN age BETWEEN 21 AND 30 THEN '21-30'
    WHEN age BETWEEN 31 AND 40 THEN '31-40'
    WHEN age BETWEEN 41 AND 50 THEN '41-50'
    WHEN age BETWEEN 51 AND 60 THEN '51-60'
    WHEN age BETWEEN 61 AND 70 THEN '61-70'
    WHEN age BETWEEN 71 AND 80 THEN '71-80'
    WHEN age BETWEEN 81 AND 90 THEN '81-90'
    ELSE '90+'
  END AS age_group,
    COUNT(*) AS condition_count
  FROM healthcare_dataset2
  GROUP BY gender, age_group, medical_condition
),
ranked_conditions AS (
  SELECT *,
         RANK() OVER (PARTITION BY gender ORDER BY condition_count DESC) AS rnk
  FROM age_gender_grouped
)
SELECT
  gender,
  age_group as Most_common_group,
  medical_condition,
  condition_count
FROM ranked_conditions
WHERE rnk = 1
ORDER BY gender, condition_count;

# Most expensive medical condition for each gender and corresponding age group 

WITH cost_driver AS (
  SELECT
    gender,
    medical_condition,
    CASE
      WHEN age BETWEEN 0 AND 10 THEN '0-10'
      WHEN age BETWEEN 11 AND 20 THEN '11-20'
      WHEN age BETWEEN 21 AND 30 THEN '21-30'
      WHEN age BETWEEN 31 AND 40 THEN '31-40'
      WHEN age BETWEEN 41 AND 50 THEN '41-50'
      WHEN age BETWEEN 51 AND 60 THEN '51-60'
      WHEN age BETWEEN 61 AND 70 THEN '61-70'
      WHEN age BETWEEN 71 AND 80 THEN '71-80'
      WHEN age BETWEEN 81 AND 90 THEN '81-90'
      ELSE '90+'
    END AS age_group,
    sum(billing_amount) AS total_cost
  FROM healthcare_dataset2
  GROUP BY gender, age_group, medical_condition
),
ranked_groups AS (
  SELECT *,
         RANK() OVER (PARTITION BY gender ORDER BY total_cost DESC) AS rnk
  FROM cost_driver
)
SELECT 
    gender,
    medical_condition,
    age_group,
    total_cost
FROM ranked_groups
WHERE rnk = 1
ORDER BY gender, total_cost DESC;

# Top 3 Most Expensive Medical Conditions by Gender

WITH condition_costs AS (
    SELECT
        gender,
        medical_condition,
        SUM(billing_amount) AS total_cost
    FROM healthcare_dataset2
    GROUP BY gender, medical_condition
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY gender ORDER BY total_cost DESC) AS rnk
    FROM condition_costs
)
SELECT 
    gender,
    medical_condition,
    total_cost
FROM ranked
WHERE rnk <= 3
ORDER BY gender, total_cost DESC;

with gender_count as(
SELECT
  gender,
  CASE
    WHEN age BETWEEN 0 AND 10 THEN '0-10'
    WHEN age BETWEEN 11 AND 20 THEN '11-20'
    WHEN age BETWEEN 21 AND 30 THEN '21-30'
    WHEN age BETWEEN 31 AND 40 THEN '31-40'
    WHEN age BETWEEN 41 AND 50 THEN '41-50'
    WHEN age BETWEEN 51 AND 60 THEN '51-60'
    WHEN age BETWEEN 61 AND 70 THEN '61-70'
    WHEN age BETWEEN 71 AND 80 THEN '71-80'
    WHEN age BETWEEN 81 AND 90 THEN '81-90'
    ELSE '90+'
  END AS age_group,
  COUNT(*) AS total_patients
FROM healthcare_dataset2
GROUP BY gender, age_group
),
ranked_count as(
select*,
	rank() over(partition by gender order by total_patients desc) as rnk
from gender_count
)
select 
gender,
age_group,
total_patients
from ranked_count
where rnk = 1
order by gender;

select gender, count(*) as total_patients
from healthcare_dataset2
group by gender;

#Top 5 Costliest Hospitals: 

SELECT 
    hospital,
    ROUND(AVG(billing_amount), 2) AS avg_cost
FROM healthcare_dataset2
GROUP BY hospital
ORDER BY avg_cost DESC
limit 5;

#Billing Amount by Insurance Provider: 

select insurance_provider, round(avg(billing_amount), 2) as avg_billed
from healthcare_dataset2
group by insurance_provider;

#Paid via insurance vs out of pocket

SELECT gender,
    CASE 
        WHEN insurance_provider IS NOT NULL 
             AND insurance_provider <> '' 
        THEN 'Insurance'
        ELSE 'Out-of-Pocket'
    END AS payment_type,
    COUNT(*) AS total_patients,
    round(SUM(billing_amount), 2) AS total_cost,
    ROUND(AVG(billing_amount), 2) AS avg_cost
FROM healthcare_dataset2
GROUP BY gender, payment_type;

# Lenght of stay per medical condition

SELECT
    medical_condition,
    ROUND(AVG(DATEDIFF(discharge_date, date_of_admission)), 2) AS avg_length_of_stay,
    MIN(DATEDIFF(discharge_date, date_of_admission)) AS min_stay,
    MAX(DATEDIFF(discharge_date, date_of_admission)) AS max_stay
FROM healthcare_dataset2
GROUP BY medical_condition
ORDER BY avg_length_of_stay DESC;


-- End of Exploratory Data Analysis --






















