# Credit Default Analysis

## Overview

This project analyses mortgage-loan delinquency and develops a credit-admission / scoring approach to distinguish customers who repay from customers who default. The accompanying academic report describes an HMEQ (Home Equity) dataset containing 5,960 mortgage-backed loans, with `BAD` as the binary default indicator.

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

- `sas/credit_default_analysis.sas` — SAS implementation.
- `data/README.md` — required input workbook and data note.
- `reports/README.md` — note about the original report PDF.
- `results/` — destination for generated tables, reports and figures.

The original academic report PDF is not yet included in this GitHub upload.

## Run

1. Place an authorized copy of the input workbook at `data/bad.xls`.
2. Confirm that it contains the `dades` worksheet expected by the SAS import step.
3. Run `sas/credit_default_analysis.sas` from the `morosidad/` project directory, or adjust the relative paths to match your SAS working directory.

The program uses SAS procedures including `PROC LOGISTIC`, `PROC HPSPLIT`, `PROC HPNEURAL`, `PROC DISCRIM`, `PROC PRINCOMP` and `PROC FASTCLUS`; availability depends on the SAS environment and licensed components.

## Data availability

The source workbook is not distributed with this repository. Check its licence and redistribution rights before publishing it.
