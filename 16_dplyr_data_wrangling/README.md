# 16 Data Wrangling with dplyr

dplyr is the tidyverse package for data manipulation. It gives you a small set of verbs that each do one thing, joined together with the pipe. It is the R counterpart of pandas, and the table below is effectively a dplyr-to-pandas translation guide.

## Files

| File | What it is |
|------|------------|
| `16_dplyr.R` | `filter`, `select`, `mutate`, `case_when`, `across`, `arrange`, `group_by`/`summarise`, `.by`, `count`, `slice_*`, window functions, joins, tidy evaluation |
| `16_dplyr.py` | pandas versions of every example on the same `mtcars` data |

## Theory

### Tidy data

dplyr expects **tidy data**: each variable is a column, each observation is a row, each value is a cell. Topic 17 covers reshaping untidy data into this form.

### The verbs

| Verb | Does | Rows/columns |
|------|------|--------------|
| `filter()` | keep rows matching conditions | rows |
| `slice()`, `slice_max()`, `slice_min()`, `slice_sample()` | keep rows by position or rank | rows |
| `arrange()` | sort rows | rows |
| `distinct()` | unique rows | rows |
| `select()` | keep, drop or rename columns | columns |
| `rename()`, `relocate()` | rename, move columns | columns |
| `mutate()` | add or change columns | columns |
| `summarise()` | collapse to one row per group | both |
| `group_by()` / `.by =` | make following verbs work per group | |
| `count()` | shortcut for group + count | |
| `*_join()` | combine tables | |

Every verb takes a data frame as its first argument and returns a new data frame, which is what makes piping work.

### The pipe

`x |> f(y)` means `f(x, y)`. Read `|>` as "then": *take cars, then filter, then group, then summarise*. The native pipe `|>` was added in R 4.1; the older magrittr pipe `%>%` behaves almost the same and is still common in existing code.

### Helpers worth knowing

- **Selection helpers:** `starts_with()`, `ends_with()`, `contains()`, `matches()`, `where(is.numeric)`, `everything()`, ranges `a:d`, negation `-col`.
- **Conditional values:** `if_else()` (type-strict `ifelse`), `case_when()` (many branches), `case_match()` (recode values), `coalesce()` (first non-missing).
- **Many columns at once:** `across(cols, fn)` inside `mutate()` or `summarise()`.
- **Window functions** (work within groups): `lag()`, `lead()`, `cumsum()`, `row_number()`, `min_rank()`, `dense_rank()`, `ntile()`.
- **Counting:** `n()`, `n_distinct()`.

### Tidy evaluation

dplyr lets you write bare column names (`filter(mpg > 25)`) because it evaluates arguments inside the data frame ("data masking"). When you write your own functions, wrap column arguments in `{{ }}` ("embracing"). When the column name is a string, use `.data[[name]]`.

### dplyr vs base R vs data.table

Base R can do everything (topic 09) but with less consistent syntax. data.table (topic 22) is faster on very large data with a compact `dt[i, j, by]` syntax. dplyr can also run against databases (dbplyr), Spark (sparklyr), Arrow and DuckDB with the same code.

## R vs Python side by side

| Task | dplyr | pandas |
|------|-------|--------|
| Filter rows | `filter(df, a > 1, b == "x")` | `df.query('a > 1 and b == "x"')` |
| Select columns | `select(df, a, b)` | `df[["a", "b"]]` |
| Drop columns | `select(df, -c)` | `df.drop(columns="c")` |
| Columns by pattern | `select(df, starts_with("d"))` | `df.filter(regex="^d")` |
| New column | `mutate(df, c = a * 2)` | `df.assign(c=lambda d: d.a * 2)` |
| If/else column | `if_else(a > 1, "y", "n")` | `np.where(df.a > 1, "y", "n")` |
| Many branches | `case_when(a > 2 ~ "h", a > 1 ~ "m", .default = "l")` | `np.select([...], [...], default="l")` |
| Same fn on many columns | `mutate(across(c(a, b), f))` | `df.assign(**{c: f(df[c]) for c in cols})` |
| Sort | `arrange(df, desc(a))` | `df.sort_values("a", ascending=False)` |
| Group summary | `df \|> group_by(g) \|> summarise(m = mean(a))` | `df.groupby("g").agg(m=("a", "mean"))` |
| Count | `count(df, g)` | `df.value_counts("g")` |
| Unique rows | `distinct(df, a, b)` | `df[["a","b"]].drop_duplicates()` |
| Top n | `slice_max(df, a, n = 3)` | `df.nlargest(3, "a")` |
| Sample | `slice_sample(df, n = 3)` | `df.sample(3)` |
| Lag | `lag(a)` | `df.a.shift()` |
| Rank in group | `group_by(g) \|> mutate(r = min_rank(desc(a)))` | `df.groupby("g").a.rank(method="min", ascending=False)` |
| Group mean as column | `group_by(g) \|> mutate(m = mean(a))` | `df.groupby("g").a.transform("mean")` |
| Rolling mean | `slider::slide_dbl()` or lag sums | `df.a.rolling(3).mean()` |
| Extract column | `pull(df, a)` | `df["a"].tolist()` |
| Left join | `left_join(x, y, by = "k")` | `x.merge(y, on="k", how="left")` |

## Exercises

1. For each `gear` value in `mtcars`, find the car with the best `mpg` and its `hp`.
2. Add a column with each car's `hp` as a percentage of the maximum `hp` within its `cyl` group.
3. Write a function `top_n_by(data, group, value, n)` using `{{ }}` that returns the top `n` rows per group.
