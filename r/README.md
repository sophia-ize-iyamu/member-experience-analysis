# R version: 2025 HCAHPS release

`key_drivers.R` repeats the key-driver analysis in base R on the 2025 CMS HCAHPS release (surveys from January to December 2025), with no packages to install.

```bash
Rscript r/key_drivers.R path/to/hcahps.csv
```

It writes `out/r_key_drivers.md`, `out/r_key_drivers.csv` and `out/r_driver_importance.png`, and runs in about 5 seconds. `python r/make_figures.py` then draws the figure and table below from the CSV.

## What changed in the data

The 2025 HCAHPS update retired the single quietness item (`H_QUIET_HSP_A_P`). Its closest replacement is the restfulness measure (`H_COMP_8_A_P`): the area around the room was always quiet at night, and staff definitely helped the patient rest and recover. The R version uses it in place of quietness and keeps the other 5 dimensions.

## Results

3,940 hospitals and 2,496,530 completed surveys. The regression explains 57% of the variation in "would definitely recommend" across hospitals. Every driver's coefficient, interval, average score and VIF is in `out/r_key_drivers.md`.

![Figure 1: driver weights with 95% confidence intervals](figures/figure1_coefficients.svg)

![Table 1: the original release and the 2025 release](figures/table1_releases.svg)

The main finding holds on the new data. Nurse communication is still the strongest driver, and the quiet and rest dimension still scores lowest while carrying less weight. The confidence intervals add something the Python version doesn't report: once the other dimensions are in the model, communication about medicines adds no measurable weight, since its interval crosses zero. Every VIF is under 5, so the dimensions overlap but their weights can still be told apart.

## Cross-check with the Python method

Running `analysis.py`'s own standardized-regression code on the same 2025 data and the same 6 dimensions gives identical coefficients and R-squared. The largest coefficient difference between R and Python is 4.5e-15, which is floating-point rounding.
