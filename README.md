# Member Experience Key-Driver Analysis (CMS HCAHPS)

<p>
  <img alt="Python" height="28" src="https://img.shields.io/badge/Python-3776AB?logo=python&amp;logoColor=white&amp;style=plastic">
  <img alt="DuckDB" height="28" src="https://img.shields.io/badge/DuckDB-FFF000?logo=duckdb&amp;logoColor=black&amp;style=plastic">
  <img alt="SQL" height="28" src="https://img.shields.io/badge/SQL-4479A1?logo=sqlite&amp;logoColor=white&amp;style=plastic">
  <img alt="R" height="28" src="https://img.shields.io/badge/R-276DC3?logo=r&amp;logoColor=white&amp;style=plastic">
  <img alt="Data" height="28" src="https://img.shields.io/badge/Data-CMS%20HCAHPS%202025-555555?style=plastic">
</p>

What actually moves the "would you recommend us" number for a high-touch service, and
where should an operations team spend first? This is the patient-experience version of
**NPS root-cause analysis**, built end to end from raw public data.

Self-directed analysis by Sophia Ize-Iyamu. Built from raw data in **DuckDB/SQL** (no BI
tool, no data team), with a standardized **key-driver regression** and an early-warning
segment scan. Prototyped with an AI coding assistant.

## The data
**CMS HCAHPS** (Hospital Consumer Assessment of Healthcare Providers and Systems), the
standardized US patient-experience survey, from the public CMS Provider Data Catalog. About
**4,800 hospitals and 2.3M completed surveys**. The outcome is the share of patients who
would **definitely recommend** the hospital, the direct analogue of an NPS promoter rate;
the drivers are the experience top-box scores (nurse and doctor communication, medicines,
discharge, cleanliness, quietness). `analysis.py` downloads it on first run.

## What it finds
- **70%** of patients would definitely recommend their hospital nationally.
- A standardized key-driver regression (R-squared 0.58) ranks **nurse communication as the
  strongest driver** of recommendation, ahead of discharge information and doctor
  communication, and well ahead of the physical-environment dimensions.
- **Quietness is the lowest-scoring dimension (56%)** but a weaker lever, so the analysis
  argues against leading with it: prioritize by derived importance, not by the lowest score.
- It flags **early-warning states and a bottom-decile threshold** so a recurring issue is
  caught at the segment level before it spreads.
- Every recommendation is tied to a cited source (CMS/AHRQ methodology; Doyle et al., *BMJ
  Open* 2013; Reichheld, *HBR* 2003).

These results line up with the established HCAHPS literature (communication leads the
drivers; quietness is the perennial low scorer), which is the credibility check.

## 2025 release update
The 2025 HCAHPS update retired the single quietness item. `analysis.py` now detects this and
uses its closest replacement, restfulness (the area was always quiet at night, and staff
helped the patient rest). On the 2025 release (about 4,800 hospitals, 2.5M completed surveys):

- Nurse communication is still the strongest driver; the R-squared is 0.57.
- Restfulness is the lowest-scoring dimension (55%) and still a weaker lever.
- Communication about medicines adds no measurable weight once the other dimensions are in
  the model; its 95% interval crosses zero.

The 2025 outputs are in `out/2025/`, and the original release's results stay in `out/`.
`r/key_drivers.R` repeats the 2025 analysis in base R with confidence intervals and variance
inflation factors, and its coefficients match the Python method exactly (see `r/README.md`).

## Run it
```bash
pip install -r requirements.txt
python analysis.py
```
Outputs land in `./out`: `findings.md` (the full write-up with recommendations and sources)
and the figures. Set `HCAHPS_CSV` to reuse a saved download and `ANALYSIS_OUT` to write the
outputs somewhere else.

```bash
Rscript r/key_drivers.R data/hcahps.csv
```

## Limitations
Scores are hospital-level, so this is an ecological (facility-level) driver analysis, not an
individual causal estimate. Driver importance uses standardized OLS coefficients (a standard
key-driver method); the dimensions are correlated, so read the coefficients as relative
weights. HCAHPS is CMS risk- and mode-adjusted but still reflects case-mix differences.

## Source
U.S. Centers for Medicare & Medicaid Services (CMS), "Patient survey (HCAHPS) - Hospital,"
from the CMS Provider Data Catalog (Medicare Care Compare). Dataset ID `dgck-syfz`.

- Dataset page: https://data.cms.gov/provider-data/dataset/dgck-syfz
- Direct CSV (fetched by `analysis.py`): https://data.cms.gov/provider-data/api/1/datastore/query/dgck-syfz/0/download?format=csv
- Catalog home (search "HCAHPS" if a link shifts): https://data.cms.gov/provider-data/

HCAHPS is the standardized, publicly reported US patient-experience survey. The figures here
reflect the dataset release downloaded at run time; CMS refreshes it periodically.
