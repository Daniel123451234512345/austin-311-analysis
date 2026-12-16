# Who waits longest for Austin 311?

An analysis of every 311 (non-emergency) service request made in Austin in 2025, in SQL.

**Question:** Do some city council districts wait longer for the city to close their requests, and is that still true once you account for *what* they are asking for?

## Findings

**1. The naive answer says District 9 is the fastest.** Its median request closes in 0.82 days, against 1.69 days in District 10.

![Median days to close by district](charts/1_raw_wait.png)

**2. But that comparison is unfair.** A noise complaint typically closes in about 30 minutes. An abandoned vehicle report takes about 20 days. 21% of District 9's requests are noise or parking complaints, the highest share of any district.

![Median days to close by request type](charts/2_wait_by_type.png)

**3. Comparing like with like changes the answer.** For each request I asked: *did it take longer than the typical Austin request of the same type?* In a typical district the answer is yes about 50% of the time.

![Type-adjusted wait by district](charts/3_adjusted_wait.png)

- District 9 goes from "fastest" to slightly slower than typical (51.2%).
- District 8 goes from third slowest to fastest (45.3%).
- Districts 10 and 4 are the slowest both before and after adjusting.
- Districts 1, 4, 7, 9 and 10 are above 50% in both halves of the year, and Districts 2, 5 and 8 are below 50% in both. That includes District 9's flip (51.6% and 51.1%).

## Method

| File | What it does |
|---|---|
| `sql/01_clean.sql` | Drops duplicates, cancellations, requests outside a council district, and request types that auto-close (298,932 rows to 280,147) |
| `sql/02_raw_wait_by_district.sql` | Naive median wait per district |
| `sql/03_wait_by_request_type.sql` | Median and 90th percentile wait per request type |
| `sql/04_adjusted_wait_by_district.sql` | Compares each closed request to the citywide median for its type (66 types with 500+ requests, 265,304 requests) |
| `sql/05_does_it_hold_up.sql` | Repeats the comparison separately for Jan-Jun and Jul-Dec |
| `sql/06_why_district_9_looks_fast.sql` | Share of noise and parking requests per district |

## Limitations

- "Closed" means the ticket was closed. It does not prove the problem was fixed.
- The adjustment accounts for request type only, not staffing, geography, weather or severity.
- The differences are modest (45% to 53%) and descriptive. This does not show that the city treats any district unfairly.
- About 0.5% of requests were still open and are not in the wait times.
- The "slower than typical" measure says how often a district is slower, not by how much.

## Run it

```bash
python -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python download.py   # ~45 MB from the City of Austin open data portal
.venv/bin/python run.py
```

Data: [Austin 311 Public Data](https://data.austintexas.gov/d/xwdj-i9he), City of Austin. Downloaded December 2026; the city updates it, so numbers may shift slightly.

Tools: SQL (DuckDB), Python, matplotlib.
