data {
    int<lower=1> N;
    array[N] int<lower=0> n;
    array[N] int<lower=0> y;
}
parameters {
    real<lower=0> alpha;
    real<lower=0> beta;
    vector<lower=0, upper=1>[N] theta;
}
model {
    target += -2.5 * log(alpha + beta);
    theta ~ beta(alpha, beta);
    y ~ binomial(n, theta);
}
