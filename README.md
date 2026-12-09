# green-innovation-carbon-intensity

Data and code for paper: Disparities in the low-carbon transition of China’s industrial and power
sectors: The role of energy-related technology innovations

## Repository layout

- `01_data/` - all input data and intermediate results
- `02_Stata_code/do.do` - regressions, counterfactuals, scenario construction
- `03_Python_code/` - figure scripts and GTI allocation optimization

## Python 3 (pandas, numpy, scipy, matplotlib, pillow, openpyxl)

Run from the repository root:

```bash
python 03_Python_code/fig1.py
python 03_Python_code/fig2.py
python 03_Python_code/fig3.py
python 03_Python_code/fig4.py
python 03_Python_code/fig5.py
python 03_Python_code/Scenario2-optimize.py
python 03_Python_code/Scenario5.py
```

| Script                  | Input (`01_data/`)             | Output (`04_figures/`)              | Manuscript |
| ----------------------- | ------------------------------ | ----------------------------------- | ---------- |
| `fig1.py`               | `data-GTI.xlsx`                | `fig1.png`, `fig1.pdf`              | Fig. 1     |
| `fig2.py`               | `fig2_CEI.xlsx`                | `fig2.tif`                          | Fig. 2     |
| `fig3.py`               | `counterfactua1.xlsx`          | `fig3.png`, `fig3.pdf`              | Fig. 3     |
| `fig4.py`               | `interaction_bridge_data.xlsx` | `fig4.tif`                          | Fig. 4     |
| `fig5.py`               | `policy_effects_with_CI.xlsx`  | `fig5.tif`, `fig5_Source_Data.xlsx` | Fig. 5     |
| `Scenario2-optimize.py` | `data_bound.xlsx`              | `01_data/S2_opt_results.xlsx`       | -          |
| `Scenario5.py`          | `data_bound_S5.xlsx`           | `01_data/S5_opt_results.xlsx`       | -          |

## Stata (requires `reghdfe`, `eststo`, `esttab`)

```stata
do 02_Stata_code/do.do
```

The do-file changes directory to `01_data` itself, so all inputs/outputs stay there.
Suggested order: run the two optimization scripts first, then the do-file.

## ##
original file lacked `S3_GTI` and the lower/upper bound columns.
