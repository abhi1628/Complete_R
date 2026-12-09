# 24 Packages, namespaces and testing
# Run: Rscript 24_packages_and_testing/24_packages.R
# Installs the example package in ./tempconv into a temporary library (offline),
# uses it, and runs its testthat tests.

here <- "24_packages_and_testing"
if (!dir.exists(here)) here <- "."

# ---- 1. Using packages ----
# install.packages("dplyr")              # from CRAN (once per machine)
# remotes::install_github("user/repo")   # from GitHub
# BiocManager::install("DESeq2")         # from Bioconductor
library(stats)                            # attach: functions become available by name
print(requireNamespace("jsonlite", quietly = TRUE))   # TRUE/FALSE instead of an error
print(jsonlite::toJSON(list(a = 1)))      # pkg::fun uses a function without attaching
print(utils::packageVersion("testthat"))
print(head(.libPaths(), 1))               # where packages are installed
print("package:stats" %in% search())
print(environmentName(environment(stats::median)))
print(exists("check_numeric"))            # internal functions are not visible

# Masking: two attached packages with the same function name
suppressPackageStartupMessages(library(dplyr))
print(environmentName(environment(filter)))   # dplyr::filter masks stats::filter
print(stats::filter(1:5, rep(1 / 3, 3)))      # use :: to be explicit

# ---- 2. Installing the example package from source ----
lib <- file.path(tempdir(), "rlib")
dir.create(lib, showWarnings = FALSE)
install.packages(file.path(here, "tempconv"), repos = NULL, type = "source", lib = lib, quiet = TRUE)
library(tempconv, lib.loc = lib)
print(ls("package:tempconv"))
print(c_to_f(c(0, 37, 100)))
print(to_kelvin(98.6, unit = "F"))
print(classify_temp(c(-3, 10, 24, 40)))
print(temperature(c(21.5, 23)))
print(tryCatch(c_to_f("warm"), error = conditionMessage))
print(tryCatch(tempconv::check_numeric(1), error = function(e) "check_numeric is not exported"))
print(tempconv:::check_numeric(1))        # ::: reaches internal functions (avoid in real code)

# ---- 3. Running the tests ----
suppressPackageStartupMessages(library(testthat))
results <- test_dir(file.path(here, "tempconv", "tests", "testthat"),
                    package = "tempconv", load_package = "installed",
                    reporter = "summary", stop_on_failure = TRUE)
df <- as.data.frame(results)
cat("tests:", sum(df$nb), " failed:", sum(df$failed), " errors:", sum(df$error), "\n")

# ---- 4. testthat expectations at a glance ----
test_that("a few common expectations", {
  expect_equal(0.1 + 0.2, 0.3)                    # tolerant numeric comparison
  expect_identical(c(a = 1L), c(a = 1L))          # exact
  expect_true(is.function(mean))
  expect_type(1L, "integer")
  expect_s3_class(data.frame(), "data.frame")
  expect_length(1:3, 3)
  expect_match("hello world", "wor")
  expect_error(log("a"))
  expect_warning(as.integer("x"))
  expect_message(message("hi"), "hi")
  expect_output(print("printed"), "printed")
  expect_no_error(sqrt(4))
})

# ---- 5. The package development workflow (needs devtools/usethis, interactive) ----
# usethis::create_package("~/tempconv")     # skeleton: DESCRIPTION, NAMESPACE, R/
# usethis::use_r("convert")                 # new file in R/
# usethis::use_testthat(); usethis::use_test("convert")
# usethis::use_mit_license(); usethis::use_readme_rmd(); usethis::use_git()
# devtools::load_all()                      # load code without installing (Ctrl+Shift+L)
# devtools::document()                      # roxygen comments -> man/*.Rd + NAMESPACE
# devtools::test()                          # run tests (Ctrl+Shift+T)
# devtools::check()                         # R CMD check: the CRAN quality gate
# devtools::install(); devtools::build()
# usethis::use_github_action("check-standard")   # CI on GitHub
# Reproducible project libraries: renv::init(), renv::snapshot(), renv::restore()
