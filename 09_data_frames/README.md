# 09 Data Frames

The data frame is R's table: a list of equal-length column vectors, where each column can have its own type. It is the structure you will use for almost all real data analysis. This topic uses base R; topics 16 and 17 show the tidyverse way.

## Files

| File | What it is |
|------|------------|
| `09_data_frames.R` | Create, inspect, select, filter, add columns, sort, group, merge, handle `NA`, tibbles |
| `09_data_frames.py` | The pandas equivalent of every section |

The Day 1 notebook in `01_basics/` also builds the BMI data frame used here.

## Theory

### What a data frame is

Technically a data frame is a **list** of vectors of equal length, with `names` (column names), `row.names`, and class `"data.frame"`. Because it is a list, `lapply()` and `sapply()` iterate over columns. Because it also behaves like a matrix, `df[rows, cols]` indexing works.

### Indexing cheat sheet

| Expression | Returns |
|------------|---------|
| `df$col`, `df[["col"]]` | a column as a vector |
| `df["col"]` | a one-column data frame |
| `df[i, ]` | row(s) `i` as a data frame |
| `df[, j]` | column(s) `j` (drops to a vector if one column) |
| `df[df$x > 5, ]` | rows matching a condition |
| `subset(df, x > 5, select = c(a, b))` | convenient for interactive use |

### Derived columns

Arithmetic on columns is vectorised: `df$bmi <- df$weight / df$height^2` computes every row at once. Inside `data.frame(...)` you **cannot** refer to columns being created in the same call; that is why the Day 1 notebook's second version (using `weight[1]` inside `data.frame()`) fails in a fresh session. `tibble()` does allow it.

### Grouping and joining in base R

- `aggregate(y ~ group, data, FUN)` for grouped summaries.
- `tapply(x, group, FUN)` for a single vector.
- `table(a, b)` for counts and cross-tabulations.
- `split(df, df$g)` followed by `lapply()` for anything custom.
- `merge(x, y, by = "key", all.x = TRUE)` for joins (`all = TRUE` is a full outer join).

### Missing data

`is.na(df)`, `colSums(is.na(df))`, `complete.cases(df)` and `na.omit(df)` find and remove missing values. Replace with `df$x[is.na(df$x)] <- value`.

### tibble

A tibble (from the tibble package) is a modern data frame: it never converts strings, never changes column names, prints only the first rows with column types, and complains instead of partially matching `$` names. It is what dplyr and readr return.

## R vs Python side by side

| Task | base R | pandas |
|------|--------|--------|
| Create | `data.frame(a = 1:3, b = c("x","y","z"))` | `pd.DataFrame({"a": [1,2,3], "b": [...]})` |
| Structure | `str(df)` | `df.info()` |
| Summary | `summary(df)` | `df.describe()` |
| Size | `dim(df)` | `df.shape` |
| Column | `df$a` | `df["a"]` |
| Row by position | `df[1, ]` | `df.iloc[0]` |
| Filter | `df[df$a > 1, ]` | `df[df["a"] > 1]` |
| Filter + select | `subset(df, a > 1, select = b)` | `df.query("a > 1")["b"]` |
| New column | `df$c <- df$a * 2` | `df["c"] = df["a"] * 2` |
| Drop column | `df$c <- NULL` | `df.drop(columns="c")` |
| Rename | `names(df)[2] <- "new"` | `df.rename(columns={"b": "new"})` |
| Sort | `df[order(-df$a), ]` | `df.sort_values("a", ascending=False)` |
| Group mean | `aggregate(a ~ g, df, mean)` | `df.groupby("g")["a"].mean()` |
| Cross-tab | `table(df$g, df$h)` | `pd.crosstab(df.g, df.h)` |
| Join | `merge(x, y, by = "k", all.x = TRUE)` | `x.merge(y, on="k", how="left")` |
| Append rows | `rbind(df1, df2)` | `pd.concat([df1, df2])` |
| Missing count | `colSums(is.na(df))` | `df.isna().sum()` |
| Drop NA | `na.omit(df)` | `df.dropna()` |

## Exercises

1. Using `mtcars`, list cars with `mpg > 25` sorted by horsepower.
2. Compute the average `mpg` per number of cylinders with `aggregate()` and with `tapply()`.
3. Add a column `power_to_weight = hp / wt` and show the top 5 cars by it.
