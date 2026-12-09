# 18 Visualisation

R has two main plotting systems. **Base graphics** draw step by step like pen on paper and are great for quick looks. **ggplot2** builds plots from a grammar of layers and is the standard for publication-quality charts.

## Files

| File | What it is |
|------|------------|
| `18_plots.R` | Base graphics (scatter, histogram, box, bar, line, pie, pairs) and nine ggplot2 charts, all saved as PNG |
| `18_plots.py` | matplotlib (base-graphics style) and seaborn (ggplot2 style) versions |
| `images/` | Sample output shown below |

Both scripts write their images to `./output/` (set `PLOT_DIR` to change it). That folder is git-ignored.

![base graphics](images/base_plots.png)

## Theory

### Base graphics

Call a high-level function (`plot()`, `hist()`, `boxplot()`, `barplot()`, `pie()`, `pairs()`) to start a plot, then add to it with low-level functions (`abline()`, `lines()`, `points()`, `text()`, `legend()`, `title()`). Layout and margins are set with `par(mfrow = c(rows, cols), mar = ...)`. Once something is drawn it cannot be changed, only drawn over.

Useful arguments: `main`, `xlab`, `ylab`, `col`, `pch` (point shape), `lty` (line type), `lwd` (line width), `cex` (size), `xlim`, `ylim`, `type = "l"`/`"o"`/`"b"`.

### The grammar of graphics (ggplot2)

Every ggplot is made of the same components:

| Component | Example | Meaning |
|-----------|---------|---------|
| data | `ggplot(cars, ...)` | a data frame in tidy form |
| aesthetics | `aes(x = wt, y = mpg, colour = cyl)` | map columns to visual properties |
| geoms | `geom_point()`, `geom_line()`, `geom_col()`, `geom_boxplot()` | the marks |
| stats | `geom_smooth(method = "lm")`, `after_stat(density)` | computed summaries |
| scales | `scale_fill_brewer()`, `scale_x_date()` | how values map to colours, axes |
| facets | `facet_wrap(~ g)`, `facet_grid(r ~ c)` | small multiples |
| coordinates | `coord_flip()`, `coord_cartesian(ylim = )` | the space |
| theme | `theme_minimal()`, `theme(legend.position = "bottom")` | non-data look |

Layers are added with `+`. Put an aesthetic inside `aes()` to map it to data (`aes(colour = cyl)`); put it outside to set a fixed value (`colour = "red"`). Save with `ggsave("file.png", plot, width, height, dpi)`.

![ggplot scatter](images/gg_scatter.png)

### Choosing a chart

| Question | Chart |
|----------|-------|
| Distribution of one variable | histogram, density, box plot |
| Compare groups | box plot, violin, bar of means with error bars |
| Relationship of two numbers | scatter, with a smoothing line |
| Change over time | line chart |
| Parts of a whole | stacked bar (pie only for 2 to 4 parts) |
| Many variables | pairs plot, correlation heatmap, facets |

### Saving plots

In a script there is no screen, so open a file device (`png()`, `pdf()`, `svg()`), draw, and close it with `dev.off()`. ggplot2's `ggsave()` does all three steps. Running a script with `Rscript` without a device writes to `Rplots.pdf`.

### Beyond static plots

plotly (`ggplotly()`) makes interactive versions of ggplots, Shiny builds full web apps, and extensions such as patchwork (combine plots), ggrepel (non-overlapping labels) and gganimate add more features.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Scatter | `plot(x, y)` / `geom_point()` | `plt.scatter(x, y)` / `sns.scatterplot()` |
| Fitted line | `abline(lm(y ~ x))` / `geom_smooth(method = "lm")` | `np.polyfit` + `plt.plot` / `sns.regplot()` |
| Histogram | `hist(x)` / `geom_histogram()` | `plt.hist(x)` / `sns.histplot()` |
| Density | `lines(density(x))` / `geom_density()` | `s.plot.kde()` / `sns.kdeplot()` |
| Box plot | `boxplot(y ~ g)` / `geom_boxplot()` | `sns.boxplot(x=g, y=y)` |
| Bar | `barplot(table(x))` / `geom_bar()`, `geom_col()` | `plt.bar()` / `sns.countplot()` |
| Line | `plot(type = "l")` / `geom_line()` | `plt.plot()` / `sns.lineplot()` |
| Grid of plots | `par(mfrow = c(2, 2))` | `plt.subplots(2, 2)` |
| Facets | `facet_wrap(~ g)` | `sns.relplot(col="g")` |
| Heatmap | `geom_tile()`, `heatmap()` | `sns.heatmap()` |
| Pairs | `pairs(df)` | `sns.pairplot(df)` |
| Title / labels | `labs(title, x, y)` | `ax.set(title=, xlabel=, ylabel=)` |
| Theme | `theme_minimal()` | `sns.set_theme(style=...)` |
| Save | `ggsave("f.png")`, `png()` + `dev.off()` | `fig.savefig("f.png")` |
| ggplot syntax in Python | | `plotnine` |

## Exercises

1. Plot `mpg` against `hp` coloured by `gear`, with one regression line per gear.
2. Draw a bar chart of average `mpg` per `cyl` with error bars (`geom_errorbar()`).
3. Reproduce the facet plot with `facet_grid(am ~ cyl)` and a custom theme.
