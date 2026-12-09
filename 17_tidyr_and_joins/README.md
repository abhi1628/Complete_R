# 17 Reshaping with tidyr and Combining Tables with Joins

Real data rarely arrives tidy. **tidyr** reshapes it (wide to long and back, splitting columns, filling gaps, nesting) and dplyr's **join** functions combine related tables, just like SQL.

## Files

| File | What it is |
|------|------------|
| `17_tidyr_joins.R` | `pivot_longer`, `pivot_wider`, `separate_wider_*`, `unite`, `fill`, `complete`, `nest`/`unnest`, all join types, `join_by()` rolling joins, `bind_rows` |
| `17_tidyr_joins.py` | pandas `melt`, `pivot`, `explode`, `ffill`, `reindex`, `merge`, `merge_asof`, `concat` |

## Theory

### Tidy data rules

1. Each variable is a column.
2. Each observation is a row.
3. Each value is a single cell.

A table with columns `maths`, `science`, `art` breaks rule 1, because "subject" is a variable spread across column names. `pivot_longer()` fixes that. Wide format is still useful for presentation and for some models, so `pivot_wider()` goes the other way.

### Pivoting

- `pivot_longer(cols, names_to, values_to)`: many columns into key/value pairs. `names_pattern` or `names_sep` split column names that hold several variables; `.value` keeps part of the name as a column name.
- `pivot_wider(names_from, values_from, values_fill)`: key/value pairs into columns. If several rows map to the same cell, supply `values_fn` to aggregate.

### Cleaning helpers

| Function | Does |
|----------|------|
| `separate_wider_delim()`, `separate_wider_regex()` | split one column into several |
| `separate_longer_delim()` | split into several rows |
| `unite()` | paste columns together |
| `fill()` | carry the last non-missing value down (or up) |
| `replace_na()`, `drop_na()` | handle `NA` |
| `complete()` | add missing combinations of values |
| `expand_grid()` | all combinations |

`separate()` and `extract()` are the older versions, still common in existing code.

### Nesting

`nest()` puts each group's rows into a **list-column** of small data frames. Combined with `purrr::map()`, this gives the "many models" pattern: fit one model per group and keep the results next to the data. `unnest()`, `unnest_wider()` and `unnest_longer()` reverse it and also flatten JSON-like lists.

### Joins

| Join | Keeps |
|------|-------|
| `inner_join(x, y)` | rows with a match in both |
| `left_join(x, y)` | all of `x`, matched columns from `y` (most common) |
| `right_join(x, y)` | all of `y` |
| `full_join(x, y)` | all rows from both |
| `semi_join(x, y)` | rows of `x` that have a match (no columns added) |
| `anti_join(x, y)` | rows of `x` with **no** match (great for finding problems) |

`by = join_by(a == b)` joins on differently named keys; `join_by()` also supports inequality conditions, `between()`, `within()`, `overlaps()` and **rolling joins** with `closest()`. Always check that keys are unique where you expect them to be: dplyr 1.1 warns about unexpected many-to-many matches, and pandas has `validate=`.

`bind_rows()` stacks tables (matching columns by name, filling `NA`), `bind_cols()` puts them side by side, and `union()`, `intersect()`, `setdiff()` treat tables as sets of rows.

## R vs Python side by side

| Task | tidyr / dplyr | pandas |
|------|---------------|--------|
| Wide to long | `pivot_longer(df, a:c, names_to = "k", values_to = "v")` | `df.melt(id_vars="id", var_name="k", value_name="v")` |
| Long to wide | `pivot_wider(df, names_from = k, values_from = v)` | `df.pivot(index="id", columns="k", values="v")` |
| Wide with aggregation | `pivot_wider(..., values_fn = sum)` | `df.pivot_table(..., aggfunc="sum")` |
| Split column | `separate_wider_delim(df, x, " ", names = c("a","b"))` | `df.x.str.split(" ", expand=True)` |
| Split into rows | `separate_longer_delim(df, x, ",")` | `df.assign(x=df.x.str.split(",")).explode("x")` |
| Fill down | `fill(df, x)` | `df.x.ffill()` |
| Replace NA | `replace_na(list(x = 0))` | `df.fillna({"x": 0})` |
| All combinations | `complete(df, a, b)` | `reindex(pd.MultiIndex.from_product(...))` |
| Nest / per-group model | `nest()` + `map()` | `groupby().apply()` |
| Flatten dicts | `unnest_wider(col)` | `pd.json_normalize(col)` |
| Inner / left / full join | `inner_join`, `left_join`, `full_join` | `merge(how="inner" / "left" / "outer")` |
| Semi join | `semi_join(x, y, by = "k")` | `x[x.k.isin(y.k)]` |
| Anti join | `anti_join(x, y, by = "k")` | `x[~x.k.isin(y.k)]` |
| Different key names | `join_by(a == b)` | `left_on="a", right_on="b"` |
| Rolling join | `join_by(closest(x >= y))` | `pd.merge_asof()` |
| Stack tables | `bind_rows(a, b)` | `pd.concat([a, b])` |

## Exercises

1. Reshape the built-in `relig_income` (tidyr) or `WorldPhones` data to long form and find the biggest category.
2. Use `anti_join()` to find products in an orders table that are missing from a products table.
3. Nest `mtcars` by `gear`, fit `lm(mpg ~ hp)` in each group and report the R-squared values.
