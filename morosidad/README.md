# Credit Default Analysis

## Overview

This project analyses mortgage-loan delinquency and develops a credit-admission / scoring approach to distinguish customers who repay from customers who default. The accompanying report describes an HMEQ (Home Equity) dataset containing 5,960 mortgage-backed loans, with `BAD` as the binary default indicator.

## Methodology

The SAS workflow covers:

- Data import, missing-value handling and engineered financial ratios.
- Descriptive comparisons of good and bad borrowers.
- General linear modelling for loan amount and Poisson modelling for derogatory reports.
- Logistic regression for default prediction, including selected interaction terms.
- Supervised classification with a decision tree, a multilayer perceptron and K-nearest neighbours.
- Unsupervised segmentation using standardized principal component analysis and K-means clustering.
- ROC-based discrimination analysis and cluster profiling.

## Files

- `sas/credit_default_analysis.sas` — SAS implementation. Machine-specific paths have been replaced with project-relative paths.
- `reports/credit_default_analysis_report.pdf` — original academic report.
- `data/README.md` — required input workbook and data note.
- `results/` — destination for generated tables, reports and figures (ignored by Git except for `.gitkeep`).

## Run

1. Place the authorized input workbook at `data/bad.xls`.
2. Confirm that it contains the `dades` worksheet expected by the SAS import step.
3. Run `sas/credit_default_analysis.sas` from the `morosidad/` project directory, or adjust the relative paths to match your SAS working directory.

The program uses SAS procedures including `PROC LOGISTIC`, `PROC HPSPLIT`, `PROC HPNEURAL`, `PROC DISCRIM`, `PROC PRINCOMP` and `PROC FASTCLUS`; availability depends on the SAS environment and licensed components.

## Data availability

The source workbook is not distributed with this repository. Check its licence and redistribution rights before publishing it. The PDF report contains the analysis and reported results.
