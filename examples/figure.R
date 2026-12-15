library(queueforge)
set.seed(2607)
destination <- commandArgs(trailingOnly = TRUE)
file <- if (length(destination)) destination[1] else "docs/example.png"
png(file, width = 1440, height = 720, res = 144, bg = "#FAFBF9")
ink <- "#152E43"
teal <- "#087D77"
rust <- "#C84B27"
gold <- "#E2B040"
muted <- "#536878"
fog <- "#DDE7E8"
par(family = "sans", fg = ink, col = ink, col.lab = muted, col.axis = muted,
    mar = c(4.1, 4.8, 4.8, 1.6), las = 1, mgp = c(2.7, .65, 0), tcl = 0)
heading <- function(title, subtitle) {
  mtext(title, side = 3, line = 2.58, adj = 0, cex = 1.32, font = 2, col = ink)
  mtext(subtitle, side = 3, line = 1.06, adj = 0, cex = .91, col = muted)
}
canvas <- function(x, y, xlab, ylab, ticks = TRUE) {
  plot(x, y, type = "n", axes = FALSE, xlab = "", ylab = "")
  abline(h = axTicks(2), col = fog)
  if (ticks) axis(1)
  axis(2)
  mtext(xlab, 1, line = 2.4, cex = .94, col = muted)
  mtext(ylab, 2, line = 3.3, cex = .94, col = muted, las = 0)
}

jobs <- data.frame(arrival = c(0, 0, 1, 2, 3, 4), service = c(6, 5, 3, 2, 1, 2),
                   priority = c(3, 3, 2, 1, 1, 2), cancel = c(Inf, 7, Inf, Inf, Inf, Inf))
result <- run_queue(jobs, workers = 2)
events <- result$events
canvas(c(0, max(events$time)), c(.5, 6.5), "Simulation time", "Job ID")
heading("Priority scheduling across two workers", "Teal shows running time. Thin gray lines show waits. A cross marks cancellation.")
for (i in seq_len(nrow(jobs))) {
  e <- events[events$id == i, ]
  for (j in seq_len(nrow(e) - 1)) {
    on <- e$event[j] == "running"
    segments(e$time[j], i, e$time[j + 1], i, lwd = if (on) 23 else 4,
             col = if (on) teal else muted, lend = "butt")
  }
  if (result$outcomes$state[i] == "cancelled")
    points(result$outcomes$finish[i], i, pch = 4, col = rust, lwd = 3, cex = 1.45)
}
invisible(dev.off())
