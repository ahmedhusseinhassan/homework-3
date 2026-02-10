-- Create External Table
CREATE OR REPLACE EXTERNAL TABLE `taxi-rides-ny.nytaxi.external_yellow_tripdata`
OPTIONS (
  format = 'PARQUET',
  uris = ['gs://dezoomcamp_hw3_2026/yellow_tripdata_2024-*.parquet']
);

-- Create Regular Table (Materialized)
CREATE OR REPLACE TABLE `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned` AS
SELECT * FROM `taxi-rides-ny.nytaxi.external_yellow_tripdata`;

-- Question 1: Count of records for 2024 Yellow Taxi Data
SELECT COUNT(*) FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`;

-- Question 2: Distinct PULocationIDs
-- External Table
SELECT COUNT(DISTINCT PULocationID) FROM `taxi-rides-ny.nytaxi.external_yellow_tripdata`;
-- Materialized Table
SELECT COUNT(DISTINCT PULocationID) FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`;

-- Question 3: Columnar storage check
SELECT PULocationID FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`;
SELECT PULocationID, DOLocationID FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`;

-- Question 4: Fare amount 0
SELECT COUNT(*) FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned` WHERE fare_amount = 0;

-- Question 5: Optimized table (Partitioning and Clustering)
CREATE OR REPLACE TABLE `taxi-rides-ny.nytaxi.yellow_tripdata_partitioned_clustered`
PARTITION BY DATE(tpep_dropoff_datetime)
CLUSTER BY VendorID AS
SELECT * FROM `taxi-rides-ny.nytaxi.external_yellow_tripdata`;

-- Question 6: Partition benefits
-- Non-partitioned
SELECT DISTINCT VendorID
FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`
WHERE DATE(tpep_dropoff_datetime) BETWEEN '2024-03-01' AND '2024-03-15';

-- Partitioned
SELECT DISTINCT VendorID
FROM `taxi-rides-ny.nytaxi.yellow_tripdata_partitioned_clustered`
WHERE DATE(tpep_dropoff_datetime) BETWEEN '2024-03-01' AND '2024-03-15';

-- Question 9: Table scan check
SELECT COUNT(*) FROM `taxi-rides-ny.nytaxi.yellow_tripdata_non_partitioned`;
