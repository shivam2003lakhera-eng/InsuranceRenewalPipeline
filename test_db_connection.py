
import pymysql
from dotenv import load_dotenv

from etl.config import (
    get_operational_db_config,
    get_reporting_db_config
)

load_dotenv()


def check_connection(config, label):
    try:
        connection = pymysql.connect(
            host=config.host,
            port=config.port,
            user=config.user,
            password=config.password,
            database=config.database,
            connect_timeout=5
        )

        with connection.cursor() as cursor:
            cursor.execute("SELECT DATABASE(), VERSION()")
            result = cursor.fetchone()

        print(f"\n[CONNECTED] {label}")
        print(f"Database: {result[0]}")
        print(f"MySQL Version: {result[1]}")

        connection.close()

    except Exception as error:
        print(f"\n[FAILED] {label}")
        print(f"Error: {error}")


if __name__ == "__main__":
    check_connection(
        get_operational_db_config(),
        "Operational Database"
    )

    check_connection(
        get_reporting_db_config(),
        "Reporting Database"
    )
