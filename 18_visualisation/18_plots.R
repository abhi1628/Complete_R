# 18 Visualisation: base graphics and ggplot2
# Run: Rscript 18_visualisation/18_plots.R
# Plots are saved as PNG files in ./output/ (created if needed).
suppressPackageStartupMessages({library(ggplot2); library(dplyr); library(tidyr)})

out_dir <- Sys.getenv("PLOT_DIR", "output")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
out <- function(name) file.path(out_dir, name)

# =====================================================================
# Part A: base R graphics (quick, built in, "pen on paper" model)
# =====================================================================
png(out("base_plots.png"), width = 1000, height = 800, res = 110)
par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))

# Scatter plot + regression line (from the Day 3 notebook)
plot(mtcars$wt, mtcars$mpg, main = "MPG vs Weight", xlab = "Weight (1000 lbs)",
     ylab = "Miles per gallon", pch = 19, col = "steelblue")
abline(lm(mpg ~ wt, data = mtcars), col = "firebrick", lwd = 2)
legend("topright", legend = c("cars", "linear fit"), col = c("steelblue", "firebrick"),
       pch = c(19, NA), lty = c(NA, 1), bty = "n")

# Histogram + density
hist(mtcars$mpg, breaks = 8, col = "grey85", border = "white", freq = FALSE,
     main = "Distribution of MPG", xlab = "MPG")
lines(density(mtcars$mpg), lwd = 2, col = "darkgreen")

# Box plot by group
boxplot(mpg ~ cyl, data = mtcars, col = c("#a6cee3", "#1f78b4", "#b2df8a"),
        main = "MPG by cylinders", xlab = "Cylinders", ylab = "MPG")

# Bar chart with labels
counts <- table(mtcars$gear)
bp <- barplot(counts, col = "orange", main = "Cars by gear count", ylim = c(0, 18))
text(bp, counts + 1, labels = counts)
invisible(dev.off())

# Line chart and pie chart
png(out("base_line.png"), width = 900, height = 450, res = 110)
par(mfrow = c(1, 2))
plot(1:12, cumsum(c(5, 3, 6, 2, 7, 4, 8, 6, 5, 9, 7, 10)), type = "o", pch = 16,
     main = "Cumulative sales", xlab = "Month", ylab = "Units")
pie(c(Rent = 40, Food = 25, Travel = 15, Other = 20), main = "Budget share")
invisible(dev.off())

# Pairs plot of several variables
png(out("base_pairs.png"), width = 800, height = 800, res = 110)
pairs(mtcars[, c("mpg", "wt", "hp", "disp")], pch = 19, col = factor(mtcars$cyl))
invisible(dev.off())

# =====================================================================
# Part B: ggplot2, the grammar of graphics
#   data + aesthetics (aes) + geometric objects (geom_*) + scales + facets + theme
# =====================================================================
cars <- mtcars |> mutate(model = rownames(mtcars), cyl = factor(cyl),
                         transmission = if_else(am == 1, "manual", "automatic"))

# 1. Scatter with colour, size and a fitted line per group
p1 <- ggplot(cars, aes(x = wt, y = mpg)) +
  geom_point(aes(colour = cyl, size = hp), alpha = 0.8) +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, colour = "black") +
  labs(title = "Heavier cars use more fuel", subtitle = "mtcars, 1974 Motor Trend",
       x = "Weight (1000 lbs)", y = "Miles per gallon", colour = "Cylinders", size = "Horsepower") +
  theme_minimal(base_size = 12)
ggsave(out("gg_scatter.png"), p1, width = 7, height = 5, dpi = 120)

# 2. Histogram and density
p2 <- ggplot(cars, aes(mpg)) +
  geom_histogram(aes(y = after_stat(density)), bins = 10, fill = "grey80", colour = "white") +
  geom_density(colour = "darkgreen", linewidth = 1) +
  theme_classic()
ggsave(out("gg_histogram.png"), p2, width = 6, height = 4, dpi = 120)

# 3. Box plot + jittered points
p3 <- ggplot(cars, aes(cyl, mpg, fill = cyl)) +
  geom_boxplot(alpha = 0.5, outlier.shape = NA) +
  geom_jitter(width = 0.15, height = 0) +
  scale_fill_brewer(palette = "Set2", guide = "none") +
  theme_bw()
ggsave(out("gg_boxplot.png"), p3, width = 6, height = 4, dpi = 120)

# 4. Bar charts: counts and pre-computed values
p4 <- cars |>
  count(cyl, transmission) |>
  ggplot(aes(cyl, n, fill = transmission)) +
  geom_col(position = "dodge") +
  geom_text(aes(label = n), position = position_dodge(width = 0.9), vjust = -0.3) +
  labs(y = "Number of cars") +
  theme_minimal()
ggsave(out("gg_bar.png"), p4, width = 6, height = 4, dpi = 120)

# 5. Line chart over time
set.seed(7)
ts_data <- tibble(month = seq(as.Date("2026-01-01"), by = "month", length.out = 12),
                  online = cumsum(runif(12, 5, 15)), store = cumsum(runif(12, 3, 12))) |>
  pivot_longer(-month, names_to = "channel", values_to = "sales")
p5 <- ggplot(ts_data, aes(month, sales, colour = channel)) +
  geom_line(linewidth = 1) + geom_point() +
  scale_x_date(date_labels = "%b", date_breaks = "2 months") +
  theme_light()
ggsave(out("gg_line.png"), p5, width = 7, height = 4, dpi = 120)

# 6. Facets: one panel per group
p6 <- ggplot(cars, aes(hp, mpg)) +
  geom_point(colour = "steelblue") +
  facet_wrap(~ transmission) +
  theme_minimal()
ggsave(out("gg_facets.png"), p6, width = 7, height = 4, dpi = 120)

# 7. Heatmap of a correlation matrix
corr <- cor(mtcars[, c("mpg", "cyl", "disp", "hp", "wt", "qsec")])
corr_long <- as.data.frame(as.table(corr))
p7 <- ggplot(corr_long, aes(Var1, Var2, fill = Freq)) +
  geom_tile() +
  geom_text(aes(label = round(Freq, 2)), size = 3) +
  scale_fill_gradient2(low = "firebrick", mid = "white", high = "steelblue", limits = c(-1, 1)) +
  labs(x = NULL, y = NULL, fill = "r") +
  theme_minimal()
ggsave(out("gg_heatmap.png"), p7, width = 6, height = 5, dpi = 120)

# 8. Labelled points and annotations
top <- cars |> slice_max(hp, n = 3)
p8 <- ggplot(cars, aes(hp, mpg)) +
  geom_point(colour = "grey50") +
  geom_point(data = top, colour = "red", size = 3) +
  geom_text(data = top, aes(label = model), vjust = -1, size = 3) +
  annotate("text", x = 250, y = 30, label = "Most powerful cars in red") +
  coord_cartesian(ylim = c(10, 35)) +
  theme_minimal()
ggsave(out("gg_labels.png"), p8, width = 7, height = 5, dpi = 120)

# 9. Logistic curve (Day 4 notebook) with stat_smooth
cars$high_mpg <- as.integer(cars$mpg > 20)
p9 <- ggplot(cars, aes(wt, high_mpg)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "glm", formula = y ~ x, method.args = list(family = binomial), se = FALSE) +
  labs(y = "P(mpg > 20)") +
  theme_minimal()
ggsave(out("gg_logistic.png"), p9, width = 6, height = 4, dpi = 120)

cat("Saved plots:\n"); print(list.files(out_dir))
