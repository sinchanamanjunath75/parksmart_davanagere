import sqlite3
import os

# Path to the database
db_path = os.path.join('instance', 'parksmart.db')

if not os.path.exists(db_path):
    print(f"Error: Database not found at {db_path}")
else:
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()

    print("\n--- REGISTERED USERS ---")
    cursor.execute("SELECT id, username, email, is_admin FROM users")
    users = cursor.fetchall()
    for u in users:
        print(f"ID: {u[0]} | Name: {u[1]} | Email: {u[2]} | Admin: {'Yes' if u[3] else 'No'}")

    print("\n--- PARKSMART LOCALITIES (First 5) ---")
    cursor.execute("SELECT name, zone, address FROM locations LIMIT 5")
    locs = cursor.fetchall()
    for l in locs:
        print(f"Locality: {l[0]} | Zone: {l[1]} | Address: {l[2]}")

    print("\n--- BOOKING STATS ---")
    cursor.execute("SELECT count(*) FROM bookings")
    print(f"Total Bookings made: {cursor.fetchone()[0]}")

    conn.close()
    print("\n--- Check Complete ---")
