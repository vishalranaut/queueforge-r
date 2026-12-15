\name{run_queue}
\alias{run_queue}
\title{Replayable Priority Queues with Preemptive Service}
\description{Simulate a pool of workers sharing a priority queue with cancellation and resumable service.}
\usage{
run_queue(jobs, workers = 1)
}
\arguments{
  \item{jobs}{Data frame with numeric arrival, service and priority columns. Optional cancel gives absolute times or Inf.}
  \item{workers}{Positive integer number of interchangeable workers.}
}
\value{A list of job outcomes, an ordered transition log, the input workload, worker count and aggregate utilization from time zero through the final departure.}
\details{A job retains its residual service when preempted. Lower numeric priorities win, followed by arrival time and original row number.}
\examples{
set.seed(7321)
jobs <- data.frame(arrival = c(0, 1, 2), service = c(5, 2, 1), priority = c(2, 1, 3))
run_queue(jobs)$events
}
