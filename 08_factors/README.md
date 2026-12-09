# 08 Factors

Factors store categorical data: a fixed set of possible values (levels), such as gender, blood group or rating. They matter because R's modelling and plotting functions treat factors differently from plain strings.

## Files

| File | What it is |
|------|------------|
| `08_factors.R` | Creating factors, ordering levels, relabelling, `cut()`, group summaries, dummy variables |
| `08_factors.py` | pandas `Categorical` version |

## Theory

### How a factor is stored

A factor is an **integer vector** with a `levels` attribute (the category names) and class `"factor"`. `factor(c("b", "a", "b"))` stores `2 1 2` with levels `"a" "b"`. This saves memory and lets R know every possible category, including ones that do not occur in the data (so `table()` shows zero counts).

### Unordered vs ordered

- Nominal data (colour, city): `factor(x)`. Only equality comparisons make sense.
- Ordinal data (low < medium < high): `factor(x, levels = ..., ordered = TRUE)`. Now `<`, `>`, `max()` and `sort()` respect the order.

By default levels are sorted alphabetically. Set `levels =` explicitly whenever order matters: it controls table order, plot axis order and the reference level in regression.

### Common operations

| Task | Function |
|------|----------|
| See categories | `levels()`, `nlevels()` |
| Rename | `levels(f)[i] <- "new"` or `factor(f, labels = ...)` |
| Drop unused | `droplevels()` |
| Change reference level | `relevel(f, ref = "x")` |
| Numbers to bins | `cut(x, breaks, labels)` |
| Combine two factors | `interaction(a, b)` |

The **forcats** package (part of the tidyverse) adds friendlier helpers: `fct_infreq()`, `fct_lump()`, `fct_recode()`, `fct_reorder()`.

### The classic pitfall

`as.numeric(factor(c("10", "20")))` returns the codes `1 2`, not `10 20`. Convert via character first: `as.numeric(as.character(f))`. Since R 4.0, `data.frame()` and `read.csv()` no longer turn strings into factors by default (`stringsAsFactors = FALSE`), which removed the most common source of this bug.

### Factors in models

In `lm()` and `glm()`, a factor with k levels becomes k - 1 dummy (0/1) columns, with the first level as the baseline. `model.matrix()` shows the encoding. In Python you do this explicitly with `pd.get_dummies(drop_first=True)` or scikit-learn's `OneHotEncoder`; statsmodels formulas do it automatically like R.

## R vs Python side by side

| Task | R | pandas |
|------|---|--------|
| Create | `factor(x)` | `pd.Categorical(x)` or `astype("category")` |
| Levels | `levels(f)` | `f.categories` |
| Codes | `as.integer(f)` (from 1) | `f.codes` (from 0) |
| Ordered | `factor(x, levels, ordered = TRUE)` | `pd.Categorical(x, categories, ordered=True)` |
| Rename | `levels(f)[2] <- "mid"` | `f.rename_categories({...})` |
| Drop unused | `droplevels(f)` | `s.cat.remove_unused_categories()` |
| Bin numbers | `cut(x, breaks, labels)` | `pd.cut(x, bins, labels)` |
| Counts | `table(f)` | `s.value_counts()` |
| Group mean | `tapply(y, f, mean)` | `y.groupby(f).mean()` |
| Dummies | `model.matrix(~ f)` | `pd.get_dummies(f, drop_first=True)` |

## Exercises

1. Turn `c("low", "high", "medium", "low")` into an ordered factor and sort it.
2. Use `cut()` to label `mtcars$hp` as "low", "medium", "high" using the tertiles from `quantile()`.
3. Count how many cars of each gear count (`mtcars$gear`) there are, with levels 3, 4, 5, 6 (6 should show 0).
