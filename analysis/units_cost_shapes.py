"""
Units cost-shape pass. Pulls the continuous cost columns and renders shape.
Each pull carries its OWN scope — NULL means different things per column, so we do
NOT pull all three with one blind SELECT and dropna globally.
"""
from harness import pull, shape

# --- acquisition_cost: every unit has one, no NULL expected. Pure shape. ---
acq = pull("SELECT acquisition_cost FROM units")
shape(acq["acquisition_cost"], name="acquisition_cost", log=True)

# --- refurb_cost: brief claims heavy-tailed by design (mostly-small, occasional-disaster).
#     This column tests that claim. Expect high skew -> auto picks ECDF. ---
ref = pull("SELECT refurb_cost FROM units")
shape(ref["refurb_cost"], name="refurb_cost", log=True)

# --- recovery_value: THE NULL-sensitive one. NULL = not-applicable (sold/unresolved),
#     0 = genuine write-off zero. Pull ONLY resolved-with-recovery units so the shape
#     describes actual recoveries, not a merge of three facts. NULLs studied separately
#     via the exit-type SQL, never silently folded in here. ---
rec = pull("""
    SELECT recovery_value
    FROM units
    WHERE recovery_value IS NOT NULL   -- excludes sold + unresolved; keeps genuine 0s
""")
shape(rec["recovery_value"], name="recovery_value_resolved_recovery_bearing", log=True)
