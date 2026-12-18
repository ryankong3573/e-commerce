import os
import snowflake.connector
from snowflake.connector.pandas_tools import write_pandas
import pandas as pd
from dotenv import load_dotenv


raw_dir = "/home/ryank/ecommerce/raw_data"
load_dotenv()  # reads the .env file
conn = snowflake.connector.connect(
    user=os.getenv("SNOWFLAKE_USER"),
    password=os.getenv("SNOWFLAKE_PASSWORD"),
    account=os.getenv("SNOWFLAKE_ACCOUNT"),
    warehouse=os.getenv("SNOWFLAKE_WAREHOUSE"),
    database=os.getenv("SNOWFLAKE_DATABASE"),
    schema=os.getenv("SNOWFLAKE_SCHEMA"),
    role=os.getenv("SNOWFLAKE_ROLE")
)

for name in os.listdir(raw_dir):
    if not name.endswith(".csv"):
        continue

    df = pd.read_csv(os.path.join(raw_dir, name))

    # Snowflake prefers UPPERCASE names
    df.columns = [col.upper() for col in df.columns]
    table_name = name.replace(".csv", "").upper()

    success, _, nrows, _ = write_pandas(
        conn,
        df,
        table_name=table_name,
        auto_create_table=True,
        overwrite=True,
        quote_identifiers=False,
    )
    print(f"{table_name}: {nrows} rows loaded" if success else f"{table_name}: FAILED")

conn.close()