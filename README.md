# queueforge-r

Simulate a pool of workers sharing a priority queue with cancellation and resumable service.

A job retains its residual service when preempted. Lower numeric priorities win, followed by arrival time and original row number.

![Priority scheduling across two workers](docs/example.png)

## What happens when a short, urgent job arrives?

For a single server with arrivals at rate 0.6 and service at rate 1, four independent simulations gave a mean sojourn time of 2.402. The steady-state reference is 2.5. Each run drops 200 warm-up arrivals and keeps 1,000 jobs.

This result comes from the seeded synthetic benchmark on R 4.5.0. The chart uses a separate reproducible demonstration.

## Try it locally

Use R 4.2 or later with PNG graphics support. All computations use packages bundled with R. From the repository root, run the following commands.

```sh
R CMD INSTALL .
Rscript --vanilla examples/demo.R
Rscript --vanilla examples/figure.R
```

```r
library(queueforge)
set.seed(7321)
jobs <- data.frame(arrival = c(0, 1, 2), service = c(5, 2, 1), priority = c(2, 1, 3))
run_queue(jobs)$events
```

A list of job outcomes, an ordered transition log, the input workload, worker count and aggregate utilization from time zero through the final departure.

## API

- `run_queue(jobs, workers = 1)`

See [implementation notes](docs/design.md) for assumptions, costs and limitations. The [reference manual source](man/run_queue.Rd) documents each argument.

## Verification evidence

Lindley’s recursion checks completion times on a one-worker trace. A second test replays changes across one to four workers to reconstruct consumed service and check capacity. See [property tests](tests/properties.R).

## Reproduce the checks

```sh
bash verify.sh
```

The script builds the source archive, checks it in a temporary directory, runs the example, and executes the [benchmark](benchmarks/measure.R). Numerical checks live in [tests/invariants.R](tests/invariants.R). Timings depend on the R build, hardware and system load.

Licensed under [Apache 2.0](LICENSE).
