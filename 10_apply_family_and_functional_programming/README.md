# 10 The Apply Family and Functional Programming

Instead of writing a loop, describe *what* to do to each element and let a function handle the iteration. This is the idiomatic R style, first with base R's `*apply` family and then with **purrr** from the tidyverse.

## Files

| File | What it is |
|------|------------|
| `10_apply_and_purrr.R` | `lapply`, `sapply`, `vapply`, `apply`, `mapply`, `tapply`, `Reduce`, `Filter`, purrr `map_*`, `safely`, `partial` |
| `10_apply_and_purrr.py` | Comprehensions, `map`, `functools`, `itertools` and pandas equivalents |

## Theory

### Base R apply family

| Function | Input | Output | Typical use |
|----------|-------|--------|-------------|
| `lapply(X, f)` | vector or list | list | general mapping |
| `sapply(X, f)` | vector or list | vector/matrix if possible, else list | interactive use |
| `vapply(X, f, FUN.VALUE)` | vector or list | declared type | code that must be predictable |
| `apply(M, margin, f)` | matrix/array | vector/matrix | row or column operations |
| `mapply(f, x, y)` / `Map(f, x, y)` | several vectors | vector / list | parallel iteration |
| `tapply(x, g, f)` | vector + grouping | array | grouped summaries |
| `rapply(L, f)` | nested list | list/vector | recursive mapping |

`sapply()` is convenient but its output type depends on the data (it may return a list when you expected a vector). Use `vapply()` or purrr's typed `map_*()` functions in functions you will reuse.

### Higher-order helpers

- `Reduce(f, x)` combines elements pairwise from left to right (`Reduce("+", 1:4)` is `((1+2)+3)+4`); `accumulate = TRUE` keeps the running results.
- `Filter(pred, x)`, `Find(pred, x)`, `Position(pred, x)`.
- `do.call(f, list_of_args)` calls a function with arguments stored in a list, as in `do.call(rbind, list_of_data_frames)`.

### purrr

purrr gives one consistent family:

| purrr | Returns | Base equivalent |
|-------|---------|-----------------|
| `map()` | list | `lapply()` |
| `map_dbl()`, `map_int()`, `map_chr()`, `map_lgl()` | typed vector | `vapply()` |
| `map2()`, `pmap()` | iterate over 2 or n inputs | `mapply()` |
| `imap()` | gives element and its name | `Map(f, x, names(x))` |
| `keep()`, `discard()`, `compact()` | filtered list | `Filter()` |
| `reduce()`, `accumulate()` | folded value | `Reduce()` |
| `safely()`, `possibly()`, `quietly()` | wrapped function that does not stop on error | `tryCatch()` |
| `partial()`, `compose()`, `negate()` | new function | write a closure |
| `list_rbind()` | data frame | `do.call(rbind, ...)` |

The `\(x) x + 1` lambda syntax (R 4.1+) and purrr's older `~ .x + 1` formula shorthand both create anonymous functions.

### Functional programming principles

1. **Functions are values**: pass them in and return them.
2. **Pure functions**: avoid side effects inside `map()`; return results instead.
3. **Composition**: build complex operations from small ones.

Python supports the same ideas, but the idiomatic Python tool is usually a list or dict comprehension rather than `map()`.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Map, list out | `lapply(x, f)` / `map(x, f)` | `[f(v) for v in x]` |
| Map, numbers out | `vapply(x, f, numeric(1))` / `map_dbl(x, f)` | `np.array([f(v) for v in x])` |
| Map over a named list | `imap(x, \(v, k) ...)` | `{k: f(v) for k, v in d.items()}` |
| Two inputs | `map2(x, y, f)` / `mapply(f, x, y)` | `map(f, x, y)`, `zip` |
| Filter | `Filter(p, x)` / `keep(x, p)` | `[v for v in x if p(v)]` |
| Fold | `Reduce(f, x)` / `reduce(x, f)` | `functools.reduce(f, x)` |
| Running fold | `accumulate(x, f)` | `itertools.accumulate(x, f)` |
| Grouped apply | `tapply(y, g, f)` | `df.groupby(g)[y].agg(f)` |
| Row / column apply | `apply(m, 1, f)` | `np.apply_along_axis`, `df.apply(f, axis=1)` |
| Partial | `partial(f, y = 5)` | `functools.partial(f, y=5)` |
| Error-safe map | `map(x, safely(f))` | `try`/`except` in a wrapper |

## Exercises

1. With `vapply()`, return the number of characters in each of `month.name`.
2. Use `map()` and `split()` to fit `lm(mpg ~ hp)` for each gear count in `mtcars` and extract the slopes with `map_dbl()`.
3. Use `Reduce()` with `merge()` to join four small data frames on a common `id`.
