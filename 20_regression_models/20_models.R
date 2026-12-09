# 20 Regression and modelling
# Builds on the Day 3 (linear) and Day 4 (logistic) notebooks in this folder.
# Run: Rscript 20_regression_models/20_models.R
set.seed(42)
data(mtcars)

# ---- 1. Simple linear regression (Day 3) ----
fit1 <- lm(mpg ~ wt, data = mtcars)
print(summary(fit1))
cat("Intercept:", coef(fit1)[1], " Slope:", coef(fit1)[2], "\n")
cat("Each extra 1000 lbs lowers mpg by", round(-coef(fit1)[["wt"]], 2), "\n")
print(predict(fit1, newdata = data.frame(wt = 3.5)))
print(predict(fit1, data.frame(wt = c(2.5, 3.5)), interval = "confidence"))  # mean response
print(predict(fit1, data.frame(wt = c(2.5, 3.5)), interval = "prediction"))  # a single new car
print(confint(fit1))
cat("RSE:", sigma(fit1), " R2:", summary(fit1)$r.squared, "\n")

# ---- 2. Multiple regression, factors and interactions ----
fit2 <- lm(mpg ~ wt + hp + factor(cyl), data = mtcars)
print(round(coef(summary(fit2)), 4))
fit3 <- lm(mpg ~ wt * factor(am), data = mtcars)       # slope of wt differs by transmission
print(round(coef(fit3), 3))
fit4 <- lm(mpg ~ poly(wt, 2, raw = TRUE), data = mtcars)  # quadratic term
fit5 <- lm(log(mpg) ~ log(hp), data = mtcars)              # elasticity
cat("Elasticity of mpg w.r.t. hp:", round(coef(fit5)[2], 3), "\n")
# Formula cheat sheet: y ~ a + b | a:b interaction only | a*b = a + b + a:b
#                      y ~ . all other columns | - 1 no intercept | I(x^2) arithmetic

# ---- 3. Comparing models ----
print(anova(fit1, fit2))                  # F-test for nested models
print(AIC(fit1, fit2, fit4)); print(BIC(fit1, fit2))
cat("adjusted R2:", round(summary(fit1)$adj.r.squared, 3), round(summary(fit2)$adj.r.squared, 3), "\n")
step_fit <- step(lm(mpg ~ ., data = mtcars), trace = 0)  # backward selection by AIC
print(formula(step_fit))

# ---- 4. Diagnostics ----
out_dir <- Sys.getenv("PLOT_DIR", "output"); dir.create(out_dir, showWarnings = FALSE)
png(file.path(out_dir, "lm_diagnostics.png"), width = 900, height = 800, res = 110)
par(mfrow = c(2, 2)); plot(fit1); invisible(dev.off())
res <- residuals(fit1)
cat("mean residual", round(mean(res), 10), " Shapiro p", round(shapiro.test(res)$p.value, 3), "\n")
print(head(sort(cooks.distance(fit1), decreasing = TRUE), 3))   # influential points
print(head(sort(hatvalues(fit1), decreasing = TRUE), 3))        # leverage
vif <- function(model) {            # variance inflation factor without extra packages
  X <- model.matrix(model)[, -1]
  sapply(seq_len(ncol(X)), function(j) 1 / (1 - summary(lm(X[, j] ~ X[, -j]))$r.squared)) |>
    setNames(colnames(X))
}
print(round(vif(lm(mpg ~ wt + hp + disp, data = mtcars)), 2))

# ---- 5. Train / test split and error metrics ----
idx <- sample(nrow(mtcars), size = 0.75 * nrow(mtcars))
train <- mtcars[idx, ]; test <- mtcars[-idx, ]
m <- lm(mpg ~ wt + hp, data = train)
pred <- predict(m, test)
rmse <- sqrt(mean((test$mpg - pred)^2)); mae <- mean(abs(test$mpg - pred))
r2 <- 1 - sum((test$mpg - pred)^2) / sum((test$mpg - mean(test$mpg))^2)
cat("test RMSE", round(rmse, 2), " MAE", round(mae, 2), " R2", round(r2, 3), "\n")

# k-fold cross-validation by hand
k <- 5
folds <- sample(rep(1:k, length.out = nrow(mtcars)))
cv_rmse <- sapply(1:k, function(f) {
  m <- lm(mpg ~ wt + hp, data = mtcars[folds != f, ])
  p <- predict(m, mtcars[folds == f, ])
  sqrt(mean((mtcars$mpg[folds == f] - p)^2))
})
cat("5-fold CV RMSE:", round(mean(cv_rmse), 2), "\n")

# ---- 6. Logistic regression (Day 4) ----
mtcars$high_mpg <- ifelse(mtcars$mpg > 20, 1, 0)
logit <- glm(high_mpg ~ wt, data = mtcars, family = binomial)
print(summary(logit))
p35 <- predict(logit, data.frame(wt = 3.5), type = "response")
cat("P(high mpg | wt = 3.5):", round(p35, 4), "\n")
cat("Odds ratio per 1000 lbs:", signif(exp(coef(logit)[["wt"]]), 3), "\n")
# Note: wt separates the classes almost perfectly here, so the coefficients are large
# and uncertain. With a second predictor the fit is more stable:
logit2 <- glm(am ~ hp + wt, data = mtcars, family = binomial)
probs <- predict(logit2, type = "response")
pred_class <- ifelse(probs > 0.5, 1, 0)
cm <- table(predicted = pred_class, actual = mtcars$am)
print(cm)
accuracy <- sum(diag(cm)) / sum(cm)
precision <- cm["1", "1"] / sum(cm["1", ]); recall <- cm["1", "1"] / sum(cm[, "1"])
cat(sprintf("accuracy %.3f precision %.3f recall %.3f F1 %.3f\n", accuracy, precision, recall,
            2 * precision * recall / (precision + recall)))
# AUC via the rank (Mann-Whitney) formula, no package needed
auc <- function(prob, y) {
  r <- rank(prob); n1 <- sum(y == 1); n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
cat("AUC:", round(auc(probs, mtcars$am), 3), "\n")

# ---- 7. Other GLMs ----
counts <- data.frame(accidents = c(2, 3, 6, 7, 8, 9, 10, 12, 15), traffic = c(10, 15, 30, 35, 40, 45, 50, 60, 70))
pois <- glm(accidents ~ traffic, family = poisson, data = counts)
print(round(exp(coef(pois)), 4))     # rate ratio per extra unit of traffic

# ---- 8. Non-linear least squares ----
growth <- data.frame(t = 0:9, size = c(2.0, 2.9, 4.4, 6.5, 9.6, 14.2, 21.0, 31.3, 46.0, 68.1))
nl <- nls(size ~ a * exp(b * t), data = growth, start = list(a = 1, b = 0.3))
print(round(coef(nl), 3))

# ---- 9. Tidy model output with broom-style base helpers ----
tidy_lm <- function(model) {
  s <- coef(summary(model))
  data.frame(term = rownames(s), estimate = s[, 1], std.error = s[, 2], p.value = s[, 4], row.names = NULL)
}
print(tidy_lm(fit2))
# The broom package (tidy, glance, augment) and tidymodels framework build on this idea.
