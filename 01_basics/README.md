# 01 Basics

Your first steps in R: using the console as a calculator, storing values in variables, and recognising the basic data types.

## Files

| File | What it is |
|------|------------|
| `R_from_scratch_day1.ipynb` | Original Day 1 notebook (arithmetic, variables, vectors, lists, arrays, data frames) |
| `01_basics.R` | Arithmetic, assignment, atomic types, special values, printing |
| `01_basics.py` | The same examples in Python, section by section |

## Theory

### What R is

R was created by Ross Ihaka and Robert Gentleman at the University of Auckland (first released 1993) as an open-source implementation of the S language from Bell Labs. It is a vectorised, dynamically typed, interpreted language designed for statistics and data analysis. The R Core Team maintains the language; CRAN hosts over 21,000 add-on packages.

Key ideas that make R feel different from Python:

- **Everything is a vector.** `5` is a numeric vector of length 1. Most operations work element by element on whole vectors without a loop.
- **Indexing starts at 1**, not 0.
- **Copy-on-modify.** Assigning an object to a new name does not copy it, but changing either one creates a copy. Functions never modify their arguments in place.
- **Functions are first-class** and R has a strong functional-programming flavour.
- **Missing data is built in.** `NA` exists for every type and most functions have an `na.rm` argument.

### Assignment

`<-` is the conventional assignment operator. `=` also works at the top level but is mainly used to name arguments in function calls (`mean(x, na.rm = TRUE)`). Use `<-` for assignment and `=` for arguments, which is the tidyverse style guide convention.

### Atomic types

| R type (`typeof`) | Example | Python equivalent |
|-------------------|---------|-------------------|
| `double` | `3.14`, `5` | `float` |
| `integer` | `5L` | `int` |
| `character` | `"hi"` | `str` |
| `logical` | `TRUE`, `FALSE`, `NA` | `bool` |
| `complex` | `2+3i` | `complex` (`2+3j`) |
| `raw` | `as.raw(255)` | `bytes` |

`class()` tells you how an object behaves (its class for method dispatch), `typeof()` tells you how it is stored, and `str()` gives a compact summary of any object.

Note that a plain number such as `5` is a **double** in R. You need the `L` suffix (`5L`) to get an integer. In Python, `5` is an `int` and `5.0` is a `float`.

### Special values

| Value | Meaning | Python |
|-------|---------|--------|
| `NA` | missing value (has a type: `NA_integer_`, `NA_character_`, ...) | `None`, `np.nan`, `pd.NA` |
| `NULL` | no object at all, length 0 | `None` |
| `NaN` | not a number, e.g. `0/0` | `float("nan")` |
| `Inf`, `-Inf` | infinity, e.g. `1/0` | `math.inf` (but `1/0` raises in Python) |

### Printing

At the console, a top-level expression is printed automatically. Inside functions and loops it is not, so use `print()` for objects and `cat()` for plain text. `paste()` and `paste0()` join strings (vectorised), `sprintf()` formats with C-style placeholders and `format()` controls number display.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Power | `2^3` | `2 ** 3` |
| Remainder | `7 %% 3` | `7 % 3` |
| Integer division | `7 %/% 3` | `7 // 3` |
| Assign | `x <- 5` | `x = 5` |
| Integer literal | `5L` | `5` |
| Type of object | `class(x)`, `typeof(x)` | `type(x)` |
| Convert | `as.integer("4")` | `int("4")` |
| Failed conversion | gives `NA` with a warning | raises `ValueError` |
| Join strings | `paste("a", "b")` | `" ".join(["a", "b"])` |
| Format | `sprintf("%.2f", x)` | `f"{x:.2f}"` |
| Print text | `cat("x is", x, "\n")` | `print("x is", x)` |
| List variables | `ls()` | `dir()` |
| Delete variable | `rm(x)` | `del x` |
| Help | `?mean` | `help(len)` |

## Common pitfalls

- `x < -5` (comparison with -5) versus `x <- 5` (assignment): spaces matter for readability.
- Avoid naming variables `c`, `t`, `T`, `F`, `sum` or `mean`. R still finds the function when you call it, but the code becomes confusing, and `T`/`F` can be overwritten, so always write `TRUE`/`FALSE` in full.
- `0.1 + 0.2 == 0.3` is `FALSE` in both languages. Use `isTRUE(all.equal(a, b))` in R or `math.isclose(a, b)` in Python.

## Exercises

1. Convert 100 degrees Fahrenheit to Celsius using `(F - 32) * 5 / 9`.
2. Store your name and age in variables and print `"<name> is <age> years old"` with `sprintf()`.
3. What do `typeof(1:2)`, `typeof(c(1, 2))` and `typeof(c(1, "a"))` return, and why?
