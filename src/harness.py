"""
Distribution harness — renders shape from result sets, does not compute conclusions.
Truth lives in SQL; this is the higher-bandwidth channel into the eye.
Per-column NULL semantics are declared, never guessed — on this dataset a dropped
NULL can merge three different facts (see recovery_value). Do not add global dropna
or merge the separate column pulls: the separation is intentional.
"""
import os
import pandas as pd
import matplotlib
matplotlib.use("Agg")  # headless backend — renders to file, no GUI window needed
import matplotlib.pyplot as plt
import numpy as np
from sqlalchemy import create_engine

PLOT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "figures")
os.makedirs(PLOT_DIR, exist_ok=True)

# Connection reads from db/my.cnf (gitignored) — credentials never hardcoded, never committed.
def get_engine():
    return create_engine(
        "mysql+pymysql://",
        connect_args={"read_default_file": "db/my.cnf"}
    )

def pull(sql, engine=None):
    """Run SQL, return a DataFrame. The ONLY place data enters — via a query you can read."""
    engine = engine or get_engine()
    return pd.read_sql(sql, engine)

def shape(series, name=None, kind="auto", log=False, bins=60, fname=None):
    """
    Render one column's shape to a PNG in figures/.
    Reports NULL count explicitly (matplotlib drops NaN silently — the count is taken
    from the raw series BEFORE plotting, or the picture lies about completeness).
    kind='hist' | 'ecdf' | 'auto' (auto -> ecdf when skew is high; heavy tails break histograms).
    Returns a dict of the facts so the reading is grounded in numbers, not just the picture.
    """
    name = name or series.name
    n_total = len(series)
    n_null = series.isna().sum()
    s = series.dropna()          # local, for THIS column only — never global
    n_valid = len(s)

    skew = s.skew() if n_valid > 2 else 0
    if kind == "auto":
        kind = "ecdf" if abs(skew) > 2 else "hist"

    fig, ax = plt.subplots(figsize=(8, 4.5))
    if kind == "ecdf":
        x = np.sort(s.values)
        y = np.arange(1, len(x) + 1) / len(x)
        ax.plot(x, y, linewidth=1.5)
        ax.set_ylabel("cumulative fraction")
        if log: ax.set_xscale("log")
    else:
        ax.hist(s.values, bins=bins, edgecolor="none")
        ax.set_ylabel("count")
        if log: ax.set_xscale("log")

    q = s.quantile([0.5, 0.9, 0.99]) if n_valid else pd.Series()
    if n_valid:
        ax.axvline(q[0.5], color="crimson", linestyle="--", linewidth=1, label=f"median {q[0.5]:,.0f}")
        ax.legend(fontsize=8)

    subtitle = (f"n={n_valid:,} valid | {n_null:,} NULL ({100*n_null/n_total:.1f}%) | "
                f"skew={skew:.1f} | p90={q.get(0.9, float('nan')):,.0f} p99={q.get(0.99, float('nan')):,.0f}")
    ax.set_title(f"{name}\n{subtitle}", fontsize=10)
    ax.set_xlabel(name)
    plt.tight_layout()

    fname = fname or "".join(c if c.isalnum() else "_" for c in name)[:60] + ".png"
    path = os.path.join(PLOT_DIR, fname)
    plt.savefig(path, dpi=110)
    plt.close(fig)

    result = {"name": name, "n_valid": n_valid, "n_null": int(n_null),
              "skew": round(float(skew), 2), "median": float(q.get(0.5, float("nan"))),
              "p90": float(q.get(0.9, float("nan"))), "p99": float(q.get(0.99, float("nan"))),
              "saved": path}
    print(result)
    return result
