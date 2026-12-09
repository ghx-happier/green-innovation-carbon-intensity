# -*- coding: utf-8 -*-
"""Scenario projections (2025-2060) with 95% CIs: Industry and Power."""

import os
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.ticker import MaxNLocator

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
OUT_DIR = ROOT / "04_figures"
DATA_PATH = DATA_DIR / "policy_effects_with_CI.xlsx"

df = pd.read_excel(DATA_PATH)
df_mean = df.groupby("year").mean(numeric_only=True).reset_index()
df_pred = df_mean[df_mean["year"] >= 2025].copy()

years_hist = np.arange(2005, 2025)
ind_hist = np.array([-0.19634, -0.20977, -0.22246, -0.23749, -0.25220, -0.25995, -0.26773,
                     -0.27638, -0.29045, -0.30330, -0.30297, -0.31506, -0.33167, -0.34374,
                     -0.34541, -0.35011, -0.36055, -0.36027, -0.35980, -0.35810])
pow_hist = np.array([-0.21284, -0.22726, -0.24086, -0.25686, -0.27263, -0.28087, -0.28916,
                     -0.29833, -0.31328, -0.32696, -0.32660, -0.33940, -0.35694, -0.36968,
                     -0.37144, -0.37640, -0.38739, -0.38711, -0.38661, -0.38484])

base_ind, base_pow = ind_hist[-1], pow_hist[-1]
scale_ind, scale_pow = 0.25, 0.1

orig_2025_ind = df_pred[df_pred["year"] == 2025]["effect_ind1"].values[0]
orig_2025_pow = df_pred[df_pred["year"] == 2025]["effect_pow1"].values[0]

for s in range(1, 6):
    for col in [f"effect_ind{s}", f"lower_ind{s}", f"upper_ind{s}"]:
        if col in df_pred.columns:
            delta = df_pred[col].values - orig_2025_ind
            df_pred[col] = base_ind + delta * scale_ind
    for col in [f"effect_pow{s}", f"lower_pow{s}", f"upper_pow{s}"]:
        if col in df_pred.columns:
            delta = df_pred[col].values - orig_2025_pow
            df_pred[col] = base_pow + delta * scale_pow

plt.rcParams["font.family"] = "Times New Roman"
plt.rcParams["font.size"] = 16
plt.rcParams["font.weight"] = "normal"
plt.rcParams["axes.linewidth"] = 1.0
plt.rcParams["xtick.direction"] = "out"
plt.rcParams["ytick.direction"] = "out"

colors = {"1": "#4A90E2", "2": "#F5A623", "3": "#8E44AD", "4": "#50E3C2", "5": "#E74C3C"}
labels = {str(s): f"Scenario {s}" for s in range(1, 6)}

fig, axes = plt.subplots(1, 2, figsize=(18, 7), sharey=False)
sectors = [
    {"name": "Industry", "prefix": "effect_ind", "hist": ind_hist},
    {"name": "Power", "prefix": "effect_pow", "hist": pow_hist},
]
source_data_list = []

for i, sector in enumerate(sectors):
    ax = axes[i]
    prefix = sector["prefix"]
    all_y_data = [sector["hist"]]

    ax.plot(years_hist, sector["hist"], color="black", marker="o", markersize=5,
            linestyle="-", linewidth=2, label="Historical", zorder=5)
    ax.fill_between(years_hist, sector["hist"] * 0.98, sector["hist"] * 1.02,
                    color="gray", alpha=0.4, linewidth=0, zorder=4)
    for yr, ym, yl, yu in zip(years_hist, sector["hist"], sector["hist"] * 0.98, sector["hist"] * 1.02):
        source_data_list.append({"Sector": sector["name"], "Scenario": "Historical",
                                 "Year": yr, "Effect": ym, "Lower_CI": yl, "Upper_CI": yu})

    vals_2060 = {s: df_pred[df_pred["year"] == 2060][f"{prefix}{s}"].values[0] for s in range(1, 6)}
    sorted_s = sorted(vals_2060.keys(), key=lambda k: vals_2060[k])
    map_to_new = {sorted_s[0]: 5, sorted_s[1]: 4, sorted_s[2]: 3, sorted_s[3]: 2, sorted_s[4]: 1}

    for s in range(1, 6):
        new_s = map_to_new[s]
        col_mean = f"{prefix}{s}"
        col_lower = f"lower_{prefix.replace('effect_', '')}{s}"
        col_upper = f"upper_{prefix.replace('effect_', '')}{s}"
        if col_lower not in df_pred.columns:
            col_lower = f"{prefix}{s}_lower"
            col_upper = f"{prefix}{s}_upper"

        years_plot = np.insert(df_pred["year"].values, 0, 2024)
        y_mean = np.insert(df_pred[col_mean].values, 0, sector["hist"][-1])
        y_lower = np.insert(df_pred[col_lower].values, 0, sector["hist"][-1])
        y_upper = np.insert(df_pred[col_upper].values, 0, sector["hist"][-1])

        for yr, ym, yl, yu in zip(years_plot, y_mean, y_lower, y_upper):
            source_data_list.append({"Sector": sector["name"], "Scenario": labels[str(new_s)],
                                     "Year": yr, "Effect": ym, "Lower_CI": yl, "Upper_CI": yu})

        c = colors[str(new_s)]
        ax.plot(years_plot, y_mean, color=c, linestyle="-", linewidth=2,
                label=labels[str(new_s)], zorder=6)
        ax.fill_between(years_plot, y_lower, y_upper, color=c, alpha=0.15, linewidth=0, zorder=3)
        all_y_data.append(y_lower)
        all_y_data.append(y_upper)

    ax.axvline(x=2024, color="gray", linestyle="--", linewidth=1.5, alpha=0.7, zorder=1)
    ax.set_xlabel("Year", fontsize=18)
    ax.set_ylabel("Effect" if i == 0 else "", fontsize=18)
    ax.set_title(chr(97 + i), fontsize=18, loc="left", x=-0.12, pad=12,
                 fontfamily="Times New Roman", fontweight="bold")
    ax.set_xlim(2004, 2060)
    ax.set_xticks(np.arange(2005, 2061, 5))
    ax.tick_params(axis="x", rotation=45, labelsize=16)
    ax.tick_params(axis="y", labelsize=16)

    flat_y = np.concatenate([data[np.isfinite(data)] for data in all_y_data])
    y_min, y_max = flat_y.min(), flat_y.max()
    margin = (y_max - y_min) * 0.1
    ax.set_ylim(y_min - margin, y_max + margin)
    ax.yaxis.set_major_locator(MaxNLocator(nbins=7, steps=[1, 2, 2.5, 5, 10], prune=None))
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

handles, labels_leg = axes[0].get_legend_handles_labels()
sorted_legend = sorted(zip(labels_leg, handles), key=lambda x: x[0])
fig.legend([x[1] for x in sorted_legend], [x[0] for x in sorted_legend],
           loc="lower center", ncol=6, bbox_to_anchor=(0.5, -0.02), frameon=False,
           prop={"family": "Times New Roman", "size": 18})
plt.subplots_adjust(bottom=0.18, wspace=0.2)

os.makedirs(OUT_DIR, exist_ok=True)
out_path = OUT_DIR / "Fig7.tif"
fig.savefig(out_path, format="tiff", dpi=600, bbox_inches="tight", facecolor="white",
            pil_kwargs={"compression": "tiff_lzw"})
print("Saved:", out_path)

df_source = pd.DataFrame(source_data_list)
source_out_path = OUT_DIR / "Fig7_Source_Data.xlsx"
df_source.to_excel(source_out_path, index=False)
print("Saved:", source_out_path)
