"""Run every SQL file in order, print the results, and draw the three charts."""
from pathlib import Path
import duckdb
import matplotlib.pyplot as plt

here = Path(__file__).resolve().parent
import os; os.chdir(here)

con = duckdb.connect()
results = {}
for f in sorted(Path("sql").glob("*.sql")):
    rel = con.execute(f.read_text())
    if f.stem.startswith("01"):
        n = con.execute("SELECT count(*) FROM requests").fetchall()[0][0]
        print(f"\n== {f.name}\nclean requests: {n:,}")
        continue
    results[f.stem[:2]] = rel.df()
    print(f"\n== {f.name}")
    print(results[f.stem[:2]].to_string(index=False))

ORANGE, GREY, BLUE = "#BF5700", "#B9BEC4", "#2F5D8A"
plt.rcParams.update({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False,
                     "figure.dpi": 160, "savefig.bbox": "tight"})
Path("charts").mkdir(exist_ok=True)

# Chart 1: the naive answer
d = results["02"].sort_values("median_days")
fig, ax = plt.subplots(figsize=(8, 4.8))
bars = ax.barh("District " + d.district.astype(str), d.median_days,
               color=[ORANGE if x == 9 else GREY for x in d.district])
ax.bar_label(bars, labels=[f"{v:.2f}" for v in d.median_days], padding=4)
ax.set_xlabel("Median days to close a request")
ax.set_title("At first glance, District 9 looks like the fastest in Austin", loc="left", fontweight="bold")
fig.savefig("charts/1_raw_wait.png"); plt.close(fig)

# Chart 2: why that is misleading
t = results["03"].sort_values("median_days")
fig, ax = plt.subplots(figsize=(9, 7.5))
ax.barh(t.request_type, t.median_days, color=BLUE)
for i, v in enumerate(t.median_days):
    ax.text(v + 0.2, i, f"{v * 24:.1f} hrs" if v < 1 else f"{v:.1f} days", va="center", fontsize=9)
ax.set_xlim(0, t.median_days.max() * 1.2)
ax.set_xlabel("Median days to close (request types with 2,500+ requests)")
ax.set_title("...but a noise complaint and an abandoned car are very different jobs", loc="left", fontweight="bold")
fig.savefig("charts/2_wait_by_type.png"); plt.close(fig)

# Chart 3: the fair answer
a = results["04"].sort_values("pct_slower_than_typical")
diff = a.pct_slower_than_typical - 50
fig, ax = plt.subplots(figsize=(8, 4.8))
ax.barh("District " + a.district.astype(str), diff, left=50,
        color=[ORANGE if v > 0 else BLUE for v in diff])
ax.axvline(50, color="#333", linewidth=1)
for i, (v, dv) in enumerate(zip(a.pct_slower_than_typical, diff)):
    ax.text(v + (0.15 if dv > 0 else -0.15), i, f"{v:.1f}%", va="center",
            ha="left" if dv > 0 else "right", fontsize=10)
ax.set_xlim(43, 55)
ax.set_xlabel("% of requests that took longer than the citywide median for their type (50% = typical)")
ax.set_title("Comparing like with like, Districts 10 and 4 are slowest and 8 is fastest", loc="left", fontweight="bold")
fig.savefig("charts/3_adjusted_wait.png"); plt.close(fig)
print("\nsaved 3 charts to charts/")
