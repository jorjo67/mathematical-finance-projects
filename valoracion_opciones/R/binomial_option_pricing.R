################################################################################
# Quantitative Risk - Homework 1
# Binomial Tree Model for Option Pricing
################################################################################

# ==============================================================================
# Exercise 1(a): Binomial Tree for the Underlying Asset
# ==============================================================================
# Generates a lower-triangular matrix of dimension (N + 1) x (N + 1).
# Each row corresponds to a time step (from t = 0 to t = N), and each column
# within that row represents the number of upward movements accumulated.

build_stock_tree <- function(S, u, v, N) {
  # Check model assumptions: 0 < v < 1 < u and N non-negative integer
  if (!(0 < v && v < 1 && 1 < u)) {
    stop("Invalid factors: parameters must satisfy 0 < v < 1 < u.")
  }
  if (N < 0 || N != floor(N)) {
    stop("Number of steps N must be a non-negative integer.")
  }

  stock_mat <- matrix(0, nrow = N + 1, ncol = N + 1)

  # Populate each depth level vectorizing across all nodes in that row
  for (step in 0:N) {
    up_moves   <- 0:step
    down_moves <- step - up_moves
    stock_mat[step + 1, 1:(step + 1)] <- S * (u^up_moves) * (v^down_moves)
  }

  return(stock_mat)
}

# Verification with the handout test case (S = 10, u = 1.1, v = 0.9, N = 2)
test_tree_1a <- build_stock_tree(S = 10, u = 1.1, v = 0.9, N = 2)
print(test_tree_1a)


# ==============================================================================
# Exercise 1(b): Risk-Neutral Probability (q)
# ==============================================================================
# From the no-arbitrage condition S * exp(r * dt) = q * u * S + (1 - q) * v * S,
# solving for q yields: q = (exp(r * dt) - v) / (u - v).

calc_risk_neutral_q <- function(u, v, r, dt) {
  q <- (exp(r * dt) - v) / (u - v)

  # Ensure the risk-neutral measure is well-defined (no arbitrage)
  if (q <= 0 || q >= 1) {
    warning("Computed probability q is outside (0, 1): arbitrage condition violated.")
  }

  return(q)
}


# ==============================================================================
# Exercise 1(c): Backward Valuation of European Options
# ==============================================================================
# Evaluates a European call or put option by setting the terminal payoff at
# maturity (last row) and discounting expected values recursively back to t = 0.

value_binomial_option <- function(tree, u, v, r, dt, K, type = "call") {
  # Standardize and validate option type
  type <- match.arg(tolower(type), choices = c("call", "put"))

  n_levels <- nrow(tree)
  opt_mat  <- matrix(0, nrow = n_levels, ncol = n_levels)
  q        <- calc_risk_neutral_q(u, v, r, dt)
  disc     <- 1 + r * dt

  # Terminal condition: payoff at maturity (bottom row of the stock tree)
  S_T <- tree[n_levels, ]
  opt_mat[n_levels, ] <- switch(
    type,
    call = pmax(S_T - K, 0),
    put  = pmax(K - S_T, 0)
  )

  # Recursive step: move backwards from step N - 1 down to step 0
  if (n_levels > 1) {
    for (row in seq(n_levels - 1, 1, by = -1)) {
      V_up   <- opt_mat[row + 1, 2:(row + 1)]
      V_down <- opt_mat[row + 1, 1:row]
      opt_mat[row, 1:row] <- (q * V_up + (1 - q) * V_down) / disc
    }
  }

  return(opt_mat)
}


# ==============================================================================
# Verification with the example given in 1(c)
# ==============================================================================
S_ex  <- 10
N_ex  <- 5
u_ex  <- 1.01
v_ex  <- 0.99
r_ex  <- 0.10
dt_ex <- 1 / 256
K_ex  <- 10

stock_ex  <- build_stock_tree(S = S_ex, u = u_ex, v = v_ex, N = N_ex)
option_ex <- value_binomial_option(stock_ex, u = u_ex, v = v_ex,
                                   r = r_ex, dt = dt_ex, K = K_ex, type = "call")
print(option_ex)


# ==============================================================================
# Exercise 2: Pricing a 1-Year ATM Call Option (Monthly Steps)
# ==============================================================================
# Parameters: S0 = 100 USD, K = 100 USD (ATM), T = 1 year, monthly steps (N = 12),
# annualized interest rate r = 10%, monthly moves of +/- 1% (u = 1.01, v = 0.99).

S0      <- 100
K_atm   <- 100
T_mat   <- 1
N_steps <- 12
dt_m    <- T_mat / N_steps
r_ann   <- 0.10
u_m     <- 1.01
v_m     <- 0.99

# Build underlying tree and compute option valuation tree
q_m            <- calc_risk_neutral_q(u = u_m, v = v_m, r = r_ann, dt = dt_m)
stock_tree_ex2 <- build_stock_tree(S = S0, u = u_m, v = v_m, N = N_steps)
call_tree_ex2  <- value_binomial_option(stock_tree_ex2, u = u_m, v = v_m,
                                        r = r_ann, dt = dt_m, K = K_atm,
                                        type = "call")

# Display key results
sprintf("Risk-neutral probability (q): %.6f", q_m)
sprintf("ATM Call Option Price at t = 0: %.4f USD", call_tree_ex2[1, 1])

# Print rounded trees for inspection
print(round(stock_tree_ex2, 4))
print(round(call_tree_ex2, 4))
