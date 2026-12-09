# Install every CRAN package used in this repository.
# Run once: Rscript tools/install_packages.R
pkgs <- c(
  "tidyverse",                 # dplyr, tidyr, ggplot2, readr, purrr, stringr, lubridate, tibble, forcats
  "data.table", "jsonlite", "R6", "rlang", "bench",
  "rmarkdown", "knitr", "testthat", "roxygen2", "IRkernel"
)
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0) {
  install.packages(missing, repos = getOption("repos", c(CRAN = "https://cloud.r-project.org")))
} else {
  message("All packages are already installed.")
}
# Optional, for notebooks in Jupyter / VS Code: register the R kernel
# IRkernel::installspec()
