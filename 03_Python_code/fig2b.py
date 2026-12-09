# -*- coding: utf-8 -*-
"""GTI dot plot by province - four technology categories."""

import os
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib
import matplotlib.pyplot as plt
import matplotlib.colors as mcolors
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.ticker import FuncFormatter

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "01_data"
OUT_DIR = ROOT / "04_figures"
DATA_PATH = DATA_DIR / "data-GTI.xlsx"

matplotlib.rcParams.update({
    "font.family": "Times New Roman",
    "font.size": 18,
    "axes.titlesize": 18,
    "axes.labelsize": 18,
    "xtick.labelsize": 18,
    "ytick.labelsize": 18,
    "axes.unicode_minus": False,
    "font.weight": "normal",
    "axes.titleweight": "normal",
    "axes.labelweight": "normal",
})

# Province code -> English name
CODE_EN = {
    110000: "Beijing",           120000: "Tianjin",          130000: "Hebei",
    140000: "Shanxi",            150000: "Inner Mongolia",   210000: "Liaoning",
    220000: "Jilin",             230000: "Heilongjiang",     310000: "Shanghai",
    320000: "Jiangsu",           330000: "Zhejiang",         340000: "Anhui",
    350000: "Fujian",            360000: "Jiangxi",          370000: "Shandong",
    410000: "Henan",             420000: "Hubei",            430000: "Hunan",
    440000: "Guangdong",         450000: "Guangxi",          460000: "Hainan",
    500000: "Chongqing",         510000: "Sichuan",          520000: "Guizhou",
    530000: "Yunnan",            540000: "Tibet",            610000: "Shaanxi",
    620000: "Gansu",             630000: "Qinghai",          640000: "Ningxia",
    650000: "Xinjiang",
}

df_raw = pd.read_excel(DATA_PATH)
df_raw.columns = df_raw.columns.str.strip()
df = df_raw[df_raw["year"].between(2004, 2024)].copy()
df["prov_en"] = df["code"].map(CODE_EN).fillna(df["code"].astype(str))

_codes = sorted(df["code"].unique())
prov_order = [CODE_EN.get(c, str(c)) for c in _codes]
prov_idx = {p: i for i, p in enumerate(prov_order)}
N_PROV = len(prov_order)
YEARS = sorted(df["year"].unique())

SECTORS = [
    ("Fossil-energy decarbonization",    "#DDF0C9", "#3C842A", "Fossil-energy decarbonization"),
    ("Energy conservation and recovery", "#C9E6F2", "#287EAD", "Energy conservation and recovery"),
    ("Energy storage technologies",     "#F0DFC9", "#F28E1C", "Energy storage technologies"),
    ("CCUS",                            "#fce4ec", "#c2185b", "CCUS"),
]


def get_cmap(light, dark):
    return LinearSegmentedColormap.from_list("", [light, dark])


def yr_color(cmap, year):
    t = (year - min(YEARS)) / (max(YEARS) - min(YEARS))
    return cmap(t)


def format_xtick(x, pos):
    if abs(x - round(x)) < 1e-6:
        return str(int(round(x)))
    return f"{x:.1f}"


# X ticks in raw counts; divided by SCALE for display (thousands)
XTICKS_CONFIG = {
    0: [0, 600, 1200, 1800, 2400],
    1: [0, 4000, 8000, 12000, 16000],
    2: [0, 3000, 6000, 9000, 12000],
    3: [0, 200, 400, 600],
}
SCALE = 1000.0

fig_h = max(14, N_PROV * 0.55 + 5)
fig = plt.figure(figsize=(20, fig_h), facecolor="white")

N_PANEL = len(SECTORS)
gs = fig.add_gridspec(1, N_PANEL, left=0.13, right=0.98, top=0.93, bottom=0.18, wspace=0.10)
axes = [fig.add_subplot(gs[0, i]) for i in range(N_PANEL)]

for ax_i, (sector, light, dark, title) in enumerate(SECTORS):
    ax = axes[ax_i]
    cmap = get_cmap(light, dark)
    ax.set_facecolor("white")

    sub = df[["year", "prov_en", sector]].dropna()
    for prov in prov_order:
        pdata = sub[sub["prov_en"] == prov].sort_values("year")
        y_pos = prov_idx[prov]
        for _, row in pdata.iterrows():
            c = yr_color(cmap, int(row["year"]))
            ax.scatter(row[sector] / SCALE, y_pos, color=c, s=80, marker="o",
                       linewidths=0, zorder=3, alpha=0.95)

    med_2024 = df.loc[df["year"] == 2024, sector].median() / SCALE
    med_color = cmap(1.0)
    ax.axvline(med_2024, color=med_color, lw=1.8, linestyle="--", zorder=5, alpha=0.85)

    data_min = df[sector].min() / SCALE
    data_max = df[sector].max() / SCALE
    fixed_ticks = [t / SCALE for t in XTICKS_CONFIG[ax_i]]
    pad = 0.03 * abs(data_max - data_min)
    x_min_display = min(min(fixed_ticks), data_min) - pad
    x_max_display = max(max(fixed_ticks), data_max) + pad

    ax.set_xlim(x_min_display, x_max_display)
    ax.set_ylim(-0.6, N_PROV - 0.4)
    ax.invert_yaxis()

    for spine in ax.spines.values():
        spine.set_visible(True)
        spine.set_linewidth(0.9)
        spine.set_color("#333333")

    ax.tick_params(left=False, labelsize=18)
    ax.set_xlabel("")
    ax.set_yticks([])
    ax.set_xticks(fixed_ticks)
    ax.xaxis.set_major_formatter(FuncFormatter(format_xtick))
    ax.set_title(title, fontsize=18, fontfamily="Times New Roman", pad=12)

    cb_ax = ax.inset_axes([0.05, -0.10, 0.90, 0.022])
    norm = mcolors.Normalize(vmin=min(YEARS), vmax=max(YEARS))
    sm = plt.cm.ScalarMappable(cmap=cmap, norm=norm)
    sm.set_array([])
    cb = fig.colorbar(sm, cax=cb_ax, orientation="horizontal")
    cb_ticks = [2004, 2010, 2017, 2024]
    cb_ticks = [t for t in cb_ticks if min(YEARS) <= t <= max(YEARS)]
    cb.set_ticks(cb_ticks)
    cb.ax.tick_params(labelsize=18)
    cb.ax.set_xlabel("")

gs_pos = gs[0, 0].get_position(fig)
prov_ax = fig.add_axes([0.0, gs_pos.y0, gs_pos.x0 - 0.008, gs_pos.height])
prov_ax.set_xlim(0, 1)
prov_ax.set_ylim(-0.6, N_PROV - 0.4)
prov_ax.invert_yaxis()
prov_ax.axis("off")

for prov in prov_order:
    y = prov_idx[prov]
    prov_ax.text(1.0, y, prov, ha="right", va="center",
                 fontsize=16, fontfamily="Times New Roman")

prov_ax_pos = prov_ax.get_position()
year_x = prov_ax_pos.x0 + prov_ax_pos.width
fig.text(year_x, 0.11, "Year", ha="right", va="center",
         fontsize=18, fontfamily="Times New Roman")

os.makedirs(OUT_DIR, exist_ok=True)
out_png = OUT_DIR / "fig1c.png"
out_pdf = OUT_DIR / "fig1c.pdf"
plt.savefig(out_png, dpi=200, bbox_inches="tight", facecolor="white")
plt.savefig(out_pdf, dpi=200, bbox_inches="tight", facecolor="white")
print("Saved:", out_png)
print("Saved:", out_pdf)
