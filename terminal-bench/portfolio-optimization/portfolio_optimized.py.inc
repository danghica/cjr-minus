import numpy as np
import portfolio_optimized_c as native

def portfolio_risk_c(weights, cov_matrix):
    weights = np.require(weights, dtype=np.float64, requirements=["C", "A"])
    if not isinstance(cov_matrix, list):
        cov_matrix = np.require(cov_matrix, dtype=np.float64, requirements=["C", "A"])
    return native.portfolio_risk_c(weights, cov_matrix)

def portfolio_return_c(weights, expected_returns):
    return native.portfolio_return_c(
        np.require(weights, dtype=np.float64, requirements=["C", "A"]),
        np.require(expected_returns, dtype=np.float64, requirements=["C", "A"]),
    )

__all__ = ["portfolio_risk_c", "portfolio_return_c"]
