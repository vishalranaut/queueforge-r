library(queueforge)
set.seed(103)

# Reconstruct service totals and capacity from event transitions only.
for (workers in 1:4) {
  j <- data.frame(arrival = sample(0:20, 60, TRUE), service = sample(1:6, 60, TRUE),
                  priority = sample(1:4, 60, TRUE))
  j$cancel <- j$arrival + sample(c(0:10, Inf), 60, TRUE)
  a <- run_queue(j, workers)
  active <- logical(nrow(j))
  served <- numeric(nrow(j))
  last <- 0
  for (i in seq_len(nrow(a$events))) {
    e <- a$events[i,]
    served[active] <- served[active] + (e$time - last)
    last <- e$time
    active[e$id] <- e$event == "running"
    stopifnot(sum(active) <= workers)
  }
  stopifnot(!any(active), all(served == a$outcomes$served), all(served <= j$service),
            abs(sum(served) - workers * last * a$utilization) < 1e-8)
}
