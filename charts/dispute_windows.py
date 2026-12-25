"""Draws dispute_windows.png from data/rules.csv. Needs matplotlib."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
GUIDE, SOURCE, INK, MUTED = "#eb6834", "#2a78d6", "#1f1f1f", "#6b6b6b"


def days(window):
    if not window:
        return None
    n, unit = window.split()
    return int(n) if unit == "days" else round(int(n) * 365 / 12)


with open(ROOT / "data" / "rules.csv") as f:
    rows = [r for r in csv.DictReader(f) if r["source_window"]]
rows.sort(key=lambda r: (days(r["source_window"]), -(days(r["guide_window"]) or 0), r["rule"]))

fig, ax = plt.subplots(figsize=(9, 5.4), dpi=160)
for i, r in enumerate(rows):
    for offset, key, color in ((-0.19, "guide_window", GUIDE), (0.19, "source_window", SOURCE)):
        d = days(r[key])
        if d:
            ax.barh(i + offset, d, height=0.34, color=color)
        ax.text((d or 0) + 4, i + offset, r[key] or "not stated", va="center", fontsize=9,
                color=INK if d else MUTED)

ax.set_yticks(range(len(rows)), [
    f'{r["retailer"]} {r["rule"].replace(" dispute window", "").replace("Dispute window", "")}'.strip() for r in rows
], fontsize=10, color=INK)
ax.invert_yaxis()
ax.set_xlim(0, 420)
ax.set_xticks([])
ax.tick_params(length=0)
for s in ax.spines.values():
    s.set_visible(False)
ax.legend(handles=[plt.Rectangle((0, 0), 1, 1, color=GUIDE), plt.Rectangle((0, 0), 1, 1, color=SOURCE)],
          labels=["Confido's public guide", "Retailer's own document"], frameon=False, fontsize=9,
          loc="upper right")
fig.suptitle("CVS gives brands 45 days to dispute. The guide says 90 days or 6 months.",
             x=0.01, ha="left", fontsize=13, fontweight="bold", color=INK)
ax.set_title("Time allowed to dispute a deduction, checked December 24, 2026", loc="left", fontsize=10,
             color=MUTED, x=-0.27)
fig.tight_layout()
fig.savefig(ROOT / "charts" / "dispute_windows.png")
