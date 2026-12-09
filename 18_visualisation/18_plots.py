"""18 Visualisation: matplotlib and seaborn versions of 18_plots.R.

Plots are written to ./output/ like the R script.
"""
import os
from pathlib import Path

import matplotlib

matplotlib.use("Agg")                      # no window needed, like png() in R
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import pandas as pd  # noqa: E402
import seaborn as sns  # noqa: E402

out = Path(os.environ.get("PLOT_DIR", "output"))
out.mkdir(parents=True, exist_ok=True)

rng = np.random.default_rng(3)
wt = np.round(rng.uniform(1.5, 5.4, 32), 2)
cars = pd.DataFrame({
    "wt": wt,
    "mpg": np.round(37.3 - 5.3 * wt + rng.normal(0, 3, 32), 1),
    "cyl": rng.choice([4, 6, 8], 32),
    "hp": rng.integers(50, 340, 32),
    "am": rng.integers(0, 2, 32),
})
cars["transmission"] = np.where(cars.am == 1, "manual", "automatic")

# ---- Part A: matplotlib (closest to base graphics) ----
fig, axes = plt.subplots(2, 2, figsize=(9, 7))       # R: par(mfrow = c(2, 2))
ax = axes[0, 0]
ax.scatter(cars.wt, cars.mpg, color="steelblue", label="cars")
slope, intercept = np.polyfit(cars.wt, cars.mpg, 1)
xs = np.linspace(cars.wt.min(), cars.wt.max(), 50)
ax.plot(xs, intercept + slope * xs, color="firebrick", lw=2, label="linear fit")   # R: abline
ax.set(title="MPG vs Weight", xlabel="Weight (1000 lbs)", ylabel="Miles per gallon")
ax.legend(frameon=False)
axes[0, 1].hist(cars.mpg, bins=8, density=True, color="0.85", edgecolor="white")
cars.mpg.plot.kde(ax=axes[0, 1], color="darkgreen")
axes[0, 1].set_title("Distribution of MPG")
cars.boxplot(column="mpg", by="cyl", ax=axes[1, 0], grid=False)
counts = cars.cyl.value_counts().sort_index()
bars = axes[1, 1].bar(counts.index.astype(str), counts.values, color="orange")
axes[1, 1].bar_label(bars)
fig.tight_layout()
fig.savefig(out / "py_base_plots.png", dpi=110)
plt.close(fig)

# ---- Part B: seaborn (closest to ggplot2) ----
sns.set_theme(style="whitegrid")
g = sns.lmplot(data=cars, x="wt", y="mpg", hue="cyl", height=4, aspect=1.4)       # geom_point + geom_smooth
g.savefig(out / "py_scatter.png", dpi=110)
plt.close("all")

ax = sns.boxplot(data=cars, x="cyl", y="mpg", hue="cyl", palette="Set2", legend=False)
sns.stripplot(data=cars, x="cyl", y="mpg", color="black", ax=ax)                    # geom_jitter
ax.figure.savefig(out / "py_boxplot.png", dpi=110)
plt.close("all")

g = sns.relplot(data=cars, x="hp", y="mpg", col="transmission", height=3.5)        # facet_wrap
g.savefig(out / "py_facets.png", dpi=110)
plt.close("all")

ax = sns.heatmap(cars[["mpg", "wt", "hp", "cyl"]].corr(), annot=True, fmt=".2f",
                 cmap="RdBu", vmin=-1, vmax=1)                                       # geom_tile
ax.figure.savefig(out / "py_heatmap.png", dpi=110)
plt.close("all")

# plotnine is a near copy of ggplot2's API in Python, if you prefer that style:
#   from plotnine import ggplot, aes, geom_point
#   ggplot(cars, aes("wt", "mpg", color="factor(cyl)")) + geom_point()
print(sorted(p.name for p in out.glob("py_*.png")))
