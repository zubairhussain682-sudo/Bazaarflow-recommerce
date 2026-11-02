"""
Two plots for the revenue-efficiency familiarization pass.
Both render already-aggregated SQL results — no computation happens here.
Chosen because each finding is a SHAPE (a contrast, a ladder) rather than a set of
numbers a reader absorbs from a table.
"""
import matplotlib
matplotlib.use("Agg")            # headless: renders to file, no GUI needed
import matplotlib.pyplot as plt
import os
import os as _os, sys as _sys
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "..", "src"))
from harness import pull

PLOT_DIR = os.path.join(os.path.dirname(__file__), "..", "..", "figures")
os.makedirs(PLOT_DIR, exist_ok=True)

# --- Plot 1: capital burden by fate -------------------------------------------------
# The finding is a CONTRAST: dead units cost slightly LESS to acquire but consume ~3x the
# capital-time. Two measures side by side make the inversion visible; either alone hides it.
cap = pull("""
    SELECT
        CASE WHEN exit_type = 'sold' THEN 'sold'
             WHEN exit_type = 'abandoned_pre_listing' THEN 'abandoned\\npre-listing'
             ELSE 'dead stock' END                                AS fate,
        ROUND(AVG(acquisition_cost + refurb_cost), 0)             AS landed_cost,
        ROUND(AVG((acquisition_cost + refurb_cost)
                  * DATEDIFF(exit_date, acquired_date) / 7.0), 0) AS capital_weeks
    FROM units
    WHERE exit_date IS NOT NULL
    GROUP BY fate
""")

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.5))
ax1.bar(cap["fate"], cap["landed_cost"], color="#85B7EB")
ax1.set_title("What the unit cost\n(landed cost, ₹)", fontsize=11)
ax1.set_ylabel("₹ per unit")
ax2.bar(cap["fate"], cap["capital_weeks"], color="#eb6834")
ax2.set_title("What the unit consumed\n(capital tied up, ₹-weeks)", fontsize=11)
ax2.set_ylabel("₹-weeks per unit")
for ax in (ax1, ax2):
    ax.tick_params(axis="x", labelsize=9)
    ax.spines[["top", "right"]].set_visible(False)
fig.suptitle("Dead stock costs no more to buy — it costs far more to hold", fontsize=12)
plt.tight_layout()
plt.savefig(os.path.join(PLOT_DIR, "figure_04_capital_weeks_by_fate.png"), dpi=110)
plt.close(fig)

# --- Plot 2: recovery by exit route -------------------------------------------------
# The finding is a LADDER: four routes returning distinctly different fractions, with
# non-overlapping ranges. The error bars carry part of the evidence — tight, separated
# ranges are what make disposal route a real competence rather than a noisy label.
rec = pull("""
    SELECT
        exit_type,
        ROUND(100.0 * AVG(recovery_value)
              / AVG(acquisition_cost + refurb_cost), 1)  AS recovery_pct,
        ROUND(MIN(100.0 * recovery_value
              / NULLIF(acquisition_cost + refurb_cost, 0)), 1) AS min_pct,
        ROUND(MAX(100.0 * recovery_value
              / NULLIF(acquisition_cost + refurb_cost, 0)), 1) AS max_pct
    FROM units
    WHERE exit_type IS NOT NULL AND exit_type <> 'sold' AND recovery_value IS NOT NULL
    GROUP BY exit_type
    ORDER BY recovery_pct ASC
""")

fig, ax = plt.subplots(figsize=(9, 4))
y = range(len(rec))
lo = rec["recovery_pct"] - rec["min_pct"]
hi = rec["max_pct"] - rec["recovery_pct"]
ax.barh(y, rec["recovery_pct"], xerr=[lo, hi], color="#2a78d6",
        error_kw={"ecolor": "#888780", "capsize": 4, "lw": 1})
ax.set_yticks(list(y))
ax.set_yticklabels(rec["exit_type"], fontsize=10)
ax.set_xlabel("capital recovered (% of landed cost)")
ax.set_title("Disposal route decides how much capital survives", fontsize=12)
ax.spines[["top", "right"]].set_visible(False)
plt.tight_layout()
plt.savefig(os.path.join(PLOT_DIR, "figure_05_recovery_by_exit_route.png"), dpi=110)
plt.close(fig)

print("wrote figure_04_capital_weeks_by_fate.png and figure_05_recovery_by_exit_route.png")
