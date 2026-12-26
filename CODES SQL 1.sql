-- Question 1. How many crimes are recorded in the crime table?
SELECT COUNT(*) AS total_crimes
FROM chicago_crime.chicago_crime_data_cleaned;

-- Question 2. What are the first ten crime records ordered by ID?
SELECT *
FROM chicago_crime.chicago_crime_data_cleaned
ORDER BY ID
LIMIT 10;

-- Question 3. How many recorded crimes resulted in an arrest?
SELECT COUNT(*) AS number_of_arrests
FROM chicago_crime.chicago_crime_data_cleaned
WHERE UPPER(TRIM(ARREST)) IN ('TRUE', '1');

-- Question 4. Which distinct types of crime were reported at gas stations?
SELECT DISTINCT PRIMARY_TYPE
FROM chicago_crime.chicago_crime_data_cleaned
WHERE UPPER(TRIM(LOCATION_DESCRIPTION)) = 'GAS STATION'
ORDER BY PRIMARY_TYPE;

-- Question 5. Which community areas have names beginning with B?
SELECT COMMUNITY_AREA_NAME
FROM chicago_census.chicago_census_data_cleaned
WHERE COMMUNITY_AREA_NAME LIKE 'B%'
ORDER BY COMMUNITY_AREA_NAME;

-- Question 6. Which schools in areas 10 through 15 have Healthy School certification?
SELECT NAME_OF_SCHOOL
FROM chicago_schools.chicago_public_schools_cleaned
WHERE CAST(NULLIF(TRIM(COMMUNITY_AREA_NUMBER), '') AS DECIMAL(10, 0))
      BETWEEN 10 AND 15
  AND UPPER(TRIM(HEALTHY_SCHOOL_CERTIFIED)) = 'YES'
ORDER BY NAME_OF_SCHOOL;

-- Question 7. What is the average school safety score?
SELECT AVG(CAST(NULLIF(TRIM(SAFETY_SCORE), '') AS DECIMAL(5, 2)))
           AS average_safety_score
FROM chicago_schools.chicago_public_schools_cleaned;

-- Question 8. Which five areas have the highest average college enrollment?
SELECT COMMUNITY_AREA_NAME,
       AVG(CAST(NULLIF(TRIM(COLLEGE_ENROLLMENT), '') AS DECIMAL(10, 0)))
           AS average_college_enrollment
FROM chicago_schools.chicago_public_schools_cleaned
GROUP BY COMMUNITY_AREA_NAME
ORDER BY average_college_enrollment DESC, COMMUNITY_AREA_NAME
LIMIT 5;

-- Question 9. Using a subquery, which areas have a school with the lowest safety score?
WITH school_scores AS (
    SELECT COMMUNITY_AREA_NAME,
           CAST(NULLIF(TRIM(SAFETY_SCORE), '') AS DECIMAL(5, 2))
               AS safety_score
    FROM chicago_schools.chicago_public_schools_cleaned
)
SELECT DISTINCT COMMUNITY_AREA_NAME, safety_score
FROM school_scores
WHERE safety_score = (SELECT MIN(safety_score) FROM school_scores)
ORDER BY COMMUNITY_AREA_NAME;

-- Question 10. What is the per capita income of each area with a school
-- that has a safety score of 1? Use WHERE to link the tables.
SELECT DISTINCT c.COMMUNITY_AREA_NAME,
       c.PER_CAPITA_INCOME AS per_capita_income
FROM chicago_census.chicago_census_data_cleaned AS c,
     chicago_schools.chicago_public_schools_cleaned AS s
WHERE c.COMMUNITY_AREA_NUMBER = s.COMMUNITY_AREA_NUMBER
  AND CAST(NULLIF(TRIM(s.SAFETY_SCORE), '') AS DECIMAL(5, 2)) = 1
ORDER BY c.COMMUNITY_AREA_NAME;

-- Question 11. What is the per capita income of the area where
-- each certified Healthy School is located?
SELECT s.NAME_OF_SCHOOL AS school_name,
       c.COMMUNITY_AREA_NAME AS community_area,
       c.PER_CAPITA_INCOME AS per_capita_income
FROM chicago_schools.chicago_public_schools_cleaned AS s
INNER JOIN chicago_census.chicago_census_data_cleaned AS c
    ON c.COMMUNITY_AREA_NUMBER = s.COMMUNITY_AREA_NUMBER
WHERE UPPER(TRIM(s.HEALTHY_SCHOOL_CERTIFIED)) = 'YES'
ORDER BY community_area, school_name;

-- Question 12. How many crimes are recorded in each area,
-- including areas with zero crimes in the sample?
SELECT c.COMMUNITY_AREA_NUMBER AS area_id,
       c.COMMUNITY_AREA_NAME AS community_area,
       COUNT(cr.ID) AS crime_count
FROM chicago_census.chicago_census_data_cleaned AS c
LEFT JOIN chicago_crime.chicago_crime_data_cleaned AS cr
    ON cr.COMMUNITY_AREA_NUMBER = c.COMMUNITY_AREA_NUMBER
WHERE NULLIF(TRIM(c.COMMUNITY_AREA_NUMBER), '') IS NOT NULL
GROUP BY c.COMMUNITY_AREA_NUMBER, c.COMMUNITY_AREA_NAME
ORDER BY crime_count DESC, area_id;

-- Question 13. In each area, how many cases with known arrest status
-- resulted in an arrest, and what percentage does that represent?
SELECT c.COMMUNITY_AREA_NAME AS community_area,
       COUNT(*) AS cases_with_known_status,
       SUM(UPPER(TRIM(cr.ARREST)) IN ('TRUE', '1')) AS arrest_count,
       ROUND(100.0 * AVG(UPPER(TRIM(cr.ARREST)) IN ('TRUE', '1')),
             2) AS arrest_percentage
FROM chicago_crime.chicago_crime_data_cleaned AS cr
INNER JOIN chicago_census.chicago_census_data_cleaned AS c
    ON c.COMMUNITY_AREA_NUMBER = cr.COMMUNITY_AREA_NUMBER
WHERE NULLIF(TRIM(c.COMMUNITY_AREA_NUMBER), '') IS NOT NULL
  AND UPPER(TRIM(cr.ARREST)) IN ('TRUE', 'FALSE', '1', '0')
GROUP BY c.COMMUNITY_AREA_NUMBER, c.COMMUNITY_AREA_NAME
ORDER BY arrest_percentage DESC, community_area;

-- Question 14. Which schools have a safety score below 40 in an area
-- with at least one recorded crime? Show the crime count for each area.
WITH crimes_by_area AS (
    SELECT COMMUNITY_AREA_NUMBER AS area_id, COUNT(*) AS crime_count
    FROM chicago_crime.chicago_crime_data_cleaned
    WHERE NULLIF(TRIM(COMMUNITY_AREA_NUMBER), '') IS NOT NULL
    GROUP BY COMMUNITY_AREA_NUMBER
),
school_scores AS (
    SELECT NAME_OF_SCHOOL AS school_name,
           COMMUNITY_AREA_NAME AS community_area,
           COMMUNITY_AREA_NUMBER AS area_id,
           CAST(NULLIF(TRIM(SAFETY_SCORE), '') AS DECIMAL(5, 2))
               AS safety_score
    FROM chicago_schools.chicago_public_schools_cleaned
)
SELECT s.school_name, s.community_area, s.safety_score, cr.crime_count
FROM school_scores AS s
INNER JOIN crimes_by_area AS cr ON s.area_id = cr.area_id
WHERE s.safety_score < 40
ORDER BY cr.crime_count DESC, s.safety_score, s.school_name;

-- Question 15. For the ten areas with the most crimes, show per capita
-- income and average school safety score, including areas without scores.
WITH crimes_by_area AS (
    SELECT COMMUNITY_AREA_NUMBER AS area_id, COUNT(*) AS crime_count
    FROM chicago_crime.chicago_crime_data_cleaned
    WHERE NULLIF(TRIM(COMMUNITY_AREA_NUMBER), '') IS NOT NULL
    GROUP BY COMMUNITY_AREA_NUMBER
),
schools_by_area AS (
    SELECT COMMUNITY_AREA_NUMBER AS area_id,
           AVG(CAST(NULLIF(TRIM(SAFETY_SCORE), '') AS DECIMAL(5, 2)))
               AS average_safety_score
    FROM chicago_schools.chicago_public_schools_cleaned
    GROUP BY COMMUNITY_AREA_NUMBER
)
SELECT c.COMMUNITY_AREA_NAME AS community_area,
       cr.crime_count,
       c.PER_CAPITA_INCOME AS per_capita_income,
       ROUND(s.average_safety_score, 2) AS average_safety_score
FROM chicago_census.chicago_census_data_cleaned AS c
INNER JOIN crimes_by_area AS cr ON c.COMMUNITY_AREA_NUMBER = cr.area_id
LEFT JOIN schools_by_area AS s ON c.COMMUNITY_AREA_NUMBER = s.area_id
WHERE NULLIF(TRIM(c.COMMUNITY_AREA_NUMBER), '') IS NOT NULL
ORDER BY cr.crime_count DESC, c.COMMUNITY_AREA_NUMBER
LIMIT 10;

-- Question 16. Which crime records cannot be matched to a census area?
-- Distinguish missing area IDs from IDs with no match.
SELECT cr.ID AS crime_id,
       cr.CASE_NUMBER AS case_number,
       cr.COMMUNITY_AREA_NUMBER AS reported_area_id,
       CASE
           WHEN NULLIF(TRIM(cr.COMMUNITY_AREA_NUMBER), '') IS NULL
               THEN 'Missing area ID'
           ELSE 'Area ID not found'
       END AS match_status
FROM chicago_crime.chicago_crime_data_cleaned AS cr
LEFT JOIN chicago_census.chicago_census_data_cleaned AS c
    ON cr.COMMUNITY_AREA_NUMBER = c.COMMUNITY_AREA_NUMBER
   AND NULLIF(TRIM(cr.COMMUNITY_AREA_NUMBER), '') IS NOT NULL
   AND NULLIF(TRIM(c.COMMUNITY_AREA_NUMBER), '') IS NOT NULL
WHERE c.COMMUNITY_AREA_NUMBER IS NULL
ORDER BY match_status, crime_id;