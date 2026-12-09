# Replication code - Nature Climate Change submission

All paths are relative to this folder. Set this folder as the working directory before running.

## Python 3 (pandas, numpy, scipy, matplotlib, pillow, openpyxl)

| Script                  | Input                          | Output                                              |
| ----------------------- | ------------------------------ | --------------------------------------------------- |
| `fig2b.py`              | `data-GTI.xlsx`                | `figures/fig1c.png`, `figures/fig1c.pdf`            |
| `fig3.py`               | `fig2_CEI.xlsx`                | `figures/Fig1_CEI_2x4_global_colorbar.tif`          |
| `fig4.py`               | `counterfactua1.xlsx`          | `figures/fig.3_2sectors.png`, `.pdf`                |
| `FIG5.py`               | `interaction_bridge_data.xlsx` | `figures/Combined_2x2_FixedColor.tif`               |
| `fig6.py`               | `policy_effects_with_CI.xlsx`  | `figures/Fig7.tif`, `figures/Fig7_Source_Data.xlsx` |
| `Scenario2-optimize.py` | `data_bound.xlsx`              | `S2_opt_results.xlsx`                               |
| `Scenario5.py`          | `data_bound_S5.xlsx`           | `S5_opt_results.xlsx`                               |

Run each with `python <script>.py`. All seven scripts have been tested and run without errors.

## Stata (requires `reghdfe`, `eststo`, `esttab`)

Run `do do.do`. It reads `data.dta` and `data-scenario.dta` and imports
`S2_opt_results.xlsx` / `S5_opt_results.xlsx`.

Suggested order:

1. Run `Scenario2-optimize.py` and `Scenario5.py` (input files are provided).
2. Run `do do.do` from start to finish.

The do-file re-exports the boundary files at runtime; values match the provided ones.


