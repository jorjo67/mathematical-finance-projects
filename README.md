# Mathematical Finance Projects

A portfolio of academic projects developed during the **Master's Degree in Mathematics for Financial Instruments** at the Universitat Autònoma de Barcelona (UAB). The repository brings together applied work in credit-risk modelling, time-series analysis and derivatives pricing.

## Projects

| Project | Main topics | Language / tools |
|---|---|---|
| [Credit Default Analysis](credit-default/) | Credit scoring, missing-data treatment, logistic regression, classification models, PCA and K-means segmentation | SAS |
| [Time-Series Analysis and Forecasting](time-series/) | Box-Jenkins methodology, AR/ARIMA models, residual diagnostics and forecasting | R |
| [Binomial Option Pricing](option-pricing/) | Binomial stock trees, risk-neutral probability and backward induction for European options | R |

## Repository structure

```text
mathematical-finance-projects/
├── credit-default/
│   ├── sas/
│   ├── reports/
│   ├── data/
│   └── results/
├── time-series/
│   ├── R/
│   ├── figures/
│   ├── reports/
│   └── data/
└── option-pricing/
    └── R/
```

Each project includes its own README describing its scope, methodology, files and execution notes.

## Reports

- [Credit Default Analysis report (PDF)](credit-default/reports/credit-default-analysis.pdf) — report in Catalan on credit delinquency, credit scoring and customer segmentation.
- [Time-Series Analysis report (PDF)](time-series/reports/time-series-analysis.pdf) — report in Spanish analysing and forecasting series X1–X5.

The PDF links will become available once the files have been uploaded to their respective `reports/` directories.

## Data and reproducibility

Input workbooks are not included. The credit-risk workbook may contain client-level information, and the time-series workbook was not present in the supplied archive. Each project README describes the expected input file and location. Check the source and redistribution rights of any dataset before adding it to a public repository.

## Academic use

These projects are intended for learning and demonstration. They are not investment recommendations, production credit-scoring systems or financial advice. Model assumptions, data quality and validation design should be reviewed before any real-world use.
