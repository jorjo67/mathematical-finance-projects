# Credit Default Analysis

## Overview

This project analyses mortgage-loan delinquency and develops a credit-admission / scoring approach to distinguish customers who repay from customers who default. The report analyses the HMEQ (Home Equity) dataset, which contains 5,960 mortgage-backed loans. The binary target variable `BAD` indicates whether a borrower defaulted.

The full academic report is available in [PDF format](reports/credit-default-analysis.pdf) (Catalan).

## Methodology

The SAS workflow covers:

- Data preparation and treatment of missing values, including the non-random missingness pattern observed in variables such as `DEBTINC`.
- Descriptive comparisons of good and bad borrowers.
- General linear modelling for loan amount and Poisson modelling for derogatory reports.
- Logistic regression for default prediction, including interaction terms between key credit-risk variables.
- Supervised classification with a decision tree, a multilayer perceptron and K-nearest neighbours.
- Unsupervised segmentation using standardized principal component analysis and K-means clustering.
- ROC-based discrimination analysis, classification-threshold comparison and cluster profiling.

The report finds that the decision tree with missingness indicators and engineered ratios achieves an AUC of 0.9025, slightly above the logistic regression model (AUC 0.8920). It also discusses the overfitting observed in the KNN resubstitution results.

## Files

- `sas/credit_default_analysis.sas` — SAS implementation.
- `data/README.md` — required input workbook and data note.
- `reports/credit-default-analysis.pdf` — full academic report.
- `reports/README.md` — report information.
- `results/` — destination for generated tables, reports and figures.

## Run

1. Place an authorized copy of the input workbook at `data/bad.xls`.
2. Confirm that it contains the `dades` worksheet expected by the SAS import step.
3. Run `sas/credit_default_analysis.sas` from this project directory, or adjust the relative paths to match your SAS working directory.

The program uses SAS procedures including `PROC LOGISTIC`, `PROC HPSPLIT`, `PROC HPNEURAL`, `PROC DISCRIM`, `PROC PRINCOMP` and `PROC FASTCLUS`; availability depends on the SAS environment and licensed components.

## Data availability

The source workbook is not distributed with this repository. Check its licence and redistribution rights before publishing it.
