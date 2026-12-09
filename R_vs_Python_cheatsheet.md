# R vs Python Cheat Sheet

The most useful translations from the 24 topics on one page. Python columns assume `import numpy as np`, `import pandas as pd`.

## Language basics

| Concept | R | Python |
|---------|---|--------|
| Assignment | `x <- 5` | `x = 5` |
| Comment | `# text` | `# text` |
| Print | `print(x)`, `cat("a", x, "\n")` | `print("a", x)` |
| String formatting | `sprintf("%.2f", x)`, `glue("{x}")` | `f"{x:.2f}"` |
| Integer / double | `5L` / `5` | `5` / `5.0` |
| Boolean | `TRUE`, `FALSE` | `True`, `False` |
| Missing | `NA` | `None`, `np.nan`, `pd.NA` |
| Nothing | `NULL` | `None` |
| Type | `class(x)`, `typeof(x)` | `type(x)` |
| Power | `2^3` | `2 ** 3` |
| Integer division, modulo | `%/%`, `%%` | `//`, `%` |
| And / or (scalar) | `&&`, `\|\|` | `and`, `or` |
| And / or (vector) | `&`, `\|` | `&`, `\|` (NumPy/pandas) |
| Not | `!x` | `not x`, `~x` (arrays) |
| Membership | `x %in% y` | `x in y`, `np.isin(x, y)` |
| Indexing starts at | 1 | 0 |
| Negative index | drops that element | counts from the end |
| Help | `?mean` | `help(len)` |

## Control flow and functions

| Concept | R | Python |
|---------|---|--------|
| If | `if (x > 0) { } else if (x < 0) { } else { }` | `if x > 0: ... elif x < 0: ... else: ...` |
| Inline if | `if (c) a else b` | `a if c else b` |
| Vector if | `ifelse(c, a, b)` | `np.where(c, a, b)` |
| Switch | `switch(x, a = 1, b = 2)` | `match x: case "a": ...` |
| For | `for (i in seq_along(x))` | `for i, v in enumerate(x):` |
| While / repeat | `while (c) { }`, `repeat { break }` | `while c:`, `while True: break` |
| Skip | `next` | `continue` |
| Function | `f <- function(x, n = 2) x^n` | `def f(x, n=2): return x ** n` |
| Lambda | `\(x) x + 1` | `lambda x: x + 1` |
| Varargs | `...` | `*args, **kwargs` |
| Modify outer variable | `<<-` | `nonlocal`, `global` |
| Raise error | `stop("msg")` | `raise ValueError("msg")` |
| Catch | `tryCatch(expr, error = function(e) ...)` | `try: ... except Exception as e: ...` |
| Clean-up | `on.exit()`, `finally =` | `finally:`, `with` |

## Data structures

| Concept | R | Python |
|---------|---|--------|
| Vector | `c(1, 2, 3)` | `np.array([1, 2, 3])` |
| Range | `1:10`, `seq(0, 1, by = 0.1)` | `range(1, 11)`, `np.arange(0, 1.1, 0.1)` |
| Repeat | `rep(x, 3)` | `[x] * 3`, `np.tile(x, 3)` |
| Length | `length(x)` | `len(x)` |
| Named list | `list(a = 1, b = "x")` | `{"a": 1, "b": "x"}` |
| List element | `l$a`, `l[["a"]]` | `d["a"]` |
| Matrix | `matrix(1:6, nrow = 2)` | `np.arange(1, 7).reshape(2, 3, order="F")` |
| Matrix product | `A %*% B` | `A @ B` |
| Factor | `factor(x, levels = ...)` | `pd.Categorical(x, categories=...)` |
| Data frame | `data.frame(a = 1:3)`, `tibble()` | `pd.DataFrame({"a": [1, 2, 3]})` |

## Data frames: base R / dplyr / pandas

| Task | base R | dplyr / tidyr | pandas |
|------|--------|---------------|--------|
| Structure | `str(df)` | `glimpse(df)` | `df.info()` |
| Column | `df$a` | `pull(df, a)` | `df["a"]` |
| Filter rows | `df[df$a > 1, ]` | `filter(df, a > 1)` | `df[df.a > 1]` |
| Select columns | `df[, c("a", "b")]` | `select(df, a, b)` | `df[["a", "b"]]` |
| New column | `df$c <- df$a * 2` | `mutate(df, c = a * 2)` | `df.assign(c=df.a * 2)` |
| Sort | `df[order(-df$a), ]` | `arrange(df, desc(a))` | `df.sort_values("a", ascending=False)` |
| Group summary | `aggregate(a ~ g, df, mean)` | `df \|> group_by(g) \|> summarise(m = mean(a))` | `df.groupby("g").a.mean()` |
| Count | `table(df$g)` | `count(df, g)` | `df.g.value_counts()` |
| Join | `merge(x, y, by = "k", all.x = TRUE)` | `left_join(x, y, by = "k")` | `x.merge(y, on="k", how="left")` |
| Stack | `rbind(a, b)` | `bind_rows(a, b)` | `pd.concat([a, b])` |
| Wide to long | `reshape()` | `pivot_longer()` | `melt()` |
| Long to wide | `reshape()` | `pivot_wider()` | `pivot()` |
| Missing count | `colSums(is.na(df))` | `summarise(across(everything(), \(x) sum(is.na(x))))` | `df.isna().sum()` |
| Read CSV | `read.csv("f.csv")` | `read_csv("f.csv")` | `pd.read_csv("f.csv")` |
| Write CSV | `write.csv(df, "f.csv", row.names = FALSE)` | `write_csv(df, "f.csv")` | `df.to_csv("f.csv", index=False)` |

## Functional programming

| Task | R | Python |
|------|---|--------|
| Map to list | `lapply(x, f)`, `map(x, f)` | `[f(v) for v in x]` |
| Map to numbers | `vapply(x, f, numeric(1))`, `map_dbl(x, f)` | `np.array([f(v) for v in x])` |
| Two inputs | `mapply(f, x, y)`, `map2(x, y, f)` | `list(map(f, x, y))` |
| Filter | `Filter(p, x)`, `keep(x, p)` | `[v for v in x if p(v)]` |
| Reduce | `Reduce(f, x)`, `reduce(x, f)` | `functools.reduce(f, x)` |
| Apply over rows | `apply(m, 1, f)` | `np.apply_along_axis(f, 1, m)` |

## Strings and dates

| Task | R | Python |
|------|---|--------|
| Join | `paste(a, b)`, `paste0()` | `" ".join([a, b])`, `a + b` |
| Split | `strsplit(s, ",")[[1]]` | `s.split(",")` |
| Replace (regex) | `gsub(p, r, s)`, `str_replace_all()` | `re.sub(p, r, s)` |
| Detect | `grepl(p, s)`, `str_detect()` | `re.search(p, s)` |
| Upper | `toupper(s)` | `s.upper()` |
| Trim | `trimws(s)` | `s.strip()` |
| Today | `Sys.Date()` | `date.today()` |
| Parse date | `as.Date("09/12/2026", "%d/%m/%Y")`, `dmy()` | `datetime.strptime(s, "%d/%m/%Y")` |
| Add month | `d %m+% months(1)` | `d + relativedelta(months=1)` |

## Statistics and models

| Task | R | Python |
|------|---|--------|
| Mean, sd | `mean(x)`, `sd(x)` | `np.mean(x)`, `np.std(x, ddof=1)` |
| Quantiles | `quantile(x)` | `np.quantile(x, [...])` |
| Seed | `set.seed(1)` | `rng = np.random.default_rng(1)` |
| Random normal | `rnorm(10)` | `rng.normal(size=10)` |
| Sample | `sample(x, 5)` | `rng.choice(x, 5, replace=False)` |
| Normal cdf / quantile | `pnorm()`, `qnorm()` | `stats.norm.cdf()`, `stats.norm.ppf()` |
| t-test | `t.test(y ~ g)` | `stats.ttest_ind(a, b, equal_var=False)` |
| Chi-squared | `chisq.test(tab)` | `stats.chi2_contingency(tab)` |
| Correlation | `cor(x, y)` | `np.corrcoef(x, y)[0, 1]` |
| Linear model | `lm(y ~ x, data = df)` | `smf.ols("y ~ x", data=df).fit()` |
| Logistic model | `glm(y ~ x, family = binomial)` | `smf.logit("y ~ x", df).fit()` |
| Predict | `predict(fit, newdata)` | `fit.predict(newdata)` |

## Plots

| Task | base R | ggplot2 | Python |
|------|--------|---------|--------|
| Scatter | `plot(x, y)` | `geom_point()` | `plt.scatter()`, `sns.scatterplot()` |
| Line | `plot(x, y, type = "l")` | `geom_line()` | `plt.plot()` |
| Histogram | `hist(x)` | `geom_histogram()` | `plt.hist()`, `sns.histplot()` |
| Box plot | `boxplot(y ~ g)` | `geom_boxplot()` | `sns.boxplot()` |
| Bar | `barplot(table(x))` | `geom_bar()`, `geom_col()` | `plt.bar()`, `sns.countplot()` |
| Panels | `par(mfrow = c(2, 2))` | `facet_wrap(~ g)` | `plt.subplots(2, 2)`, `sns.relplot(col=)` |
| Save | `png("f.png"); ...; dev.off()` | `ggsave("f.png")` | `fig.savefig("f.png")` |

## Tooling

| Task | R | Python |
|------|---|--------|
| Install package | `install.packages("x")` | `pip install x` |
| Load | `library(x)` | `import x` |
| One function | `x::f()` | `from x import f` |
| Project environment | renv | venv, uv |
| Tests | testthat | pytest |
| Docs in code | roxygen2 `#'` | docstrings |
| Notebook / report | R Markdown, Quarto | Jupyter, Quarto |
| Run a script | `Rscript file.R` | `python file.py` |
