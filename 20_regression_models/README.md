# 20 Regression Models

Fitting, interpreting, checking and evaluating models in R. This folder holds the original Day 3 (linear regression) and Day 4 (logistic regression) notebooks and a script that takes both much further.

## Files

| File | What it is |
|------|------------|
| `R_from_scratch_day3.ipynb` | Original Day 3 notebook: linear regression of `mpg` on `wt` with diagnostics |
| `R_from_scratch_day4.ipynb` | Original Day 4 notebook: logistic regression of `mpg > 20` on `wt` (with a note on separation) |
| `20_models.R` | Simple and multiple regression, factors, interactions, transformations, model comparison, diagnostics, VIF, train/test, cross-validation, logistic regression metrics and AUC, Poisson GLM, `nls` |
| `20_models.py` | statsmodels (R-style formulas and summaries) and scikit-learn (machine-learning workflow) |

## Theory

### Formulas

R describes models with formulas: `response ~ predictors`.

| Formula | Meaning |
|---------|---------|
| `y ~ x` | intercept + slope |
| `y ~ x1 + x2` | two predictors |
| `y ~ x1:x2` | interaction only |
| `y ~ x1 * x2` | `x1 + x2 + x1:x2` |
| `y ~ .` | every other column |
| `y ~ x - 1` | no intercept |
| `y ~ I(x^2)` | arithmetic inside `I()` |
| `y ~ poly(x, 2)`, `log(y) ~ log(x)` | transformations |
| `y ~ factor(g)` | dummy variables for a categorical predictor |

The same syntax works in `lm()`, `glm()`, `aov()`, `t.test()`, `aggregate()`, `boxplot()` and many packages. Python's statsmodels copied it (`smf.ols("y ~ x", data=df)`).

### Linear regression

`lm()` finds coefficients that minimise the sum of squared residuals. Key outputs of `summary()`:

- **Estimate:** change in y for a one-unit change in x, holding other predictors fixed.
- **Std. Error, t value, Pr(>|t|):** uncertainty and a test of whether the coefficient is zero.
- **Residual standard error:** typical size of a prediction error, in units of y.
- **R-squared:** share of the variance in y explained. Adjusted R-squared penalises extra predictors.
- **F-statistic:** tests whether the model beats an intercept-only model.

`predict(interval = "confidence")` gives uncertainty for the **average** y at given x; `interval = "prediction"` is wider because it is for a **single new** observation.

### Assumptions and diagnostics (LINE)

1. **L**inearity: residuals vs fitted shows no pattern.
2. **I**ndependence of errors (study design).
3. **N**ormality of residuals: Q-Q plot, `shapiro.test(residuals(fit))`.
4. **E**qual variance: scale-location plot shows no funnel.

`plot(fit)` draws the four standard diagnostic plots. Also check influential points (`cooks.distance()`, `hatvalues()`) and multicollinearity (variance inflation factor; above 5 to 10 is a warning sign).

### Choosing between models

- Nested models: `anova(small, big)` F-test.
- Any models on the same data: AIC/BIC (lower is better).
- Predictive performance: hold-out test set or k-fold cross-validation, measured with RMSE, MAE or R-squared on unseen data.
- `step()` does automatic AIC-based selection; treat its result as a starting point, not the truth.

### Generalised linear models

`glm()` extends regression to other response types through a **link function**:

| Response | family | Link | Coefficient meaning |
|----------|--------|------|---------------------|
| continuous | `gaussian` | identity | change in mean |
| 0/1 | `binomial` | logit | change in log-odds; `exp()` gives an odds ratio |
| counts | `poisson` | log | `exp()` gives a rate ratio |

For logistic regression use `predict(type = "response")` to get probabilities, then choose a threshold to get classes. Evaluate with a confusion matrix, accuracy, precision, recall, F1 and the AUC (area under the ROC curve).

**Separation:** in the Day 4 notebook, weight separates high and low mpg cars almost perfectly. Logistic regression then gives very large, unstable coefficients (and R may warn that fitted probabilities are 0 or 1). The predicted probabilities are still usable, but the standard errors are not; penalised regression (`glmnet`) or a Firth correction (`logistf`) fixes this.

### Statistics vs machine learning in Python

statsmodels is the closest to R: formulas, full summaries, p-values. scikit-learn focuses on prediction: `fit()`/`predict()`, pipelines, cross-validation, no p-values, and **regularisation on by default** in `LogisticRegression` (set `C=np.inf` to match R). In R, the tidymodels framework plays the role of scikit-learn.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Linear model | `lm(mpg ~ wt, data = df)` | `smf.ols("mpg ~ wt", data=df).fit()` |
| Summary | `summary(fit)` | `fit.summary()` |
| Coefficients | `coef(fit)` | `fit.params` |
| Confidence intervals | `confint(fit)` | `fit.conf_int()` |
| Predict | `predict(fit, newdata)` | `fit.predict(newdata)` |
| Prediction interval | `predict(fit, nd, interval = "prediction")` | `fit.get_prediction(nd).summary_frame()` |
| Categorical predictor | `factor(cyl)` | `C(cyl)` |
| Compare nested | `anova(m1, m2)` | `sm.stats.anova_lm(m1, m2)` |
| AIC | `AIC(fit)` | `fit.aic` |
| Diagnostics | `plot(fit)`, `cooks.distance(fit)` | `fit.get_influence()`, `sm.graphics.plot_regress_exog` |
| Logistic | `glm(y ~ x, family = binomial)` | `smf.logit("y ~ x", df).fit()`, `LogisticRegression(C=np.inf)` |
| Poisson | `glm(y ~ x, family = poisson)` | `smf.glm(..., family=sm.families.Poisson())` |
| Train/test | `sample()` indexes | `train_test_split()` |
| Cross-validation | loop over folds, or `rsample`/`caret` | `cross_val_score()` |
| Confusion matrix | `table(pred, actual)` | `confusion_matrix()` |
| AUC | rank formula, `pROC::auc()` | `roc_auc_score()` |
| Non-linear fit | `nls()` | `scipy.optimize.curve_fit()` |
| Tidy output | `broom::tidy(fit)` | `fit.summary2().tables[1]` |

## Exercises

1. Fit `lm(mpg ~ wt + hp + qsec + am)` and interpret each coefficient in plain words.
2. Using `iris`, fit a logistic regression that tells *versicolor* from *virginica* and report accuracy on a 30% test set.
3. Compare 5-fold cross-validated RMSE for `mpg ~ wt` and `mpg ~ poly(wt, 2)`. Is the curve worth it?
