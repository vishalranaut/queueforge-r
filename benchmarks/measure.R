library(queueforge)
set.seed(4201)
time <- system.time(means <- replicate(4, {
  jobs <- data.frame(arrival = cumsum(rexp(1200, .6)), service = rexp(1200), priority = 1)
  mean(run_queue(jobs)$outcomes$elapsed[201:1200])
}))
print(c(seconds = unname(time[3]), mean = mean(means), analytic = 1 / (1 - .6), se = sd(means) / 2))
