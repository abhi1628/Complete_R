# 22 Performance and Vectorisation

R is fast when you work with whole vectors and slow when you push values through an interpreted loop one at a time. This topic measures the difference and introduces the tools for big data: data.table, profiling and parallel processing.

## Files

| File | What it is |
|------|------------|
| `22_performance.R` | Loop vs vectorised timings, preallocation, fast built-ins, `bench::mark`, `Rprof`, memory, data.table vs base vs dplyr, `mclapply` |
| `22_performance.py` | NumPy vectorisation, `cProfile`, pandas groupby, `concurrent.futures` |

## Theory

### Why vectorised code is faster

Each R-level operation has overhead: look up the function, check types, allocate the result. A loop over a million numbers pays that a million times. A vectorised function such as `sum(x^2)` pays it once and then loops in compiled C. The same is true in Python, where NumPy plays the role of R's vectorised built-ins.

| Instead of | Use |
|------------|-----|
| loop summing a vector | `sum()`, `cumsum()`, `rowSums()`, `colMeans()` |
| `ifelse()` for clipping | `pmin()`, `pmax()` |
| loop of `if` to bin values | `cut()`, `findInterval()` |
| loop to count | `table()`, `tabulate()` |
| loop to look up | `match()`, `%in%`, named-vector indexing |
| `apply(m, 2, mean)` | `colMeans(m)` |
| loop of `paste0()` | one vectorised `paste0()` |

### Preallocation

`out <- c(out, value)` copies the whole vector on every iteration, so the loop becomes O(n^2). Create the result at full size first (`numeric(n)`, `character(n)`, `vector("list", n)`) and fill it. In Python, `list.append()` is cheap (amortised O(1)) but `np.append()` copies like R's `c()`.

### Measure before optimising

- `system.time(expr)` for a rough timing.
- `bench::mark()` or `microbenchmark()` for repeated, precise comparisons that also check results are equal.
- `Rprof()` + `summaryRprof()`, or `profvis::profvis()`, to find which lines take the time.

### Memory

`object.size()` shows how big an object is. Integers use 4 bytes, doubles 8. R uses copy-on-modify: `y <- x` shares memory until one of them changes. `gc()` reports memory use and frees unused memory (R does this automatically).

### data.table

data.table is an enhanced data frame focused on speed and memory efficiency. Its syntax is `DT[i, j, by]`:

- `i` filters or orders rows,
- `j` selects or computes columns (`.(mean = mean(x))`, `.N` for counts),
- `by` groups.

`:=` adds or changes columns **by reference** without copying the table, and `setkey()` sorts the table so lookups use binary search. `fread()`/`fwrite()` are the fastest CSV readers and writers in R (topic 13). For data bigger than memory, use arrow or duckdb, both of which also work with dplyr syntax.

### Parallel processing

`parallel::mclapply()` forks worker processes on Linux and macOS; `parLapply()` with `makeCluster()` works everywhere. The future/furrr packages give one interface for local cores, clusters and the cloud. Parallelism helps when tasks are independent and each takes long enough to outweigh the start-up cost.

### Going further

Rcpp lets you write a slow loop in C++ with very little boilerplate and call it from R. It is how many fast CRAN packages are built.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Time once | `system.time(expr)` | `time.perf_counter()` |
| Benchmark | `bench::mark(a = ..., b = ...)` | `timeit.timeit()`, `%timeit` |
| Profile | `Rprof()`, `profvis()` | `cProfile`, `line_profiler`, `py-spy` |
| Object size | `object.size(x)` | `x.nbytes`, `sys.getsizeof()` |
| Clip values | `pmax(v, 0)` | `np.maximum(v, 0)` |
| Bin values | `findInterval(x, breaks)` | `np.digitize(x, bins)` |
| Count integers | `tabulate(x)` | `np.bincount(x)` |
| Fast grouped mean | `dt[, mean(v), by = g]` | `df.groupby("g").v.mean()`, polars |
| Modify column in place | `dt[, z := ...]` | `df["z"] = ...` |
| Fast CSV | `fread()` | `pd.read_csv(engine="pyarrow")`, `polars.read_csv()` |
| Larger than memory | arrow, duckdb | pyarrow, duckdb, polars lazy |
| Parallel map | `mclapply()`, `parLapply()`, `furrr::future_map()` | `ProcessPoolExecutor.map()`, `joblib` |
| Compiled code | Rcpp | Cython, Numba |

## Exercises

1. Write a loop and a vectorised version that count how many values in `runif(1e6)` are above 0.9, and compare with `bench::mark()`.
2. Profile a function that builds a 10,000-row data frame one row at a time with `rbind()`, then rewrite it to build the columns first.
3. With data.table, find the top 3 `id`s by total `value` within each `grp` in the script's 2-million-row table.
