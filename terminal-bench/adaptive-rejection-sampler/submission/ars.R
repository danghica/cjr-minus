# Derivative-free adaptive rejection sampling using extrapolated log-density chords.
# Each segment holds an affine upper bound, anchored at a sampled knot.
ars_segments <- function(x, h, domain) {
  k <- length(x)
  slope <- diff(h) / diff(x)
  if (any(diff(slope) > 1e-9 * (1 + abs(head(slope, -1)))))
    stop("log density is not concave at the sampled knots")
  edges <- c(domain[1], x, domain[2])
  pieces <- list()
  for (i in seq_len(length(edges)-1L)) {
    a <- edges[i]; b <- edges[i+1L]
    if (a >= b) next
    # On the left tail (and first interior interval) extrapolate from the right.
    j <- if (i == 1L) 1L else if (i == 2L) 2L else min(i-2L,k-1L)
    s <- slope[j]
    anchor <- x[j]
    height <- h[j]
    if (!is.finite(a) && s <= 0 || !is.finite(b) && s >= 0)
      stop("initial knots do not bracket integrable tails")
    if (s == 0) {
      logmass <- height + log(b-a)
    } else {
      peak <- if (s > 0) b else a
      logmass <- height + s*(peak-anchor) + log(-expm1(-abs(s)*(b-a))) - log(abs(s))
    }
    pieces[[length(pieces)+1L]] <- c(a=a,b=b,s=s,x=anchor,h=height,m=logmass)
  }
  do.call(rbind,pieces)
}

sample_piece <- function(p) {
  a <- p["a"]; b <- p["b"]; s <- p["s"]
  u <- runif(1)
  if (s == 0) return(a + u*(b-a))
  delta <- log1p(u*expm1(-abs(s)*(b-a))) / abs(s)
  if (s > 0) b + delta else a - delta
}

as_density <- function(value, caller) {
  if (is.function(value)) return(value)
  if (is.expression(value) && length(value) == 1L) value <- value[[1L]]
  if (!is.language(value)) stop("supply a function or an expression in x")
  force(value); force(caller)
  function(x) eval(value, list(x=x), enclos=caller)
}

ars <- function(density, domain, n=1L, initial=NULL) {
  density <- as_density(density, parent.frame())
  if (!is.function(density) || length(n)!=1L || !is.finite(n) ||
      n < 0 || n != floor(n)) stop("invalid sample count or density")
  if (length(domain)!=2L || anyNA(domain) || domain[1]>=domain[2])
    stop("invalid domain")
  if (n == 0L) return(numeric())
  a <- domain[1]; b <- domain[2]
  if (is.null(initial)) {
    initial <- if (is.finite(a) && is.finite(b)) a+(b-a)*c(.15,.35,.5,.65,.85) else
      if (is.finite(a)) a+c(.25,.5,1,2,4) else
      if (is.finite(b)) b-c(4,2,1,.5,.25) else c(-3,-1,0,1,3)
  }
  x <- sort(unique(initial))
  if (length(x)<3L || any(!is.finite(x)) || min(x)<=a || max(x)>=b)
    stop("need at least three distinct interior knots")
  h <- log(density(x))
  if (length(h)!=length(x) || any(!is.finite(h))) stop("invalid density at knots")
  pieces <- ars_segments(x,h,domain)
  result <- numeric(n); filled <- 0L
  while (filled < n) {
    p <- pieces[sample.int(nrow(pieces),1,prob=exp(pieces[,"m"]-max(pieces[,"m"]))),]
    y <- unname(sample_piece(p))
    hy <- log(density(y))
    uy <- unname(p["h"]+p["s"]*(y-p["x"]))
    if (length(hy)!=1L || is.na(hy) || hy > uy + 1e-8*(1+abs(uy)))
      stop("density exceeds its log-concave envelope")
    if (log(runif(1)) <= hy-uy) {
      filled <- filled+1L; result[filled] <- y
    } else if (is.finite(hy) && !y %in% x) {
      i <- findInterval(y,x)
      x <- append(x,y,after=i); h <- append(h,hy,after=i)
      pieces <- ars_segments(x,h,domain)
    }
  }
  result
}

test <- function() {
  set.seed(281)
  # On [-3,3] compare each chord with the analytic normal log density.
  knots <- c(-2,-1,0,1,2)
  pieces <- ars_segments(knots, dnorm(knots,log=TRUE), c(-3,3))
  for (i in seq_len(nrow(pieces))) {
    p <- pieces[i,]
    at <- seq(p["a"],p["b"],length.out=31)
    stopifnot(all(dnorm(at,log=TRUE) <= p["h"] + p["s"]*(at-p["x"]) + 1e-12))
  }
  cat("NORMAL_ENVELOPE: PASS\n")
  centre <- 2
  f <- as_density(expression(exp(-(x-centre)^2)), environment())
  stopifnot(identical(f(c(1,2)),c(exp(-1),1)))
  cat("DENSITY_EXPRESSION: PASS\n")
  checks <- list(NORMAL=list(dnorm,c(-Inf,Inf),0,1),
                 EXPONENTIAL=list(dexp,c(0,Inf),1,1))
  for (name in names(checks)) {
    v <- checks[[name]]
    y <- ars(v[[1]],v[[2]],n=4000)
    ok <- abs(mean(y)-v[[3]]) < .10 && abs(sd(y)-v[[4]]) < .10
    cat(sprintf("%s: %s mean=%.4f sd=%.4f\n",name,if(ok) "PASS" else "FAIL",mean(y),sd(y)))
    writeLines(format(y,digits=16),paste0(tolower(name),"_samples.txt"))
    if (!ok) stop("sample statistics outside test limits")
  }
}
