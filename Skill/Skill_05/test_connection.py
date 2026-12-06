import psycopg2

try:
    connection = psycopg2.connect(
        host="localhost",
        database="Retail_ETL",
        user="postgres",
        password="password",
        port=5432
    )

    print("PostgreSQL connected successfully!")

    connection.close()

except Exception as e:
    print("Connection failed:", e)