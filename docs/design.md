# Replayable Priority Queues with Preemptive Service

A job retains its residual service when preempted. Lower numeric priorities win, followed by arrival time and original row number.

## The event calendar

Advance only to an arrival, scheduled cancellation or completion. Charge the elapsed interval to running jobs. Commit completions first, admit arrivals, apply cancellations, and rebalance the pool. This makes a cancellation at arrival immediate and lets a completion at its exact deadline stand. Simultaneous workers are interchangeable. Never charge the same job twice.

Replay uses the input table and the worker count, without hidden randomness. The trace records each transition and the summary integrates busy worker time. A full scan at every event keeps the implementation inspectable but costs quadratic time for long traces. There are no network delays, worker failures or switching costs. The benchmark compares independent single-worker trials with the steady-state M/M/1 mean sojourn time.
