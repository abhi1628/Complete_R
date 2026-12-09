# 23 Render the R Markdown report and check the Quarto document's R code
# Run: Rscript 23_rmarkdown_and_quarto/23_render.R
# Output: output/report.html (rendering needs pandoc, which ships with RStudio)

here <- "23_rmarkdown_and_quarto"
if (!dir.exists(here)) here <- "."                    # allow running from inside the folder
out_dir <- normalizePath(Sys.getenv("PLOT_DIR", "output"), mustWork = FALSE)
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---- 1. Render R Markdown to HTML ----
if (rmarkdown::pandoc_available()) {
  html <- rmarkdown::render(file.path(here, "report.Rmd"), output_dir = out_dir,
                            intermediates_dir = tempdir(), quiet = TRUE)
  cat("Rendered:", basename(html), "\n")
  # Same report, different parameter
  html6 <- rmarkdown::render(file.path(here, "report.Rmd"), output_dir = out_dir,
                             output_file = "report_6cyl.html", params = list(min_cyl = 6),
                             intermediates_dir = tempdir(), quiet = TRUE)
  cat("Rendered:", basename(html6), "\n")
} else {
  cat("pandoc not found: skipping HTML rendering\n")
}

# ---- 2. Extract and run the code from both documents (no pandoc or Quarto needed) ----
run_chunks <- function(path) {
  tmp_rmd <- tempfile(fileext = ".Rmd")
  file.copy(path, tmp_rmd)
  code_file <- knitr::purl(tmp_rmd, output = tempfile(fileext = ".R"), quiet = TRUE, documentation = 0)
  env <- new.env()
  env$params <- list(min_cyl = 4)
  pdf(NULL)                                   # discard plots
  on.exit(invisible(dev.off()))
  sys.source(code_file, envir = env)
  cat("Ran all R chunks in", basename(path), "\n")
}
run_chunks(file.path(here, "report.Rmd"))
run_chunks(file.path(here, "report.qmd"))

# ---- 3. Other output formats (need extra tools) ----
# rmarkdown::render("report.Rmd", "pdf_document")   # needs LaTeX (tinytex::install_tinytex())
# rmarkdown::render("report.Rmd", "word_document")
# quarto::quarto_render("report.qmd")              # needs the Quarto CLI
