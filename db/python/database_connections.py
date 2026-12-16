"""
ReelDock database connections (MySQL + MongoDB).
Run from reeldock folder after: docker compose up -d
  pip install mysql-connector-python pymongo
  python db/python/database_connections.py
"""

import mysql.connector
from pymongo import MongoClient


def mysql_conn():
    return mysql.connector.connect(
        host="localhost",
        port=3308,
        user="reel_user",
        password="reel_bay_47",
        database="reeldock",
    )


def mongo_db():
    client = MongoClient("mongodb://localhost:27018")
    return client["reeldock_mongo"]


def main():
    cn = mysql_conn()
    cur = cn.cursor()
    cur.execute(
        "SELECT 'members' t, COUNT(*) n FROM members "
        "UNION ALL SELECT 'kits', COUNT(*) FROM kits "
        "UNION ALL SELECT 'loans', COUNT(*) FROM loans"
    )
    print("MySQL counts:")
    for row in cur.fetchall():
        print(" ", row)
    cur.close()
    cn.close()

    db = mongo_db()
    print("MongoDB counts:")
    print("  gear_notes", db.gear_notes.count_documents({}))
    print("  desk_events", db.desk_events.count_documents({}))


if __name__ == "__main__":
    main()
