import sqlite3
import os

db_path = os.path.join('instance', 'parksmart.db')
output_path = 'parksmart_dump.sql'

if not os.path.exists(db_path):
    print(f"Error: Database not found at {db_path}")
else:
    # Connect to the database
    conn = sqlite3.connect(db_path)
    
    # Open the output file
    with open(output_path, 'w', encoding='utf-8') as f:
        # Iterate over the dump
        for line in conn.iterdump():
            f.write('%s\n' % line)
    
    conn.close()
    print(f"✅ Success! Database has been exported to: {os.path.abspath(output_path)}")
