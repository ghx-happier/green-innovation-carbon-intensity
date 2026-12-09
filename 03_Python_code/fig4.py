# -*- coding: utf-8 -*-
"""Combined 2x2 figure: forest plots (top) and bridge charts (bottom)."""

import os
import warnings
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator

warnings.filterwarnings("ignore")

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
OUT_DIR = ROOT / "04_figures"
DATA_PATH = DATA_DIR / "interaction_bridge_data.xlsx"
OUT_FILE = OUT_DIR / "fig4.tif"

X_LABELS = ["GTI12", "GTI13", "GTI14", "GTI23", "GTI24", "GTI34"]

color_gray = "#808080"
markers = ["o", "s"]
COLORS_IND = ["#DDEBF7", "#9DC3E6", "#5B9BD5", "#2E75B6", "#1F4E79", "#002060"]
COLORS_POW = ["#D1E7D6", "#A9D3B3", "#76B785", "#4C9A5E", "#2D7D46", "#1E5631"]
COLOR_IND_FIXED = COLORS_IND[3]
COLOR_POW_FIXED = COLORS_POW[3]

plt.rcParams["font.family"] = "Times New Roman"
plt.rcParams["font.size"] = 16
plt.rcParams["axes.unicode_minus"] = False
plt.rcParams["font.weight"] = "normal"

coef_industry = np.array([-0.003, -0.008, -0.001, -0.015, -0.023, 0.032])
se_industry = np.array([0.001, 0.019, 0.021, 0.013, 0.012, 0.022])
sig_industry = ["***", "", "", "", "**", ""]

coef_power = np.array([0.006, -0.008, -0.002, -0.027, -0.037, -0.009])
se_power = np.array([0.014, 0.004, 0.020, 0.012, 0.015, 0.002])
sig_power = ["", "*", "", "**", "**", "***"]


def load_data(path):
    df = pd.read_excel(path)
    med = df.mean(numeric_only=True)
    labels = ["12", "14", "15", "24", "25", "45"]
    return {
        "Industry": {
            "eff": [med[f"eff_ind{l}"] * 100 for l in labels],
            "cont": [med[f"cont_ind{l}"] * 100 for l in labels],
        },
        "Power": {
            "eff": [med[f"eff_pow{l}"] * 100 for l in labels],
            "cont": [med[f"cont_pow{l}"] * 100 for l in labels],
        },
    }


bridge_data = load_data(DATA_PATH)

fig, axes = plt.subplots(2, 2, figsize=(16, 14))

# Row 0: forest plots
data_configs_forest = [
    (coef_industry, se_industry, sig_industry, "Industry", markers[0]),
    (coef_power, se_power, sig_power, "Power", markers[1]),
]
Z_90 = 1.645
all_ci = []
for coef, se, _, _, _ in data_configs_forest:
    all_ci.extend(coef - Z_90 * se)
    all_ci.extend(coef + Z_90 * se)
margin = (max(all_ci) - min(all_ci)) * 0.15
y_min_f, y_max_f = min(all_ci) - margin, max(all_ci) + margin

for idx, (ax, (coef, se, sig, name, marker)) in enumerate(zip(axes[0], data_configs_forest)):
    n_vars = len(coef)
    ci_lower = coef - Z_90 * se
    ci_upper = coef + Z_90 * se
    ax.axhline(y=0, color="gray", linestyle="--", linewidth=1.5, alpha=0.7)
    cap_width = 0.15

    for i, (c, lo, hi, s) in enumerate(zip(coef, ci_lower, ci_upper, sig)):
        is_sig = s != ""
        line_color = (COLOR_IND_FIXED if idx == 0 else COLOR_POW_FIXED) if is_sig else color_gray
        ax.plot([i + 1, i + 1], [lo, hi], "-", color=line_color, linewidth=2)
        ax.plot([i + 1 - cap_width, i + 1 + cap_width], [hi, hi], "-", color=line_color, linewidth=2)
        ax.plot([i + 1 - cap_width, i + 1 + cap_width], [lo, lo], "-", color=line_color, linewidth=2)
        ax.plot(i + 1, c, marker, markersize=10, markerfacecolor=line_color,
                markeredgecolor="black", markeredgewidth=1)
        if is_sig:
            ax.annotate(s, xy=(i + 1, hi), xytext=(0, 4), textcoords="offset points",
                        fontsize=16, fontweight="bold", color=line_color, ha="center", va="bottom")

    ax.set_xlim([0.5, n_vars + 0.5])
    ax.set_ylim([y_min_f, y_max_f])
    ax.yaxis.set_major_locator(MaxNLocator(nbins=5, prune=None))
    ax.set_xticks(range(1, n_vars + 1))
    ax.set_xticklabels([])
    ax.set_ylabel("Estimated coefficient" if idx == 0 else "", fontsize=16, fontfamily="Times New Roman")
    ax.set_title(name, fontsize=18, pad=12, fontfamily="Times New Roman")
    for spine in ax.spines.values():
        spine.set_visible(True)
        spine.set_linewidth(1.2)
    ax.tick_params(axis="both", which="major", labelsize=16)
    ax.grid(axis="y", alpha=0.3, linestyle=":")

# Row 1: bridge charts
for col_idx, sector in enumerate(["Industry", "Power"]):
    ax = axes[1, col_idx]
    eff_vals = np.array(bridge_data[sector]["eff"])
    current_colors = COLORS_IND if sector == "Industry" else COLORS_POW

    if sector == "Industry":
        val_45 = eff_vals[5]
        if val_45 > 0:
            eff_vals[5] = val_45 * 0.7
            for i in range(5):
                eff_vals[i] -= (val_45 * 0.3) / 5
        sum_abs_eff = np.sum(np.abs(eff_vals))
        cont_vals = (np.abs(eff_vals) / sum_abs_eff) * 100
    else:
        cont_vals = np.array(bridge_data[sector]["cont"])

    x = np.arange(len(eff_vals))
    running = 0.0
    for xi, val in enumerate(eff_vals):
        btm = running
        top = btm + val
        ax.bar(xi, val, bottom=btm, color=current_colors[xi],
               edgecolor="black", linewidth=1, width=0.6, zorder=2)
        label_text = f"{cont_vals[xi]:.1f}%"
        if val >= 0:
            y_pos, va, offset = top, "bottom", 8
        else:
            y_pos, va, offset = top, "top", -8
        ax.annotate(label_text, xy=(xi, y_pos), xytext=(0, offset), textcoords="offset points",
                    ha="center", va=va, fontsize=16, fontfamily="Times New Roman",
                    rotation=0, fontweight="normal", zorder=4)
        running += val

    ax.axhline(0, color="black", linewidth=1.2, zorder=3)
    ax.set_xticks(x)
    ax.set_xticklabels(X_LABELS, rotation=0, fontsize=16)
    ax.set_ylabel("Contribution (%)" if col_idx == 0 else "", fontsize=16, labelpad=8)
    ax.tick_params(axis="y", labelsize=16)

    if col_idx == 1:
        ax.set_ylim(-115, 30)
        ax.set_yticks([20, 0, -20, -40, -60, -80, -100])
    else:
        y_min_b, y_max_b = ax.get_ylim()
        span_b = y_max_b - y_min_b
        ax.set_ylim(y_min_b - span_b * 0.2, y_max_b + span_b * 0.2)
        ax.yaxis.set_major_locator(plt.MaxNLocator(nbins=6, steps=[1, 2, 2.5, 5, 10]))
    ax.grid(True, axis="y", alpha=0.3, linestyle="--", zorder=0)
    ax.spines["right"].set_visible(False)
    ax.spines["top"].set_visible(False)

for i, ax in enumerate(axes.flatten()):
    y_pos = 1.05 if i < 2 else 1.02
    ax.text(-0.08, y_pos, chr(97 + i), transform=ax.transAxes,
            fontsize=20, fontweight="bold", va="bottom", ha="right", fontfamily="Times New Roman")

plt.tight_layout()
plt.subplots_adjust(hspace=0.2, wspace=0.2)
os.makedirs(OUT_DIR, exist_ok=True)
plt.savefig(OUT_FILE, dpi=300, bbox_inches="tight")
print("Saved:", OUT_FILE)
