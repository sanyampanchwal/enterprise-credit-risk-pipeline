import pandas as pd
from sqlalchemy import create_engine
import os
import time

USER = os.getenv('SNOWFLAKE_USER', 'your_username')
PASSWORD = os.getenv('SNOWFLAKE_PASSWORD', 'your_password')
ACCOUNT = os.getenv('SNOWFLAKE_ACCOUNT', 'your_account_identifier') 
DATABASE = 'CREDIT_RISK_DB'
SCHEMA = 'RAW_BRONZE'
WAREHOUSE = 'COMPUTE_WH'
ROLE = 'ACCOUNTADMIN' 

engine = create_engine(
    f'snowflake://{USER}:{PASSWORD}@{ACCOUNT}/'
    f'{DATABASE}/{SCHEMA}?warehouse={WAREHOUSE}&role={ROLE}'
)

# Mapping local CSV file paths to their target Snowflake table names
files_to_load = {
    'application_train.csv': 'raw_application',
    'bureau.csv': 'raw_bureau',
    'installments_payments.csv': 'raw_installments'
}

def load_data_to_snowflake():
    print(f"--- Starting ELT Pipeline to {DATABASE}.{SCHEMA} ---")
    start_time = time.time()
    
    for file_path, table_name in files_to_load.items():
        print(f"\n[Ingesting]: {file_path} -> {table_name}")
        chunk_size = 100000 
        
        try:
            #  Extract and Load 
            for i, chunk in enumerate(pd.read_csv(file_path, chunksize=chunk_size)):    
                # If it's the first chunk, replace the table. If it's chunk 2+, append to it.
                if_exists_behavior = 'replace' if i == 0 else 'append'
                
                # Push to Snowflake
                chunk.to_sql(
                    name=table_name.lower(),
                    con=engine,
                    index=False,
                    if_exists=if_exists_behavior,
                    method='multi' # Enables fast bulk inserts rather than row-by-row
                )
                print(f"  -> Loaded chunk {i + 1} ({len(chunk)} rows)")
                
            print(f"[Success]: Finished loading {table_name}")
            
        except Exception as e:
            print(f"[Error] Failed to load {file_path}: {str(e)}")

    end_time = time.time()
    print(f"\n--- Pipeline Complete in {round(end_time - start_time, 2)} seconds ---")

if __name__ == "__main__":
    load_data_to_snowflake()