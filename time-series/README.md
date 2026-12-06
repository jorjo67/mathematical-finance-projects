# Time-Series Analysis and Forecasting

## Overview

This project studies five series (`X1`–`X5`) using the Box-Jenkins workflow in R: identification, estimation, residual diagnostics and forecasting. The analysis evaluates out-of-sample forecasts on the final 12 observations and also produces 24-step-ahead forecasts.

## Selected models reported

| Series | Selected model |
|---|---|
| X1 | AR(1) |
| X2 | ARIMA(0, 1, 1) |
| X3 | AR(1) |
| X4 | Linear deterministic trend + AR(2) |
| X5 | ARIMA(0, 1, 1) |

The analysis includes ACF/PACF examination, residual diagnostics, ex-post forecast metrics (MSE, RMSE, MAE and MAPE) and ex-ante forecast plots.

## Files

- `R/time_series_analysis.R` — R implementation. It expects the input workbook under `data/` and writes the composite plots to `figures/`.
- `data/README.md` — expected source workbook structure.
- `figures/README.md` — information about the generated plots.
- `reports/README.md` — note about the original report PDF.

The original academic report PDF and pre-rendered PNG figures from the supplied archive are not yet included in this GitHub upload. The R script generates the five composite figures when run with the required workbook.

## Run

1. Place `MMIF_ST_2627_practica1.xlsx` in `data/`.
2. Ensure the workbook contains the `Full1` worksheet and columns `X1`, `X2`, `X3`, `X4` and `X5`.
3. Install the R package `readxl` if needed: `install.packages("readxl")`.
4. Run `R/time_series_analysis.R` from the `series_temporales/` directory.

The original workbook was not included in the supplied archive, so the script cannot be fully reproduced from this repository alone.
