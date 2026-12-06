# Time-Series Analysis and Forecasting

## Overview

This project studies five time series (`X1`–`X5`) using the Box-Jenkins workflow in R: identification, estimation, residual diagnostics and forecasting. For each series, the analysis assesses stationarity, selects an appropriate AR/ARIMA specification, checks residuals for white-noise behaviour and evaluates forecasts.

The full academic report is available in [PDF format](reports/time-series-analysis.pdf) (Spanish).

## Selected models

| Series | Selected model |
|---|---|
| X1 | AR(1) |
| X2 | ARIMA(0, 1, 1) |
| X3 | AR(1) |
| X4 | Linear deterministic trend + AR(2) |
| X5 | ARIMA(0, 1, 1) |

Forecast performance is evaluated ex-post using the final 12 observations, with MSE, RMSE, MAE and MAPE. The report also includes ex-ante forecasts over a 24-period horizon.

## Files

- `R/time_series_analysis.R` — R implementation. It expects the input workbook under `data/` and writes the composite plots to `figures/`.
- `data/README.md` — expected source workbook structure.
- `figures/README.md` — information about the generated plots.
- `reports/time-series-analysis.pdf` — full academic report.
- `reports/README.md` — report information.

## Run

1. Place `MMIF_ST_2627_practica1.xlsx` in `data/`.
2. Ensure the workbook contains the `Full1` worksheet and columns `X1`, `X2`, `X3`, `X4` and `X5`.
3. Install the R package `readxl` if needed: `install.packages("readxl")`.
4. Run `R/time_series_analysis.R` from this project directory.

The original workbook is not included in this repository, so the script cannot be fully reproduced from this repository alone.
