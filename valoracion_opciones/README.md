# Binomial Option Pricing

## Overview

An R implementation of the binomial-tree model for European option pricing. The script constructs a recombining underlying-asset tree, calculates a risk-neutral probability and values European call and put payoffs by backward induction.

## Main functions

- `build_stock_tree(S, u, v, N)` — builds the lower-triangular stock-price lattice.
- `calc_risk_neutral_q(u, v, r, dt)` — computes the risk-neutral up-move probability.
- `value_binomial_option(tree, u, v, r, dt, K, type)` — evaluates a European call or put across the tree.

The script includes a small verification example and a one-year at-the-money call example with 12 monthly steps.

## Run

Run `R/binomial_option_pricing.R` in R. The implementation uses base R and does not require additional packages.

## Implementation note

Before relying on the numerical price, review the interest-rate convention: `calc_risk_neutral_q()` derives the risk-neutral probability using `exp(r * dt)`, while `value_binomial_option()` discounts one step using `1 + r * dt`. These correspond to different compounding conventions. They should be made consistent with the convention required by the model or assignment before interpreting results. The code is kept as supplied rather than silently changing the calculation.
