# Time-Series Analysis and Forecasting

## Overview

This project studies five series (`X1`–`X5`) using the Box-Jenkins workflow in R: identification, estimation, residual diagnostics and forecasting. The report evaluates out-of-sample forecasts on the final 12 observations and also produces 24-step-ahead forecasts.

## Selected models reported

| Series | Selected model |
|---|---|
| X1 | AR(1) |
| X2 | ARIMA(0, 1, 1) |
| X3 | AR(1) |
| X4 | Linear deterministic trend + AR(2) |
| X5 | ARIMA(0, 1, 1) |

The report includes ACF/PACF analysis, residual diagnostics, ex-post forecast metrics (MSE, RMSE, MAE and MAPE) and ex-ante forecast plots.

## Files

- `R/time_series_analysis.R` — R implementation. It expects the input workbook under `data/` and writes the composite plots to `figures/`.
- `reports/time_series_analysis_report.pdf` — original academic report.
- `figures/fig_X1_completa.png` to `figures/fig_X5_completa.png` — composite diagnostic and forecast plots.
- `data/README.md` — expected source workbook structure.

## Run

1. Place `MMIF_ST_2627_practica1.xlsx` in `data/`.
2. Ensure the workbook contains the `Full1` worksheet and columns `X1`, `X2`, `X3`, `X4` and `X5`.
3. Install the R package `readxl` if needed: `install.packages("readxl")`.
4. Run `R/time_series_analysis.R` from the `series_temporales/` directory.

The original workbook was not included in the uploaded archive, so the script cannot be fully reproduced from this repository alone.
