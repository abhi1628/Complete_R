# 22 Performance: vectorisation, preallocation, profiling and data.table
# Run: Rscript 22_performance_and_vectorisation/22_performance.R
# Timings depend on your machine; the ratios are what matter.
set.seed(1)
n <- 1e6
x <- runif(n)

time_it <- function(label, expr) {
  t <- system.time(expr)[["elapsed"]]
  cat(sprintf("%-38s %7.3f s\n", label, t))
  invisible(t)
}

# ---- 1. Loop vs vectorised ----
loop_sum_sq <- function(v) { s <- 0; for (e in v) s <- s + e^2; s }
time_it("for loop sum of squares", loop_sum_sq(x))
time_it("vectorised sum(x^2)", sum(x^2))
time_it("crossprod (BLAS)", crossprod(x))

# ---- 2. Growing vs preallocating ----
grow <- function(m) { out <- c(); for (i in seq_len(m)) out <- c(out, i^2); out }
prealloc <- function(m) { out <- numeric(m); for (i in seq_len(m)) out[i] <- i^2; out }
m <- 2e4
time_it("grow with c() (2e4 items)", grow(m))
time_it("preallocate numeric(m)", prealloc(m))
time_it("vectorised (1:m)^2", (1:m)^2)
stopifnot(identical(grow(100), prealloc(100)))

# ---- 3. Vectorised alternatives to common loops ----
v <- sample(-5:5, 20, replace = TRUE)
print(ifelse(v > 0, v, 0)); print(pmax(v, 0))        # pmax is faster than ifelse
print(cumsum(v)); print(rowSums(matrix(1:6, 2)))
print(findInterval(c(1.5, 3.2), c(0, 1, 2, 3)))       # binning without a loop
print(tabulate(c(1, 2, 2, 5)))
print(match(c("b", "z"), letters))                    # fast lookup
print(vapply(split(mtcars$mpg, mtcars$cyl), mean, numeric(1)))

# ---- 4. Choosing the fastest correct tool ----
m1 <- matrix(runif(1e6), ncol = 100)
time_it("apply(m, 2, mean)", apply(m1, 2, mean))
time_it("colMeans(m)", colMeans(m1))
lst <- as.list(1:1e5)
time_it("sapply over 1e5 items", sapply(lst, function(i) i * 2))
time_it("unlist then vectorise", unlist(lst) * 2)
words <- sample(c("apple", "banana", "cherry"), 1e5, replace = TRUE)
time_it("paste0 in loop (1e4)", { s <- character(1e4); for (i in 1:1e4) s[i] <- paste0("id_", i) })
time_it("vectorised paste0", paste0("id_", 1:1e4))
time_it("table() on 1e5 strings", table(words))

# ---- 5. Micro-benchmarking with the bench package ----
if (requireNamespace("bench", quietly = TRUE)) {
  res <- bench::mark(
    sqrt = sqrt(x[1:1e4]),
    power = x[1:1e4]^0.5,
    iterations = 50
  )
  print(res[, c("expression", "median", "mem_alloc")])
}

# ---- 6. Profiling ----
prof_file <- tempfile()
Rprof(prof_file)
invisible(replicate(20, sort(runif(1e5))))
Rprof(NULL)
print(head(summaryRprof(prof_file)$by.self, 3))
# In RStudio: profvis::profvis({ ... }) shows an interactive flame graph.

# ---- 7. Memory ----
print(object.size(x), units = "MB")
print(object.size(as.integer(x * 100)), units = "MB")   # integers use half the memory
y <- x                                                  # no copy yet (copy-on-modify)
y[1] <- 0                                               # now a copy is made
rm(y); invisible(gc())

# ---- 8. data.table: fast grouped operations on big tables ----
library(data.table)
N <- 2e6
dt <- data.table(id = sample(1e4, N, replace = TRUE), grp = sample(letters[1:5], N, replace = TRUE),
                 value = rnorm(N))
df <- as.data.frame(dt)
time_it("aggregate() base R", aggregate(value ~ grp, data = df, FUN = mean))
time_it("tapply()", tapply(df$value, df$grp, mean))
time_it("data.table dt[, mean(value), by = grp]", dt[, .(mean = mean(value)), by = grp])
suppressPackageStartupMessages(library(dplyr))
time_it("dplyr group_by + summarise", df |> group_by(grp) |> summarise(mean = mean(value)))

# data.table syntax: DT[i, j, by]  ->  "take DT, subset rows by i, compute j, grouped by by"
print(dt[value > 2, .N, by = grp][order(grp)])
dt[, z := round((value - mean(value)) / sd(value), 3), by = grp]   # add a column by reference
print(dt[1:3])
setkey(dt, id)
print(dt[.(42L), .(n = .N, avg = mean(value))])                    # keyed (binary search) lookup

# ---- 9. Parallel processing ----
library(parallel)
cores <- min(2, detectCores())
slow <- function(i) { Sys.sleep(0.05); i^2 }
time_it("lapply, 8 tasks", lapply(1:8, slow))
if (.Platform$OS.type == "unix") {
  time_it(sprintf("mclapply, %d cores", cores), mclapply(1:8, slow, mc.cores = cores))
}
# Cross-platform: cl <- makeCluster(2); parLapply(cl, 1:8, slow); stopCluster(cl)
# The future + furrr packages give a single API for all back ends.

# ---- 10. Rules of thumb ----
# 1. Make it correct, then measure, then optimise the slowest part only.
# 2. Vectorise; use built-ins written in C (rowSums, cumsum, pmax, match, tabulate).
# 3. Preallocate; never grow objects in a loop.
# 4. For large tables use data.table, or arrow/duckdb for data larger than memory.
# 5. Rcpp lets you write the hot loop in C++ when nothing else is fast enough.
