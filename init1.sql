CREATE DATABASE world_population_db;
USE world_population_db;

/* ------------------ 1. Schema ---------------------- */

CREATE TABLE continents
(
    id   INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE countries
(
    id           INT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    continent_id INT,
    population   BIGINT,
    area         FLOAT,
    FOREIGN KEY (continent_id) REFERENCES continents (id)
);

CREATE TABLE people
(
    id   INT PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE citizenship
(
    person_id  INT,
    country_id INT,
    PRIMARY KEY (person_id, country_id),
    FOREIGN KEY (person_id) REFERENCES people (id),
    FOREIGN KEY (country_id) REFERENCES countries (id)
);

/* ----------------------   2.Insert_Values   ------------------------------- */

INSERT INTO continents VALUES (1, 'Asia'), (2, 'Europe');

INSERT INTO countries VALUES
    (1, 'India', 1, 1400000000, 3287263),
    (2, 'Germany', 2, 83000000, 357022);

INSERT INTO people VALUES
    (1, 'John'),
    (2, 'Alice');

INSERT INTO citizenship VALUES
    (1, 1),
    (1, 2),
    (2, 1);

/* ---------------------- 3. Country Queries ---------------------- */
/*------------- a. Country with biggest population --------------- */

SELECT id, name FROM countries
WHERE population = (SELECT MAX(population) FROM countries);

/* ------------- b. Top 10 lowest population density --------------- */

SELECT name FROM countries
ORDER BY (population / area) ASC
LIMIT 10;

/* ------------ c. Density higher than average ---------------- */

SELECT name FROM countries
WHERE (population / area) >
(SELECT AVG(population / area) FROM countries);

/* ------------ d. Country with longest name ---------------- */

SELECT name FROM countries
WHERE LENGTH(name) =
(SELECT MAX(LENGTH(name)) FROM countries);

/* ------------ e. Country with longest name ---------------- */

SELECT name FROM countries
ORDER BY ABS(population - (SELECT AVG(population) FROM countries))
LIMIT 1;

/* ------------ 4. Country + Continent Queries -------------- */
/* ------------ a. Count countries per continent ------------ */

SELECT c.name, COUNT(ct.id) FROM continents c
JOIN countries ct ON ct.continent_id = c.id
GROUP BY c.name;

/* ------------ b. Total area per continent ------------- */

SELECT c.name, SUM(ct.area) AS total_area FROM continents c
JOIN countries ct ON ct.continent_id = c.id
GROUP BY c.name
ORDER BY total_area DESC;

/* ------------- c. Avg population density per continent ----------- */

SELECT c.name,AVG(ct.population / ct.area) AS avg_density FROM continents c
JOIN countries ct ON ct.continent_id = c.id
GROUP BY c.name;

/* ------------- d. Smallest country per continent --------------- */

SELECT c.name AS continent, ct.name AS country, ct.area FROM countries ct
JOIN continents c ON ct.continent_id = c.id
WHERE (ct.continent_id, ct.area) IN (
    SELECT continent_id, MIN(area)
    FROM countries
    GROUP BY continent_id
);

/* ------------- e. Continents with avg population < 20M ------------ */

SELECT c.name FROM continents c
JOIN countries ct ON ct.continent_id = c.id
GROUP BY c.name
HAVING AVG(ct.population) < 20000000;

/* ----------------5. People Queries ------------- */
/* ------------- a. Person with most citizenship's ------------ */

SELECT p.id, p.name FROM people p
JOIN citizenship pc ON p.id = pc.person_id
GROUP BY p.id, p.name
ORDER BY COUNT(pc.country_id) DESC
LIMIT 1;

/* -------------- b. People with no citizenship ------------- */

SELECT p.id, p.name FROM people p
LEFT JOIN citizenship pc ON p.id = pc.person_id
WHERE pc.country_id IS NULL;

/* ------------- c. Country with least people ----------------- */

SELECT c.name FROM countries c
LEFT JOIN citizenship pc ON c.id = pc.country_id
GROUP BY c.id, c.name
ORDER BY COUNT(pc.person_id) ASC
LIMIT 1;

/* ------------- d. Continent with most people -------------- */

SELECT con.name
FROM continents con
JOIN countries c ON c.continent_id = con.id
JOIN citizenship pc ON pc.country_id = c.id
GROUP BY con.name
ORDER BY COUNT(pc.person_id) DESC
LIMIT 1;

/* ------------- e. People with same name ---------------- */

SELECT p1.id, p2.id, p1.name FROM people p1
JOIN people p2
ON p1.name = p2.name AND p1.id < p2.id;


/* ----------------- bank_queries ----------------------- */
/* ----------------- 1 Crud Operation ------------------- */

/* --------- 1. Create ----------- */

INSERT INTO address (street, city, state, zip_code)
VALUES ('12 MG Road', 'Chennai', 'Tamil Nadu', '600001');

INSERT INTO customer (name, email, phone, address_id)
VALUES ('Ravi Kumar', 'ravi@example.com', '9876543210', 1);

/* --------- 2. Read ------------ */

SELECT c.id, c.name, c.email, c.phone,a.street, a.city, a.state, a.zip_code FROM customer c
JOIN address a ON c.address_id = a.id
WHERE c.id = 1;

/* --------- 3. Update ------------ */

UPDATE customer
SET email = 'ravi.kumar@bank.com',
phone = '9999999999'
WHERE id = 1;

/* --------- 4. Delete ------------- */

DELETE FROM customer
WHERE id = 1;

/* --------------- 2. Search query with dynamic filters, pagination and sorting ---------- */

SELECT c.id, c.name, c.email, b.account_number, b.balance FROM customer c
JOIN bank_account b ON c.id = b.customer_id
JOIN address a ON c.address_id = a.id
WHERE (c.name LIKE CONCAT('%', :name, '%') OR :name IS NULL)
AND (a.city = :city OR :city IS NULL)
AND (b.balance >= :min_balance OR :min_balance IS NULL)
ORDER BY
CASE WHEN :sort_by = 'balance' THEN b.balance END ASC,
CASE WHEN :sort_by = 'name' THEN c.name END ASC
LIMIT :limit OFFSET :offset;

/* --------------- 3. Search with Joined Data ------------------- */

SELECT b.account_number,b.balance,c.name AS customer_name,c.email,a.city,a.state FROM bank_account b
JOIN customer c ON b.customer_id = c.id
JOIN address a ON c.address_id = a.id
WHERE b.account_number = :accountNumber;

/* ---------------- 4. Transaction History with Joins ----------- */

SELECT t.id,t.amount,t.type,t.created_at,b.account_number,c.name AS customer_name FROM transactions t
JOIN bank_account b ON t.account_id = b.id
JOIN customer c ON b.customer_id = c.id
WHERE b.account_number = :accountNumber
ORDER BY t.created_at DESC;

/* ---------------- 5. Statistic Query ------------------- */

SELECT c.id,c.name,COUNT(b.id) AS total_accounts FROM customer c
LEFT JOIN bank_account b ON c.id = b.customer_id
GROUP BY c.id, c.name;

/* --------------- 6. Top Query ------------------- */

SELECT c.id,c.name,SUM(b.balance) AS total_balance FROM customer c
JOIN bank_account b ON c.id = b.customer_id
GROUP BY c.id, c.name
ORDER BY total_balance DESC
LIMIT 5;