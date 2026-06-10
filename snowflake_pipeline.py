import os
import time
import pandas as pd
from sqlalchemy import create_engine
from snowflake.connector.pandas_tools import pd_writer
from dotenv import load_dotenv

# 1. Load the hidden credentials from the .env file
load_dotenv()

# 2. Assign variables securely
USER = os.getenv('SNOWFLAKE_USER')
PASSWORD = os.getenv('SNOWFLAKE_PASSWORD')
ACCOUNT = os.getenv('SNOWFLAKE_ACCOUNT') 
DATABASE = os.getenv('SNOWFLAKE_DATABASE')
SCHEMA = os.getenv('SNOWFLAKE_SCHEMA')
WAREHOUSE = os.getenv('SNOWFLAKE_WAREHOUSE')
ROLE = os.getenv('SNOWFLAKE_ROLE')


engine = create_engine(
    f'snowflake://{USER}:{PASSWORD}@{ACCOUNT}/'
    f'{DATABASE}/{SCHEMA}?warehouse={WAREHOUSE}&role={ROLE}'
)

# Mapping local CSV file paths to their target Snowflake table names
files_to_load = {
    'application_train.csv': 'raw_application',
    'bureau.csv': 'raw_bureau',
    'installments_payments.csv': 'raw_installments',
    'previous_application.csv': 'raw_previous_application'
}

def load_data_to_snowflake():
    print(f"--- Starting Secure ELT Pipeline to {DATABASE}.{SCHEMA} ---")
    start_time = time.time()
    
    for file_path, table_name in files_to_load.items():
        print(f"\n[Ingesting]: {file_path} -> {table_name}")
        
        # 250k chunk size for optimized bulk staging
        chunk_size = 250000 
        
        try:
            for i, chunk in enumerate(pd.read_csv(file_path, chunksize=chunk_size)):    
                
                # Replace table on the first chunk to generate DDL, append thereafter
                if_exists_behavior = 'replace' if i == 0 else 'append'
                
                # Push to Snowflake using pd_writer for massive performance gains
                chunk.to_sql(
                    name=table_name.lower(),
                    con=engine,
                    index=False,
                    if_exists=if_exists_behavior,
                    method=pd_writer 
                )
                print(f"  -> Loaded chunk {i + 1} ({len(chunk)} rows)")
                
            print(f"[Success]: Finished creating and loading {table_name}")
            
        except FileNotFoundError:
            print(f"[Error] Could not find the file: {file_path}. Ensure it is in the same directory.")
        except Exception as e:
            print(f"[Error] Failed to load {file_path}: {str(e)}")

    end_time = time.time()
    print(f"\n--- Pipeline Complete in {round(end_time - start_time, 2)} seconds ---")

if __name__ == "__main__":
    load_data_to_snowflake()