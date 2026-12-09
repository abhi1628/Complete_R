# Changes

## v2.0 (December 2026): restructure into Complete R Programming

The repository was renamed from `R_Programming` to `Complete_R_Programming` and reorganised from five notebooks into 24 numbered topic folders, each with theory notes, a runnable R script and a Python companion script.

### Where the original files went

| Original | New location |
|----------|--------------|
| `R_from_scratch_day1.ipynb` | `01_basics/R_from_scratch_day1.ipynb` |
| `R_from_scratch_day2.ipynb` | `03_operators_and_control_flow/R_from_scratch_day2.ipynb` |
| `R_from_scratch_day3.ipynb` | `20_regression_models/R_from_scratch_day3.ipynb` |
| `R_from_scratch_day4.ipynb` | `20_regression_models/R_from_scratch_day4.ipynb` |
| `R_from_scratch_day5.ipynb` | `04_loops_and_problem_solving/R_from_scratch_day5.ipynb` |
| `README.md` | rewritten |
| `LICENSE` | unchanged |

All original code is still in the notebooks. Each notebook got a short introduction cell pointing to its topic, the Colab badge now points to the new path, empty trailing cells were removed, and every notebook was re-executed with the R kernel so the saved outputs match the code.

### Bugs fixed in the original notebooks

| Notebook | Problem | Fix |
|----------|---------|-----|
| Day 1, second `BMI` data frame | `bmi_is = c(weight[1]/(height[1]^2), ...)` refers to `weight` and `height` inside `data.frame()`, where the other columns do not exist yet. In a fresh session it fails with `object 'weight' not found`; the saved output only appeared because of earlier session state. | The data frame is created first and the column added afterwards with the vectorised `BMI$weight / BMI$height^2`. |
| Day 2, factorial | `for (i in 1:num)` gives `1:0 = c(1, 0)` when `num` is 0, so 0! came out as 0. | Uses `seq_len(num)`, so 0! = 1. |
| Day 2, factorial with user input | `readline()` returns a string (so `1:num` relied on silent conversion), and returns `""` at once outside an interactive session, giving the error `NA/NaN argument`. | Converts with `as.integer()`, only prompts when `interactive()`, and falls back to 10 on empty or invalid input. |
| Day 5, prime check | `for (i in 2:sqrt(num))` counts **down** when `sqrt(num) < 2`, so `is_prime(2)` returned `FALSE`. | 2 and 3 are handled before the loop, and the loop uses `2:floor(sqrt(num))`. The cell now also prints all primes up to 30. |
| Day 5, Fibonacci | Always returned at least two terms, even when `n_terms` was 1. | Starts from `c(0, 1)[seq_len(min(n_terms, 2))]` and loops `while (length(fibonacci) < n_terms)`. |
| Day 5, Armstrong number and sum of digits | Negative numbers produced `NA` (the `"-"` character cannot be converted) and the Armstrong check then failed with `missing value where TRUE/FALSE needed`. | Use `abs(num)` before splitting into digits. |

### Clean-ups in the original notebooks

- Day 5: variables named `sum` and `factorial` hid the built-in `sum()` and `factorial()` functions; renamed to `total` and `fact`.
- Day 4: added a note explaining that weight almost perfectly separates high- and low-mpg cars, so the logistic coefficients and p-values are unstable (the fitted probabilities are still fine). `20_models.R` adds a better-behaved model with evaluation metrics.

### Added

- 24 topic folders with `README.md` theory notes, R scripts and Python companion scripts (about 2,500 lines of R and 2,000 of Python).
- An R vs Python comparison table in every topic README and `R_vs_Python_cheatsheet.md` in the root.
- `24_packages_and_testing/tempconv/`: a complete example R package with roxygen2 documentation and testthat tests, and its Python twin with pytest tests.
- `23_rmarkdown_and_quarto/`: example R Markdown and Quarto reports and a render script.
- `tools/run_all.sh`, `tools/run_notebooks.py`, `tools/install_packages.R`, `requirements.txt`, `ruff.toml`.
- GitHub Actions workflow `.github/workflows/run-all.yml` that runs every R script, Python script and notebook, plus a ruff lint job.
- `.gitignore`.
