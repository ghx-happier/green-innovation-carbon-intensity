# -*- coding: utf-8 -*-
"""1x2 counterfactual CEI comparison: Industry and Power (2004-2024)."""

import os
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.ticker import FormatStrFormatter

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
OUT_DIR = ROOT / "04_figures"
DATA_PATH = DATA_DIR / "counterfactua1.xlsx"

plt.rcParams["axes.unicode_minus"] = False
plt.rcParams["font.size"] = 22
plt.rcParams["font.family"] = "sans-serif"
plt.rcParams["font.sans-serif"] = ["Arial", "Times New Roman"]

# The source is a province-year panel; aggregate to annual means.
df_raw = pd.read_excel(DATA_PATH)
df_all = df_raw.groupby("year", as_index=False).mean(numeric_only=True)
df_all = df_all[(df_all["year"] >= 2004) & (df_all["year"] <= 2024)].reset_index(drop=True)
years = df_all["year"].values.astype(int)

sectors = ["industry", "power"]
sector_labels = ["Industry", "Power"]
cei_map = {"industry": "CEI_industry", "power": "CEI_power"}
fcei_map = {"industry": "fCEI_industry", "power": "fCEI_power"}
effect_map = {"industry": "effect_industry", "power": "effect_power"}

rc_colors = [
    {"real": "#2E7D32", "cf": "#81C784", "fill": "#C8E6C9"},
    {"real": "#2166AC", "cf": "#92C5DE", "fill": "#D1E5F0"},
]

fig, axes = plt.subplots(1, 2, figsize=(14, 6.5))

for col_idx in range(2):
    ax = axes[col_idx]
    sector = sectors[col_idx]
    rc = rc_colors[col_idx]

    real_vals = df_all[cei_map[sector]].values
    cf_vals = df_all[fcei_map[sector]].values
    eff_vals = df_all[effect_map[sector]].values

    ax.plot(years, real_vals, "-", color=rc["real"], linewidth=2.0)
    ax.plot(years, cf_vals, "--", color=rc["cf"], linewidth=2.0)
    ax.fill_between(years, real_vals, cf_vals, alpha=0.3, color=rc["fill"], linewidth=0)

    mean_pct = np.nanmean(eff_vals) * 100
    ax.text(0.65, 0.75, f"Effect\n{abs(mean_pct):.1f}%",
            transform=ax.transAxes, fontsize=22, ha="center", va="center",
            fontfamily="Arial")

    ax.set_xlim(2004, 2024)
    xticks = [2004, 2008, 2012, 2016, 2020, 2024]
    ax.set_xticks(xticks)
    ax.set_xticklabels([str(x) for x in xticks], fontname="Arial", fontsize=18)

    y_min_data = np.nanmin(np.concatenate([real_vals, cf_vals]))
    y_max_data = np.nanmax(np.concatenate([real_vals, cf_vals]))
    if col_idx == 0:
        y_max_data = max(y_max_data, 1.60)
    y_margin = (y_max_data - y_min_data) * 0.05
    ax.set_ylim(y_min_data - y_margin, y_max_data + y_margin)
    ax.yaxis.set_major_formatter(FormatStrFormatter("%.2f"))

    if col_idx == 0:
        current_ticks = list(ax.get_yticks())
        current_ticks.append(1.60)
        y_bottom, y_top = ax.get_ylim()
        final_ticks = sorted(set([t for t in current_ticks if y_bottom <= t <= y_top]))
        ax.set_yticks(final_ticks)

    for lbl in ax.get_yticklabels():
        lbl.set_fontname("Arial")
        lbl.set_fontsize(18)

    if col_idx == 0:
        ax.set_ylabel("Carbon emission intensity", fontsize=22,
                      fontfamily="Arial", labelpad=10)
    ax.set_xlabel("Year", fontname="Arial", fontsize=22, labelpad=8)
    ax.set_title(sector_labels[col_idx], fontname="Arial", fontsize=22, pad=10)

    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.spines["left"].set_linewidth(1.0)
    ax.spines["bottom"].set_linewidth(1.0)
    ax.spines["left"].set_color("black")
    ax.spines["bottom"].set_color("black")
    ax.tick_params(axis="both", direction="in", length=4, width=1.0, labelsize=18)

legend_elements = [
    plt.Line2D([0], [0], color="#333333", linewidth=2.0, linestyle="-"),
    plt.Line2D([0], [0], color="#666666", linewidth=2.0, linestyle="--"),
]
fig.legend(legend_elements, ["With GTI", "Without GTI"],
           loc="lower center", ncol=2, fontsize=20, frameon=False,
           bbox_to_anchor=(0.5, 0.02), handlelength=2.0, handleheight=1.0,
           columnspacing=4.0, prop={"family": "Arial", "size": 20})

plt.subplots_adjust(left=0.08, bottom=0.18, right=0.98, top=0.90, wspace=0.20, hspace=0.3)

os.makedirs(OUT_DIR, exist_ok=True)
outpath_png = OUT_DIR / "fig3.png"
outpath_pdf = OUT_DIR / "fig3.pdf"
fig.savefig(outpath_png, dpi=300, bbox_inches="tight", facecolor="white")
fig.savefig(outpath_pdf, bbox_inches="tight", facecolor="white")
print("Saved PNG:", outpath_png)
print("Saved PDF:", outpath_pdf)
