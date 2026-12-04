# Mathematical Finance Projects

A portfolio of academic projects developed during the **Master's Degree in Mathematics for Financial Instruments** at the Universitat Autònoma de Barcelona (UAB). The repository brings together applied work in credit-risk modelling, time-series analysis and derivatives pricing.

## Projects

| Project | Main topics | Language / tools |
|---|---|---|
| [Credit Default Analysis](morosidad/) | Credit scoring, missing-data treatment, logistic regression, classification models, PCA and K-means segmentation | SAS |
| [Time-Series Analysis and Forecasting](series_temporales/) | Box-Jenkins methodology, AR/ARIMA models, residual diagnostics and forecasting | R |
| [Binomial Option Pricing](valoracion_opciones/) | Binomial stock trees, risk-neutral probability and backward induction for European options | R |

## Repository structure

```text
mathematical-finance-projects/
├── morosidad/
│   ├── sas/
│   ├── reports/
│   ├── data/
│   └── results/
├── series_temporales/
│   ├── R/
│   ├── figures/
│   ├── reports/
│   └── data/
└── valoracion_opciones/
    └── R/
```

Each project includes its own README describing its scope, methodology, files and execution notes.

## Data and reproducibility

The current repository includes the SAS and R source code and project documentation. Original PDF reports and pre-rendered figures from the supplied archive have not yet been added. The time-series script can regenerate its composite figures after the required workbook is placed in the `data/` directory.

Input workbooks are not included: the credit-risk workbook may contain client-level information, and the time-series workbook was not present in the supplied archive. Each project README describes the expected input file and location. Check the source and redistribution rights of any dataset before adding it to a public repository.

## Academic use

These projects are intended for learning and demonstration. They are not investment recommendations, production credit-scoring systems or financial advice. Model assumptions, data quality and validation design should be reviewed before any real-world use.
