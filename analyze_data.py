import pandas as pd
import glob
import os

files = sorted(glob.glob('data/yellow_tripdata_2024-*.parquet'))

total_records = 0
distinct_pulocationids = set()
zero_fare_count = 0
vendor_ids_in_range = set()
records_in_range = 0

for f in files:
    print(f"Processing {f}...")
    df = pd.read_parquet(f, columns=['PULocationID', 'fare_amount', 'tpep_dropoff_datetime', 'VendorID'])
    
    total_records += len(df)
    distinct_pulocationids.update(df['PULocationID'].unique())
    zero_fare_count += len(df[df['fare_amount'] == 0])
    
    df['tpep_dropoff_datetime'] = pd.to_datetime(df['tpep_dropoff_datetime'])
    mask = (df['tpep_dropoff_datetime'] >= '2024-03-01') & (df['tpep_dropoff_datetime'] <= '2024-03-15 23:59:59')
    filtered_df = df[mask]
    vendor_ids_in_range.update(filtered_df['VendorID'].unique())
    records_in_range += len(filtered_df)
    
    del df # Free memory

print("\n--- Question 1: Counting records ---")
print(f"Total records: {total_records}")

print("\n--- Question 2: Data read estimation ---")
print(f"Distinct PULocationIDs: {len(distinct_pulocationids)}")
col_size_bytes = total_records * 8
print(f"Estimated bytes for PULocationID in materialized table: {col_size_bytes} bytes ({col_size_bytes / (1024*1024):.2f} MB)")

print("\n--- Question 4: Counting zero fare trips ---")
print(f"Records with fare_amount 0: {zero_fare_count}")

print("\n--- Question 6: Partition benefits ---")
print(f"Distinct VendorIDs in range: {vendor_ids_in_range}")
print(f"Records in range: {records_in_range}")
filtered_col_size_bytes = records_in_range * 8
print(f"Estimated bytes for VendorID in partitioned table (approx): {filtered_col_size_bytes} bytes ({filtered_col_size_bytes / (1024*1024):.2f} MB)")
