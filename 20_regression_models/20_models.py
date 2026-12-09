"""20 Regression: statsmodels (R-like formulas and summaries) and scikit-learn (ML workflow)."""
from io import StringIO

import numpy as np
import pandas as pd
import statsmodels.api as sm
import statsmodels.formula.api as smf
from scipy.optimize import curve_fit
from sklearn.linear_model import LinearRegression, LogisticRegression
from sklearn.metrics import (
                             accuracy_score,
                             confusion_matrix,
                             f1_score,
                             mean_absolute_error,
                             mean_squared_error,
                             precision_score,
                             r2_score,
                             recall_score,
                             roc_auc_score,
)
from sklearn.model_selection import KFold, cross_val_score, train_test_split
from statsmodels.stats.outliers_influence import variance_inflation_factor

MTCARS = """mpg,cyl,disp,hp,wt,am
21,6,160,110,2.62,1
21,6,160,110,2.875,1
22.8,4,108,93,2.32,1
21.4,6,258,110,3.215,0
18.7,8,360,175,3.44,0
18.1,6,225,105,3.46,0
14.3,8,360,245,3.57,0
24.4,4,146.7,62,3.19,0
22.8,4,140.8,95,3.15,0
19.2,6,167.6,123,3.44,0
17.8,6,167.6,123,3.44,0
16.4,8,275.8,180,4.07,0
17.3,8,275.8,180,3.73,0
15.2,8,275.8,180,3.78,0
10.4,8,472,205,5.25,0
10.4,8,460,215,5.424,0
14.7,8,440,230,5.345,0
32.4,4,78.7,66,2.2,1
30.4,4,75.7,52,1.615,1
33.9,4,71.1,65,1.835,1
21.5,4,120.1,97,2.465,0
15.5,8,318,150,3.52,0
15.2,8,304,150,3.435,0
13.3,8,350,245,3.84,0
19.2,8,400,175,3.845,0
27.3,4,79,66,1.935,1
26,4,120.3,91,2.14,1
30.4,4,95.1,113,1.513,1
15.8,8,351,264,3.17,1
19.7,6,145,175,2.77,1
15,8,301,335,3.57,1
21.4,4,121,109,2.78,1
"""
cars = pd.read_csv(StringIO(MTCARS))

# ---- 1. Simple linear regression: statsmodels formulas mirror R ----
fit1 = smf.ols("mpg ~ wt", data=cars).fit()
print(fit1.summary())
print(fit1.params, fit1.predict(pd.DataFrame({"wt": [3.5]})), sep="\n")
pred = fit1.get_prediction(pd.DataFrame({"wt": [2.5, 3.5]})).summary_frame(alpha=0.05)
print(pred[["mean", "mean_ci_lower", "mean_ci_upper", "obs_ci_lower", "obs_ci_upper"]])
print(fit1.conf_int(), np.sqrt(fit1.scale), fit1.rsquared)

# ---- 2. Multiple regression, factors, interactions ----
fit2 = smf.ols("mpg ~ wt + hp + C(cyl)", data=cars).fit()
print(fit2.params.round(4))
print(smf.ols("mpg ~ wt * C(am)", data=cars).fit().params.round(3))
print(smf.ols("np.log(mpg) ~ np.log(hp)", data=cars).fit().params.round(3))

# ---- 3. Comparing models ----
print(sm.stats.anova_lm(fit1, fit2))
print(fit1.aic, fit2.aic, fit1.rsquared_adj, fit2.rsquared_adj)

# ---- 4. Diagnostics ----
infl = fit1.get_influence()
print(np.sort(infl.cooks_distance[0])[::-1][:3], np.sort(infl.hat_matrix_diag)[::-1][:3])
X = sm.add_constant(cars[["wt", "hp", "disp"]])
print({c: round(variance_inflation_factor(X.values, i), 2) for i, c in enumerate(X.columns) if c != "const"})

# ---- 5. Train/test split, metrics, CV with scikit-learn ----
train, test = train_test_split(cars, train_size=0.75, random_state=42)
lr = LinearRegression().fit(train[["wt", "hp"]], train.mpg)
p = lr.predict(test[["wt", "hp"]])
print("RMSE", mean_squared_error(test.mpg, p) ** 0.5, "MAE", mean_absolute_error(test.mpg, p),
      "R2", r2_score(test.mpg, p))
cv = cross_val_score(LinearRegression(), cars[["wt", "hp"]], cars.mpg,
                     cv=KFold(5, shuffle=True, random_state=42), scoring="neg_root_mean_squared_error")
print("5-fold CV RMSE", -cv.mean())

# ---- 6. Logistic regression ----
cars["high_mpg"] = (cars.mpg > 20).astype(int)
logit2 = smf.logit("am ~ hp + wt", data=cars).fit(disp=0)
print(logit2.summary2().tables[1].round(4))
probs = logit2.predict(cars)
pred_class = (probs > 0.5).astype(int)
print(confusion_matrix(cars.am, pred_class))
print("accuracy", accuracy_score(cars.am, pred_class), "precision", precision_score(cars.am, pred_class),
      "recall", recall_score(cars.am, pred_class), "F1", f1_score(cars.am, pred_class),
      "AUC", roc_auc_score(cars.am, probs))
# scikit-learn regularises by default (C=1.0); C=np.inf turns that off to match R's glm
sk = LogisticRegression(C=np.inf, max_iter=1000).fit(cars[["hp", "wt"]], cars.am)
print(sk.intercept_, sk.coef_)

# ---- 7. Poisson GLM ----
counts = pd.DataFrame({"accidents": [2, 3, 6, 7, 8, 9, 10, 12, 15], "traffic": [10, 15, 30, 35, 40, 45, 50, 60, 70]})
pois = smf.glm("accidents ~ traffic", data=counts, family=sm.families.Poisson()).fit()
print(np.exp(pois.params).round(4))

# ---- 8. Non-linear least squares (R: nls) ----
t = np.arange(10)
size = np.array([2.0, 2.9, 4.4, 6.5, 9.6, 14.2, 21.0, 31.3, 46.0, 68.1])
params, _ = curve_fit(lambda t, a, b: a * np.exp(b * t), t, size, p0=[1, 0.3])
print(params.round(3))
