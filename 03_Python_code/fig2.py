# -*- coding: utf-8 -*-
"""Province-level carbon intensity (2x4 panels): Industry and Power, 2004/2010/2018/2024."""

import io
import os
from pathlib import Path

import numpy as np
import pandas as pd
from PIL import Image
from matplotlib.colors import LinearSegmentedColormap, Normalize
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
DATA = DATA_DIR / "fig2_CEI.xlsx"
SHEET = 0  # first worksheet (original data)
OUT_DIR = Path(os.environ.get("FIG_OUT_DIR", str(ROOT / "04_figures")))
PREFIX = "fig2"

CMAP = LinearSegmentedColormap.from_list(
    "blue_green_yellow_pink",
    ["#2C7BB6", "#57C4A5", "#A6D96A", "#FDDD6B", "#F7A8B8", "#EF7FA0"],
    N=256)
GREY = "#808080"
BAR_H = 0.72

# Province code -> English name
CODE_EN = {
    110000: "Beijing", 120000: "Tianjin", 130000: "Hebei", 140000: "Shanxi",
    150000: "Inner Mongolia", 210000: "Liaoning", 220000: "Jilin",
    230000: "Heilongjiang", 310000: "Shanghai", 320000: "Jiangsu",
    330000: "Zhejiang", 340000: "Anhui", 350000: "Fujian", 360000: "Jiangxi",
    370000: "Shandong", 410000: "Henan", 420000: "Hubei", 430000: "Hunan",
    440000: "Guangdong", 450000: "Guangxi", 460000: "Hainan", 500000: "Chongqing",
    510000: "Sichuan", 520000: "Guizhou", 530000: "Yunnan", 540000: "Tibet",
    610000: "Shaanxi", 620000: "Gansu", 630000: "Qinghai", 640000: "Ningxia",
    650000: "Xinjiang",
}

plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Times New Roman"],
    "font.size": 20,
    "mathtext.default": "regular",
    "axes.linewidth": 0.8,
    "xtick.direction": "out",
    "ytick.direction": "out",
})

df = pd.read_excel(DATA, sheet_name=SHEET)
df = df[df["code"].isin(CODE_EN)].copy()
df["name"] = df["code"].map(CODE_EN)

YEARS = [2004, 2010, 2018, 2024]
df_plot = df[df["year"].isin(YEARS)].copy()
df_plot = df_plot.dropna(subset=["name"]).drop_duplicates(subset=["year", "name"])
prov_order = sorted(df_plot["name"].unique())

vmin_global = min(df_plot["CEI_industry"].min(), df_plot["CEI_power"].min())
vmax_global = max(df_plot["CEI_industry"].max(), df_plot["CEI_power"].max())
norm_global = Normalize(vmin=vmin_global, vmax=vmax_global)

fig, axes = plt.subplots(2, 4, figsize=(26, 20))
panel_letters = [["a", "b", "c", "d"], ["e", "f", "g", "h"]]
cols = ["CEI_industry", "CEI_power"]

for row_idx in range(2):
    col_name = cols[row_idx]
    for col_idx, year in enumerate(YEARS):
        ax = axes[row_idx, col_idx]
        d_year = df_plot[df_plot["year"] == year].set_index("name")
        d_year = d_year.reindex(prov_order).reset_index()

        y = np.arange(len(prov_order))
        values = d_year[col_name].values
        colors = CMAP(norm_global(values))

        if not np.all(np.isnan(values)):
            mean_val = np.nanmean(values)
            ax.axvline(mean_val, color=GREY, lw=1.5, ls="--", zorder=1)

        ax.barh(y, values, height=BAR_H, color=colors, edgecolor="none", zorder=2)

        max_val = np.nanmax(values) if not np.all(np.isnan(values)) else 1.0
        for yi, v in zip(y, values):
            if pd.notna(v):
                ax.text(v + max_val * 0.02, yi, f"{v:.2f}",
                        va="center", ha="left", fontsize=20, zorder=3)

        ax.set_yticks(y)
        if col_idx == 0:
            ax.set_yticklabels(prov_order, fontsize=20)
        else:
            ax.set_yticklabels([])
        ax.tick_params(axis="y", length=0)
        ax.invert_yaxis()

        x_max = max_val * 1.25
        ax.set_xlim(0, x_max)
        xticks = np.linspace(0, x_max, 5)
        ax.set_xticks(xticks)
        labels = [f"{t:.1f}" for t in xticks] if x_max > 2.0 else [f"{t:.2f}" for t in xticks]
        ax.set_xticklabels(labels, fontsize=20)
        ax.tick_params(axis="x", length=4)

        for s in ax.spines.values():
            s.set_visible(True)
            s.set_linewidth(0.8)

        if row_idx == 0:
            ax.set_title(f"{year}", fontsize=20, pad=20)

        ax.text(-0.08, 1.05, panel_letters[row_idx][col_idx],
                transform=ax.transAxes, fontsize=20, fontweight="bold",
                va="bottom", ha="right")

plt.subplots_adjust(left=0.08, bottom=0.12, right=0.98, top=0.92, wspace=0.15, hspace=0.15)

cax = fig.add_axes([0.35, 0.05, 0.30, 0.015])
sm = plt.cm.ScalarMappable(cmap=CMAP, norm=norm_global)
cb = fig.colorbar(sm, cax=cax, orientation="horizontal")
cb.set_ticks([vmin_global, vmax_global])
cb.set_ticklabels([f"{vmin_global:.2f}", f"{vmax_global:.2f}"])
cb.ax.tick_params(labelsize=20, length=4, pad=4)
cb.ax.set_title("Carbon intensity", fontsize=20, pad=10)
cb.outline.set_linewidth(0.8)

os.makedirs(OUT_DIR, exist_ok=True)
buf = io.BytesIO()
fig.savefig(buf, format="png", dpi=300, facecolor="white", bbox_inches="tight")
buf.seek(0)
tif_path = OUT_DIR / f"{PREFIX}.tif"
Image.open(buf).convert("RGB").save(tif_path, format="TIFF", dpi=(300, 300), compression="tiff_lzw")
print("saved:", tif_path)
