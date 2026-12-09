# Complete R Programming

R from the first line of code to packages and reproducible reports, with every example written twice: once in R and once in Python, section by section. If you know one language, use the other as a translation guide; if you are learning both, compare how each one thinks.

The repository started as five "R from scratch" notebooks. They are kept, fixed and placed in the matching topic, and 24 topics now cover R as a whole.

## How each topic is organised

```
NN_topic/
  README.md       theory notes, an R vs Python comparison table, pitfalls, exercises
  NN_topic.R      runnable R script, split into numbered sections
  NN_topic.py     the same sections in Python (NumPy, pandas, SciPy, statsmodels, ...)
  *.ipynb         original Day 1 to Day 5 notebooks, where they belong
```

Section `# ---- 3. ... ----` in the R file matches section `# ---- 3. ... ----` in the Python file, so you can read them side by side.

## Contents

| # | Topic | What you learn | Original notebook |
|---|-------|----------------|-------------------|
| 01 | [Basics](01_basics/) | arithmetic, assignment, atomic types, `NA`/`NULL`, printing | Day 1 |
| 02 | [Vectors and data types](02_vectors_and_data_types/) | creating, indexing, recycling, coercion, sorting, sets | |
| 03 | [Operators and control flow](03_operators_and_control_flow/) | operators, pipes, `if`, `ifelse`, `switch`, loops | Day 2 |
| 04 | [Loops and problem solving](04_loops_and_problem_solving/) | classic programs, loop vs vectorised solutions | Day 5 |
| 05 | [Functions and scoping](05_functions_and_scoping/) | arguments, `...`, lazy evaluation, closures, recursion | |
| 06 | [Matrices and arrays](06_matrices_and_arrays/) | matrix algebra, `apply`, `sweep`, 3-D arrays | |
| 07 | [Lists](07_lists/) | `[` vs `[[` vs `$`, nesting, flattening, records | |
| 08 | [Factors](08_factors/) | categorical data, levels, `cut()`, dummy variables | |
| 09 | [Data frames](09_data_frames/) | base R selection, filtering, grouping, merging, tibbles | |
| 10 | [Apply family and functional programming](10_apply_family_and_functional_programming/) | `lapply`/`sapply`/`vapply`, `Reduce`, purrr | |
| 11 | [Strings and regex](11_strings_and_regex/) | base string functions, regular expressions, stringr | |
| 12 | [Dates and times](12_dates_and_times/) | `Date`, `POSIXct`, time zones, lubridate | |
| 13 | [File I/O](13_file_io/) | text, CSV, readr, `fread`, RDS, JSON, paths | |
| 14 | [Error handling and debugging](14_error_handling_and_debugging/) | conditions, `tryCatch`, custom errors, `browser()` | |
| 15 | [Object-oriented programming](15_object_oriented_programming/) | S3, S4, Reference Classes, R6 | |
| 16 | [dplyr data wrangling](16_dplyr_data_wrangling/) | the dplyr verbs, grouping, window functions, tidy eval | |
| 17 | [tidyr and joins](17_tidyr_and_joins/) | pivoting, separating, nesting, every join type | |
| 18 | [Visualisation](18_visualisation/) | base graphics and ggplot2 | |
| 19 | [Statistics and probability](19_statistics_and_probability/) | distributions, simulation, confidence intervals, tests | |
| 20 | [Regression models](20_regression_models/) | `lm`, `glm`, diagnostics, validation, metrics | Day 3, Day 4 |
| 21 | [Environments and metaprogramming](21_environments_and_metaprogramming/) | environments, `quote`/`eval`, NSE, rlang | |
| 22 | [Performance and vectorisation](22_performance_and_vectorisation/) | timing, profiling, preallocation, data.table, parallel | |
| 23 | [R Markdown and Quarto](23_rmarkdown_and_quarto/) | reproducible reports, parameters, Quarto | |
| 24 | [Packages and testing](24_packages_and_testing/) | using packages, building one, roxygen2, testthat | |

Also in the root:

- [`R_vs_Python_cheatsheet.md`](R_vs_Python_cheatsheet.md): the most useful translations on one page.
- [`CHANGES.md`](CHANGES.md): where each original file went and every bug that was fixed.

## Suggested learning path

1. **Foundations (01 to 09):** the language itself. Do them in order.
2. **Writing idiomatic R (10, 14, 15):** functional style, error handling, objects.
3. **Data analysis (11 to 13, 16 to 18):** clean, reshape and plot real data with the tidyverse.
4. **Statistics and modelling (19, 20):** where R is strongest.
5. **Going deeper (21 to 24):** how R works inside, speed, reports and packages.

## Setup

**R** (4.1 or newer; tested with 4.3) and **RStudio** or **Positron** are recommended. Install the packages used in the scripts once:

```bash
Rscript tools/install_packages.R
```

**Python** (3.10 or newer) for the companion scripts:

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

## Running the code

Run every script from the repository root:

```bash
Rscript 05_functions_and_scoping/05_functions.R
python  05_functions_and_scoping/05_functions.py
```

Or run everything at once (all R scripts, all Python scripts and the notebooks):

```bash
bash tools/run_all.sh        # or: bash tools/run_all.sh r | py | nb
```

Plots and rendered reports are written to `output/`, which is git-ignored. The notebooks run in Jupyter or VS Code with the R kernel (`Rscript -e 'IRkernel::installspec()'`), or in Google Colab through the badge at the top of each one.

## Datasets

Everything uses data that ships with R (`mtcars`, `iris`, `airquality`) or small data frames created inside the scripts, so no downloads are needed. The Python scripts embed the same data or load it from scikit-learn.

## License

MIT, see [LICENSE](LICENSE).
