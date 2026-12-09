# 19 Statistics and Probability

R was built by statisticians, and statistics is where it shines: almost every classical test is one function call in base R. This topic covers descriptive statistics, probability distributions, simulation, confidence intervals and hypothesis testing.

## Files

| File | What it is |
|------|------------|
| `19_statistics.R` | Descriptive stats, d/p/q/r distribution functions, sampling, Monte Carlo, CLT, confidence intervals, bootstrap, t / proportion / chi-squared / ANOVA / non-parametric tests, power, multiple testing |
| `19_statistics.py` | NumPy, SciPy and statsmodels equivalents |

## Theory

### Descriptive statistics

- **Centre:** mean (sensitive to outliers), median (robust), mode.
- **Spread:** variance and standard deviation (R's `var()` and `sd()` divide by n - 1), IQR, MAD, range.
- **Shape:** skewness (asymmetry), kurtosis (tail weight).
- **Relationship:** covariance, Pearson correlation (linear), Spearman (rank-based, monotonic).

### Distribution functions

Every distribution in R has four functions sharing a prefix:

| Prefix | Gives | Normal | Binomial | SciPy |
|--------|-------|--------|----------|-------|
| `d` | density / probability mass | `dnorm(x)` | `dbinom(k, n, p)` | `.pdf()` / `.pmf()` |
| `p` | cumulative probability P(X <= x) | `pnorm(x)` | `pbinom(k, n, p)` | `.cdf()` |
| `q` | quantile (inverse of p) | `qnorm(0.975)` | `qbinom()` | `.ppf()` |
| `r` | random draws | `rnorm(n)` | `rbinom()` | `.rvs()` |

Available: `norm`, `binom`, `pois`, `unif`, `exp`, `t`, `chisq`, `f`, `gamma`, `beta`, `lnorm`, `geom`, `hyper`, `nbinom`, `weibull`, `cauchy`, `logis`.

### Simulation

`set.seed()` makes random results reproducible. `sample()` draws with or without replacement, `replicate(n, expr)` repeats an experiment. Monte Carlo simulation estimates probabilities that are hard to compute exactly, and the bootstrap resamples the data to estimate the uncertainty of any statistic.

**Central limit theorem:** the mean of n independent draws is approximately normal with standard error sigma / sqrt(n), whatever the original distribution (the script demonstrates it with exponential data).

### Confidence intervals

A 95% CI for a mean is `mean +/- t(0.975, n-1) * sd / sqrt(n)`. Interpretation: if we repeated the study many times, 95% of intervals built this way would contain the true mean.

### Hypothesis testing workflow

1. State H0 (no effect) and H1.
2. Choose a test that fits the data type and design.
3. Check assumptions (normality, equal variance, independence, expected counts).
4. Compute the p-value: the probability of data at least this extreme if H0 were true.
5. Report the effect size and confidence interval, not just "significant".

| Question | Parametric | Non-parametric |
|----------|-----------|----------------|
| One mean vs a value | `t.test(x, mu = )` | `wilcox.test(x, mu = )` |
| Two independent groups | `t.test(y ~ g)` (Welch by default) | `wilcox.test(y ~ g)` (Mann-Whitney) |
| Paired measurements | `t.test(a, b, paired = TRUE)` | `wilcox.test(a, b, paired = TRUE)` |
| 3+ groups | `aov()` + `TukeyHSD()` | `kruskal.test()` |
| Two categorical variables | `chisq.test(table)` | `fisher.test(table)` |
| One proportion | `prop.test()`, `binom.test()` | |
| Normality | `shapiro.test()` | |
| Correlation | `cor.test()` | `cor.test(method = "spearman")` |

When you run many tests, adjust p-values with `p.adjust()` (Bonferroni controls family-wise error; Benjamini-Hochberg controls the false discovery rate). Use `power.t.test()` and `power.prop.test()` before collecting data to choose a sample size.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Sample sd | `sd(x)` | `np.std(x, ddof=1)` |
| Quantiles | `quantile(x, p)` | `np.quantile(x, p)` |
| Summary | `summary(x)` | `pd.Series(x).describe()` |
| Correlation matrix | `cor(df)` | `df.corr()` |
| Normal cdf / quantile | `pnorm(1.96)`, `qnorm(0.975)` | `stats.norm.cdf(1.96)`, `stats.norm.ppf(0.975)` |
| Binomial pmf | `dbinom(3, 10, 0.5)` | `stats.binom.pmf(3, 10, 0.5)` |
| Random normal | `rnorm(n, 50, 10)` | `rng.normal(50, 10, n)` |
| Seed | `set.seed(1)` | `np.random.default_rng(1)` |
| Sample | `sample(x, n, replace = TRUE)` | `rng.choice(x, n, replace=True)` |
| Repeat experiment | `replicate(n, expr)` | vectorise with arrays, or a comprehension |
| t-test | `t.test(y ~ g)` | `stats.ttest_ind(a, b, equal_var=False)` |
| Paired | `t.test(a, b, paired = TRUE)` | `stats.ttest_rel(a, b)` |
| Chi-squared | `chisq.test(table)` | `stats.chi2_contingency(table)` |
| ANOVA | `aov(y ~ g)` | `stats.f_oneway(*groups)`, `statsmodels.formula.api.ols` + `anova_lm` |
| Tukey | `TukeyHSD(fit)` | `stats.tukey_hsd()` |
| Mann-Whitney | `wilcox.test(y ~ g)` | `stats.mannwhitneyu(a, b)` |
| Kruskal-Wallis | `kruskal.test()` | `stats.kruskal()` |
| Shapiro | `shapiro.test(x)` | `stats.shapiro(x)` |
| Bootstrap CI | `replicate()` + `quantile()`, or `boot` package | `stats.bootstrap()` |
| Power | `power.t.test()` | `statsmodels.stats.power.TTestIndPower` |
| Adjust p-values | `p.adjust(p, "BH")` | `multipletests(p, method="fdr_bh")` |

## Exercises

1. Simulate 10,000 rolls of two dice and compare the distribution of the sum with the exact probabilities.
2. Test whether `Sepal.Length` differs between the three `iris` species with ANOVA and Kruskal-Wallis. Do the conclusions agree?
3. How many people per group would you need to detect a 5-point difference in exam scores with sd 12, 90% power?
