"""Download every Austin 311 request created in 2025 from the City of Austin open data portal."""
import subprocess, urllib.parse
from pathlib import Path

url = "https://data.austintexas.gov/resource/xwdj-i9he.csv"
params = {
    "$select": "sr_number,sr_type_desc,sr_department_desc,sr_method_received_desc,"
               "sr_status_desc,sr_created_date,sr_closed_date,sr_location_council_district",
    "$where": "sr_created_date between '2025-01-01T00:00:00' and '2025-12-31T23:59:59'",
    "$order": "sr_number",
    "$limit": 500000,
}
out = Path(__file__).parent / "data" / "austin311_2025.csv"
out.parent.mkdir(exist_ok=True)
subprocess.run(["curl", "--fail", "-sS", "-o", str(out), url + "?" + urllib.parse.urlencode(params)], check=True)
print(f"saved {out.name}: {out.stat().st_size / 1e6:.1f} MB")
