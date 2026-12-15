library(queueforge)
set.seed(7321)
jobs <- data.frame(arrival = c(0, 1, 2), service = c(5, 2, 1), priority = c(2, 1, 3))
run_queue(jobs)$events
