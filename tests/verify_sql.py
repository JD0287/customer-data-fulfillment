"""Optional standard-library cross-check of SQL fixture, independent of R."""
import csv
import sqlite3
from collections import Counter
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
with (ROOT / 'data/customers.csv').open(newline='') as f:
    rows = list(csv.reader(f))[1:]
conn = sqlite3.connect(':memory:')
conn.execute('CREATE TABLE source_rows(row_id INTEGER, customer_id TEXT, region TEXT, status TEXT, consent TEXT)')
conn.executemany('INSERT INTO source_rows VALUES(?,?,?,?,?)', rows)
conn.execute('CREATE TABLE campaign(region TEXT)')
conn.execute("INSERT INTO campaign VALUES('IL')")
sql = (ROOT / 'sql/classify.sql').read_text()
for region, n, expected_ids in [('IL',500,range(101,601)),('WI',200,range(601,801))]:
    conn.execute('UPDATE campaign SET region=?',(region,))
    result = conn.execute(sql).fetchall()
    counts = Counter(r[3] for r in result)
    assert counts == dict(eligible=n,not_eligible=1000-n,missing_id=10,duplicate_id=10,invalid_region=10,invalid_status=10,invalid_consent=10), counts
    assert [(r[1],r[2]) for r in result if r[4]=='delivered'] == [(f'C{i:04}',region) for i in expected_ids]
    assert len(result)==1050 and len({r[0] for r in result})==1050
    print(region,dict(counts),'PASS')
conn.close()
