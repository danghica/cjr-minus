library(rstan)
options(mc.cores = CHAIN_COUNT)
rstan_options(auto_write = TRUE)
records <- read.csv("/app/data.csv")
stopifnot(nrow(records) > 0, all(records$y >= 0), all(records$y <= records$n))
inputs <- list(N = nrow(records), n = records$n, y = records$y)
model <- rstan::stan_model("/app/hierarchical_model.stan")
fit <- rstan::sampling(
  model,
  data = inputs,
  chains = CHAIN_COUNT,
  iter = ITERATION_COUNT,
  seed = RANDOM_SEED,
  refresh = 1000,
  pars = c("alpha", "beta")
)
draws <- rstan::extract(fit, pars = c("alpha", "beta"))
writeLines(sprintf("%.12g", mean(draws$alpha)), "/app/posterior_alpha_mean.txt")
writeLines(sprintf("%.12g", mean(draws$beta)), "/app/posterior_beta_mean.txt")
