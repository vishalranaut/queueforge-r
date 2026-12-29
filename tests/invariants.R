library(queueforge)
set.seed(721)
j <- data.frame(arrival = c(0, 1, 1), service = c(4, 2, 3), priority = c(2, 1, 3), cancel = c(Inf, 2, 4))
a <- run_queue(j)
stopifnot(identical(a, run_queue(a$jobs, a$workers)), a$utilization == 1,
          all(a$outcomes$finish == c(5, 2, 4)), all(a$outcomes$served == c(4, 1, 0)),
          is.na(a$outcomes$first[3]), all(diff(a$events$time) >= 0))
j$cancel <- c(4, 1, 4)
b <- run_queue(j, 2)
stopifnot(all(b$outcomes$state == c("done", "cancelled", "done")))
# Lindley's recursion for a first-come, first-served single server.
t <- cumsum(rexp(150))
s <- rexp(150, 2)
out <- run_queue(data.frame(arrival = t, service = s, priority = 1))
end <- 0
for (i in seq_along(t)) {
  end <- max(end, t[i]) + s[i]
  stopifnot(abs(out$outcomes$finish[i] - end) < 1e-10)
}
stopifnot(inherits(try(run_queue(j, 0), silent = TRUE), "try-error"))

same_time <- data.frame(arrival = c(0, 0, 2), service = c(2, 1, 1),
                        priority = c(1, 2, 1), cancel = c(2, 2, Inf))
result <- run_queue(same_time)$outcomes
stopifnot(all(result$state == c("done", "cancelled", "done")),
          all(result$served == c(2, 0, 1)), all(result$finish == c(2, 2, 3)))
