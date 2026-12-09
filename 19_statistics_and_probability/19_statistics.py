"""19 Statistics and probability: scipy / numpy / statsmodels companion."""
import numpy as np
import pandas as pd
from scipy import stats
from statsmodels.stats.multitest import multipletests
from statsmodels.stats.power import TTestIndPower
from statsmodels.stats.proportion import proportions_ztest

rng = np.random.default_rng(2026)
mpg = np.array([21, 21, 22.8, 21.4, 18.7, 18.1, 14.3, 24.4, 22.8, 19.2, 17.8, 16.4, 17.3, 15.2, 10.4, 10.4,
                14.7, 32.4, 30.4, 33.9, 21.5, 15.5, 15.2, 13.3, 19.2, 27.3, 26, 30.4, 15.8, 19.7, 15, 21.4])
am = np.array([1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1])
cyl = np.array([6, 6, 4, 6, 8, 6, 8, 4, 4, 6, 6, 8, 8, 8, 8, 8, 8, 4, 4, 4, 4, 8, 8, 8, 8, 4, 4, 4, 8, 6, 8, 4])

# ---- 1. Descriptive ----
print(mpg.mean(), np.median(mpg), mpg.std(ddof=1), mpg.var(ddof=1))
print(stats.iqr(mpg), stats.median_abs_deviation(mpg, scale="normal"))
print(np.quantile(mpg, [0.1, 0.25, 0.5, 0.75, 0.9]))
print(pd.Series(mpg).describe())
print(stats.mode(cyl).mode, round(stats.skew(mpg), 3))
print(stats.zscore(mpg, ddof=1)[:5].round(3))

# ---- 2. Distributions: pdf / cdf / ppf / rvs  (R: d / p / q / r) ----
print(stats.norm.pdf(0), stats.norm.cdf(1.96), stats.norm.ppf(0.975), stats.norm.rvs(50, 10, 3, random_state=1))
print(stats.binom.pmf(3, 10, 0.5), stats.binom.cdf(3, 10, 0.5), stats.binom.sf(7, 10, 0.5))
print(stats.poisson.pmf(2, 4), stats.t.ppf(0.975, 10), stats.chi2.ppf(0.95, 2))
print(stats.expon.cdf(1, scale=1 / 2))        # R: pexp(1, rate = 2); scipy uses scale = 1/rate
print((stats.norm.cdf([1, 2, 3]) - stats.norm.cdf([-1, -2, -3])).round(4))

# ---- 3. Sampling and simulation ----
print(rng.permutation(np.arange(1, 11)), rng.choice(["H", "T"], 10))
rolls = (rng.integers(1, 7, size=(20000, 4)) == 6).any(axis=1)
print("simulated", rolls.mean(), "exact", 1 - (5 / 6) ** 4)
print(round(1 - np.prod((365 - np.arange(23)) / 365), 3))

# ---- 4. CLT ----
means = rng.exponential(1, size=(5000, 30)).mean(axis=1)
print(means.mean().round(3), means.std(ddof=1).round(3), round(1 / np.sqrt(30), 3))

# ---- 5. Confidence intervals ----
print(stats.t.interval(0.95, df=len(mpg) - 1, loc=mpg.mean(), scale=stats.sem(mpg)))
boot = stats.bootstrap((mpg,), np.mean, n_resamples=5000, random_state=1, method="percentile")
print(boot.confidence_interval)

# ---- 6. Tests ----
print(stats.ttest_1samp(mpg, 20))                                       # R: t.test(x, mu = 20)
print(stats.ttest_ind(mpg[am == 0], mpg[am == 1], equal_var=False))     # Welch, R's default
print(stats.ttest_rel([72, 80, 65, 90, 77, 84], [70, 76, 66, 85, 72, 80]).pvalue)
print(proportions_ztest(58, 100, 0.5)[1], stats.binomtest(58, 100, 0.5).pvalue)
tab = pd.crosstab(cyl, am)
print(stats.chi2_contingency(tab).pvalue)
print(stats.chisquare([18, 22, 16, 25, 19, 20]).pvalue)
print(stats.f_oneway(*(mpg[cyl == c] for c in (4, 6, 8))))
print(stats.tukey_hsd(*(mpg[cyl == c] for c in (4, 6, 8))))
print(stats.mannwhitneyu(mpg[am == 0], mpg[am == 1]).pvalue)            # R: wilcox.test
print(stats.kruskal(*(mpg[cyl == c] for c in (4, 6, 8))).pvalue)
print(stats.shapiro(mpg).pvalue)

# ---- 7. Power ----
print(TTestIndPower().solve_power(effect_size=2 / 5, alpha=0.05, power=0.8))   # n per group, matches power.t.test

# ---- 8. Multiple testing ----
p = [0.01, 0.04, 0.03, 0.20, 0.005]
print(multipletests(p, method="bonferroni")[1].round(3), multipletests(p, method="fdr_bh")[1].round(3))
