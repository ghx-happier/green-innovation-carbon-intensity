# -*- coding: utf-8 -*-
"""Scenario 5: optimize the 2060 GTI allocation (S3 budget) by sector via SLSQP."""

from pathlib import Path

import numpy as np
import pandas as pd
from scipy.optimize import minimize

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
DATA_PATH = DATA_DIR / "data_bound_S5.xlsx"
OUT_PATH = DATA_DIR / "S5_opt_results.xlsx"

df = pd.read_excel(DATA_PATH)

coef_ind = {"b12": -0.003, "b14": -0.008, "b15": -0.001, "b24": -0.015, "b25": -0.023, "b45": 0.032}
coef_pow = {"b12": 0.006, "b14": -0.008, "b15": -0.002, "b24": -0.027, "b25": -0.037, "b45": -0.009}


def objective(x, b):
    ln1, ln2, ln4, ln5 = [np.log1p(max(0, v)) for v in x]
    val = (b["b12"] * ln1 * ln2 + b["b14"] * ln1 * ln4 + b["b15"] * ln1 * ln5 +
           b["b24"] * ln2 * ln4 + b["b25"] * ln2 * ln5 + b["b45"] * ln4 * ln5)
    return val * 10000.0


results = []
for _, row in df.iterrows():
    total_budget = row["S3_GTI"]
    if pd.isna(total_budget) or total_budget <= 0.001:
        continue

    bnds = (
        (row["lb_val_GTI1"], row["ub_val_GTI1"]),
        (row["lb_val_GTI2"], row["ub_val_GTI2"]),
        (row["lb_val_GTI4"], row["ub_val_GTI4"]),
        (row["lb_val_GTI5"], row["ub_val_GTI5"]),
    )
    cons = ({"type": "eq", "fun": lambda x: sum(x) - total_budget},)

    x0_base = np.array([row["S1_GTI1"], row["S1_GTI2"], row["S1_GTI4"], row["S1_GTI5"]])
    x0_ub = np.array([bnd[1] for bnd in bnds])
    x0_2 = np.array([bnds[0][0], total_budget - bnds[0][0] - bnds[2][0] - bnds[3][0], bnds[2][0], bnds[3][0]])
    x0_2[1] = min(x0_2[1], bnds[1][1])

    best_ind = best_pow = None
    for x0 in [x0_base, x0_ub, x0_2]:
        x0 = np.clip(x0, [b[0] for b in bnds], [b[1] for b in bnds])
        res_i = minimize(objective, x0, args=(coef_ind,), method="SLSQP",
                         bounds=bnds, constraints=cons, options={"ftol": 1e-10, "maxiter": 1000})
        res_p = minimize(objective, x0, args=(coef_pow,), method="SLSQP",
                         bounds=bnds, constraints=cons, options={"ftol": 1e-10, "maxiter": 1000})
        if best_ind is None or res_i.fun < best_ind.fun:
            best_ind = res_i
        if best_pow is None or res_p.fun < best_pow.fun:
            best_pow = res_p

    results.append({
        "code": row["code"], "province": row["province"],
        "S5_GTI1_ind": best_ind.x[0], "S5_GTI2_ind": best_ind.x[1],
        "S5_GTI4_ind": best_ind.x[2], "S5_GTI5_ind": best_ind.x[3],
        "S5_GTI1_pow": best_pow.x[0], "S5_GTI2_pow": best_pow.x[1],
        "S5_GTI4_pow": best_pow.x[2], "S5_GTI5_pow": best_pow.x[3],
    })

df_res = pd.DataFrame(results)
df_res.to_excel(OUT_PATH, index=False)

bj_old = df[df["code"] == 110000].iloc[0]
bj_new = df_res[df_res["code"] == 110000].iloc[0]
print("=== Beijing Industry: before vs after ===")
print(f"Baseline (S1): fossil {bj_old['S1_GTI1']:.0f}, conservation {bj_old['S1_GTI2']:.0f}, "
      f"storage {bj_old['S1_GTI4']:.0f}, CCUS {bj_old['S1_GTI5']:.0f}")
print(f"Optimized (S5): fossil {bj_new['S5_GTI1_ind']:.0f}, conservation {bj_new['S5_GTI2_ind']:.0f}, "
      f"storage {bj_new['S5_GTI4_ind']:.0f}, CCUS {bj_new['S5_GTI5_ind']:.0f}")
print("Saved:", OUT_PATH)
