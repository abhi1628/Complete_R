# 19 Statistics and probability
# Run: Rscript 19_statistics_and_probability/19_statistics.R
set.seed(2026)

# ---- 1. Descriptive statistics ----
x <- mtcars$mpg
cat("mean", mean(x), "median", median(x), "sd", sd(x), "var", var(x), "\n")
cat("IQR", IQR(x), "MAD", mad(x), "range", range(x), "\n")
print(quantile(x, c(0.1, 0.25, 0.5, 0.75, 0.9)))
print(summary(x)); print(fivenum(x))
mode_of <- function(v) { t <- table(v); as.numeric(names(t)[t == max(t)]) }
print(mode_of(mtcars$cyl))
skewness <- function(v) mean((v - mean(v))^3) / sd(v)^3
cat("skewness", round(skewness(x), 3), "\n")
print(round(scale(x)[1:5], 3))         # z-scores
print(cor(mtcars$mpg, mtcars$wt)); print(cov(mtcars$mpg, mtcars$wt))
print(round(cor(mtcars[, c("mpg", "wt", "hp")]), 2))
print(cor(mtcars$mpg, mtcars$wt, method = "spearman"))

# ---- 2. Probability distributions: d / p / q / r ----
# d = density (pdf/pmf), p = cumulative (cdf), q = quantile (inverse cdf), r = random
print(dnorm(0)); print(pnorm(1.96)); print(qnorm(0.975)); print(round(rnorm(3, mean = 50, sd = 10), 2))
print(dbinom(3, size = 10, prob = 0.5))          # P(X = 3)
print(pbinom(3, size = 10, prob = 0.5))          # P(X <= 3)
print(1 - pbinom(7, 10, 0.5))                    # P(X > 7)
print(dpois(2, lambda = 4)); print(ppois(2, 4))
print(punif(0.3)); print(pexp(1, rate = 2)); print(qt(0.975, df = 10)); print(qchisq(0.95, df = 2))
# Probability a value is within 1, 2, 3 sd of the mean (68-95-99.7 rule)
print(round(pnorm(1:3) - pnorm(-(1:3)), 4))

# ---- 3. Sampling and simulation ----
print(sample(1:10))                        # shuffle
print(sample(c("H", "T"), 10, replace = TRUE))
print(sample(c("red", "green"), 5, replace = TRUE, prob = c(0.8, 0.2)))
# Monte Carlo: probability of at least one six in four rolls
rolls <- replicate(20000, any(sample(1:6, 4, replace = TRUE) == 6))
cat("simulated", mean(rolls), "exact", 1 - (5 / 6)^4, "\n")
# Birthday problem
p_shared <- function(n) 1 - prod((365 - 0:(n - 1)) / 365)
cat("P(shared birthday among 23) =", round(p_shared(23), 3), "\n")

# ---- 4. Central limit theorem ----
means <- replicate(5000, mean(rexp(30, rate = 1)))
cat("mean of sample means", round(mean(means), 3), " sd", round(sd(means), 3),
    " theory", round(1 / sqrt(30), 3), "\n")

# ---- 5. Confidence intervals ----
n <- length(x); se <- sd(x) / sqrt(n)
ci <- mean(x) + c(-1, 1) * qt(0.975, df = n - 1) * se
cat("95% CI for mean mpg:", round(ci, 2), "\n")
boot_means <- replicate(5000, mean(sample(x, replace = TRUE)))
cat("bootstrap 95% CI:", round(quantile(boot_means, c(0.025, 0.975)), 2), "\n")

# ---- 6. Hypothesis tests ----
# One-sample t-test: is the mean mpg different from 20?
print(t.test(x, mu = 20))
# Two-sample (Welch) t-test: manual vs automatic
tt <- t.test(mpg ~ am, data = mtcars)
cat("Welch t =", round(tt$statistic, 3), " p =", signif(tt$p.value, 3), "\n")
# Paired t-test
before <- c(72, 80, 65, 90, 77, 84); after <- c(70, 76, 66, 85, 72, 80)
cat("paired p =", signif(t.test(before, after, paired = TRUE)$p.value, 3), "\n")
# Proportion test: 58 heads out of 100 tosses
print(prop.test(58, 100, p = 0.5)$p.value)
print(binom.test(58, 100, p = 0.5)$p.value)
# Chi-squared test of independence
tab <- table(mtcars$cyl, mtcars$am)
print(tab)
print(suppressWarnings(chisq.test(tab)))   # small expected counts trigger a warning
print(fisher.test(tab)$p.value)
# Goodness of fit: is a die fair?
observed <- c(18, 22, 16, 25, 19, 20)
print(chisq.test(observed, p = rep(1 / 6, 6))$p.value)
# One-way ANOVA
fit <- aov(mpg ~ factor(cyl), data = mtcars)
print(summary(fit))
print(TukeyHSD(fit))
# Non-parametric alternatives
print(wilcox.test(mpg ~ am, data = mtcars, exact = FALSE)$p.value)
print(kruskal.test(mpg ~ factor(cyl), data = mtcars)$p.value)
# Normality and correlation tests
print(shapiro.test(x)$p.value)
print(cor.test(mtcars$mpg, mtcars$wt)$conf.int)

# ---- 7. Power and sample size ----
print(power.t.test(delta = 2, sd = 5, sig.level = 0.05, power = 0.8))

# ---- 8. Multiple testing ----
pvals <- c(0.01, 0.04, 0.03, 0.20, 0.005)
print(round(p.adjust(pvals, method = "bonferroni"), 3))
print(round(p.adjust(pvals, method = "BH"), 3))
