run_queue <- function(jobs, workers = 1) {
  stopifnot(is.data.frame(jobs), nrow(jobs) > 0,
            all(c("arrival", "service", "priority") %in% names(jobs)),
            length(workers) == 1, workers >= 1, workers == floor(workers), is.finite(workers))
  if (is.null(jobs[["cancel"]])) jobs$cancel <- Inf
  stopifnot(all(vapply(jobs[c("arrival", "service", "priority", "cancel")],
                       is.numeric, logical(1))))
  stopifnot(all(is.finite(jobs$arrival)), all(jobs$arrival >= 0),
            all(is.finite(jobs$priority)), all(is.finite(jobs$service)),
            all(jobs$service > 0), all(jobs$cancel >= jobs$arrival))
  n <- nrow(jobs)
  state <- rep("future", n)
  left <- jobs$service
  first <- finish <- rep(NA_real_, n)
  clock <- busy <- 0
  # A transition block contains time, job ID and destination state.
  blocks <- list()
  change <- function(ids, to) {
    if (!length(ids)) return(invisible(NULL))
    state[ids] <<- to
    blocks[[length(blocks) + 1L]] <<- list(time = rep(clock, length(ids)), id = ids,
                                         event = rep(to, length(ids)))
  }
  while (anyNA(finish)) {
    active <- which(state == "running")
    if (any(clock + left[active] == clock)) stop("insufficient time precision")
    next_end <- min(c(Inf, left[active]))
    at <- min(c(clock + next_end, jobs$arrival[state == "future"],
                jobs$cancel[is.na(finish)]))
    dt <- at - clock
    busy <- busy + length(active) * dt
    done <- active[clock + left[active] <= at]
    left[active] <- pmax(0, left[active] - dt)
    left[done] <- 0
    if (any(left[setdiff(active, done)] <= 0)) stop("insufficient time precision")
    clock <- at
    finish[done] <- clock
    change(done, "done")
    change(which(state == "future" & jobs$arrival <= clock), "waiting")
    cancelled <- which(is.na(finish) & jobs$cancel <= clock)
    finish[cancelled] <- clock
    change(cancelled, "cancelled")
    ready <- which(state %in% c("waiting", "running"))
    rank <- order(jobs$priority[ready], jobs$arrival[ready], ready)
    chosen <- ready[rank[seq_len(min(length(rank), workers))]]
    change(setdiff(which(state == "running"), chosen), "waiting")
    change(chosen[state[chosen] != "running"], "running")
    first[chosen[is.na(first[chosen])]] <- clock
  }
  field <- function(key) unlist(lapply(blocks, "[[", key), use.names = FALSE)
  events <- data.frame(time = field("time"), id = field("id"), event = field("event"))
  outcomes <- data.frame(state, first, finish, served = jobs$service - left,
                         elapsed = finish - jobs$arrival)
  list(outcomes = outcomes, events = events, jobs = jobs, workers = workers,
       utilization = if (clock == 0) 0 else busy / (clock * workers))
}
