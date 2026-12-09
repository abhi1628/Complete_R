# 23 R Markdown and Quarto

Reproducible reports: one document holds your text, your code and its results, and re-rendering it updates every number, table and chart. This is how analyses, papers, slides, dashboards, books and websites are produced in R.

## Files

| File | What it is |
|------|------------|
| `report.Rmd` | An R Markdown report with YAML header, chunk options, inline R, a table, a plot, a parameter and a Python chunk |
| `report.qmd` | The same report in Quarto, with `#|` chunk options, cross-references and a callout |
| `23_render.R` | Renders `report.Rmd` to HTML twice (different parameters) and runs every R chunk of both documents |
| `23_literate.py` | Python "percent format" script: runs as a script, opens as a notebook, renders with Quarto |

Run `Rscript 23_rmarkdown_and_quarto/23_render.R` from the repository root; HTML goes to `output/`.

## Theory

### Literate programming

Copying numbers from R into a Word document is slow and error-prone. In a literate document the analysis **is** the report: change the data, re-render, and everything updates. It also documents exactly how each result was produced.

### Anatomy of an R Markdown file

1. **YAML header** between `---` lines: title, author, date, output format, parameters.
2. **Markdown text**: `#` headings, `**bold**`, `*italic*`, lists, links, tables, LaTeX maths `$\bar{x}$`.
3. **Code chunks** fenced with ```` ```{r label, options} ````.
4. **Inline code**: `` `r mean(x)` `` puts a computed value into a sentence.

`rmarkdown::render()` runs knitr (executes the code, producing Markdown) and then pandoc (converts Markdown into HTML, PDF, Word, slides...). In RStudio, the **Knit** button does the same.

### Chunk options

| Option | Effect |
|--------|--------|
| `echo = FALSE` | hide code, show results |
| `eval = FALSE` | show code, do not run it |
| `include = FALSE` | run, show nothing (setup chunks) |
| `message = FALSE`, `warning = FALSE` | hide messages and warnings |
| `fig.width`, `fig.height`, `fig.cap` | figure size and caption |
| `cache = TRUE` | reuse results of slow chunks |
| `results = "asis"` | output raw Markdown |

Set defaults for the whole document with `knitr::opts_chunk$set()`.

### Parameters

Declare `params:` in the YAML header and use `params$name` in code. Render the same template for every region, month or client with `rmarkdown::render(..., params = list(...))`.

### Quarto

Quarto (2022+) is the next-generation, language-agnostic version of R Markdown from Posit. Differences you will notice:

- It is a separate command-line program (`quarto render`, `quarto preview`), bundled with recent RStudio.
- Chunk options are written as `#| option: value` comments inside the chunk.
- It runs Python natively through Jupyter, so the same tool serves both languages.
- Built-in cross-references (`@fig-x`, `@tbl-y`), callouts, tabsets, and project types for websites, books, blogs and presentations (revealjs).
- Inline R code is `` `{r} expr` ``.

R Markdown remains fully supported; new projects usually start with Quarto.

### Output formats

| Format | R Markdown | Quarto |
|--------|-----------|--------|
| HTML page | `html_document` | `html` |
| PDF | `pdf_document` (needs LaTeX: `tinytex`) | `pdf` (or `typst`) |
| Word | `word_document` | `docx` |
| Slides | `ioslides_presentation`, xaringan | `revealjs`, `pptx` |
| Dashboard | flexdashboard | `dashboard` |
| Book / website | bookdown, blogdown | `project: type: book / website` |

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Notebook-style document | R Markdown `.Rmd`, Quarto `.qmd` | Jupyter `.ipynb`, Quarto `.qmd`, percent-format `.py` |
| Render | `rmarkdown::render()`, `quarto render` | `jupyter nbconvert --execute`, `quarto render` |
| Inline value | `` `r x` `` / `` `{r} x` `` | Markdown cell with `IPython.display.Markdown`, or f-string output |
| Table | `knitr::kable(df)`, gt | `df.to_markdown()`, great_tables |
| Parameters | `params:` in YAML | papermill `parameters` cell, Quarto `-P` |
| Hide code | `echo = FALSE` | cell tag `remove-input`, `#| echo: false` |
| Interactive app | Shiny | Streamlit, Dash, Shiny for Python |

## Exercises

1. Add a parameter `transmission` to `report.Rmd` and filter by it.
2. Render the report as a Word document.
3. Turn `report.qmd` into a revealjs slide deck by changing the format and splitting sections with `##`.
