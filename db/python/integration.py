"""
Cross-database check: SQL kit tags that also have Mongo gear notes.
"""

from database_connections import mysql_conn, mongo_db


def main():
    cn = mysql_conn()
    cur = cn.cursor()
    cur.execute("SELECT tag, kind, status FROM kits ORDER BY id LIMIT 20")
    kits = cur.fetchall()
    cur.close()
    cn.close()

    db = mongo_db()
    print("kit_tag | sql_status | mongo_notes | avg_stars")
    for tag, kind, status in kits:
        notes = list(db.gear_notes.find({"kitTag": tag}))
        avg = round(sum(n["stars"] for n in notes) / len(notes), 2) if notes else None
        print(f"{tag} | {status} | {len(notes)} | {avg}")


if __name__ == "__main__":
    main()
