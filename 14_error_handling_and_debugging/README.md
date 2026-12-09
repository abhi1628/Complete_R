# 14 Error Handling and Debugging

How R signals problems (messages, warnings, errors), how to catch and recover from them, and how to find bugs.

## Files

| File | What it is |
|------|------------|
| `14_errors.R` | `stop`/`warning`/`message`, `try`, `tryCatch`, `withCallingHandlers`, custom conditions, `on.exit`, retry, assertions, debugging tools |
| `14_errors.py` | Exceptions, `warnings`, `logging`, custom exception classes, `finally`, `assert` |

## Theory

### The condition system

R has three built-in kinds of condition:

| Condition | Signal with | Default effect | Python analogue |
|-----------|-------------|----------------|-----------------|
| message | `message()` | prints to stderr, continues | `logging.info()` |
| warning | `warning()` | printed after the call, continues | `warnings.warn()` |
| error | `stop()` | aborts the current call | `raise Exception` |

Errors are like Python exceptions. Warnings are different: in R they do not interrupt execution unless you convert them (`options(warn = 2)`) or catch them.

### Handling tools

- `try(expr, silent = TRUE)` runs `expr`; on error it returns an object of class `"try-error"` instead of stopping.
- `tryCatch(expr, error = function(e) ..., warning = function(w) ..., finally = ...)` is the full equivalent of Python's `try/except/finally`. The handler's return value becomes the value of `tryCatch()`. Execution does **not** return to `expr` after a handler runs.
- `withCallingHandlers()` runs a handler and then **continues** where the condition was signalled (for warnings and messages, using `invokeRestart("muffleWarning")`). Use it for logging. Python has no direct equivalent because exceptions always unwind the stack.
- `suppressWarnings()`, `suppressMessages()` silence conditions. Use sparingly.

### Custom conditions

A condition is just a list with `message` and `call`, plus a class vector. Give your errors a specific class (`c("validation_error", "error", "condition")`) so callers can handle them separately, exactly like subclassing `Exception` in Python. `rlang::abort(class = "...")` and `cli::cli_abort()` make this easier and produce better messages.

### Clean-up

`on.exit(expr, add = TRUE)` registers code that runs when the function exits, whether normally or through an error. Use it to close connections, delete temp files and restore options. It is R's version of `finally` or a `with` block.

### Defensive programming

- `stopifnot()` for quick checks; give each condition a name to set the message.
- `match.arg()` validates a string argument against allowed values.
- Fail early with a clear message rather than returning wrong results.

### Debugging workflow

1. Read the error message; run `traceback()` to see which call failed.
2. Reproduce with the smallest input.
3. Put `browser()` inside the function, or call `debugonce(f)`, and step through (`n` next, `s` step in, `c` continue, `Q` quit).
4. `options(error = recover)` lets you choose a frame to inspect after any error.
5. In RStudio, set breakpoints by clicking left of the line number.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Raise error | `stop("msg")` | `raise ValueError("msg")` |
| Warn | `warning("msg")` | `warnings.warn("msg")` |
| Info | `message("msg")` | `logging.info("msg")` |
| Catch | `tryCatch(expr, error = function(e) ...)` | `try: ... except Exception as e: ...` |
| Error text | `conditionMessage(e)` | `str(e)` |
| Finally | `finally = ...` or `on.exit()` | `finally:` or `with` |
| Catch and resume | `withCallingHandlers()` + restart | not available |
| Custom error | `structure(class = c("my_error", "error", "condition"), ...)` | `class MyError(Exception)` |
| Assert | `stopifnot(x > 0)` | `assert x > 0` |
| Stack trace | `traceback()` | `traceback.print_exc()` |
| Breakpoint | `browser()` | `breakpoint()` |
| Step debugger | `debug(f)`, `debugonce(f)` | `pdb` |
| Warnings as errors | `options(warn = 2)` | `warnings.simplefilter("error")` |

## Exercises

1. Write `safe_divide(a, b)` that returns `NA` with a warning when `b` is 0 and errors if either input is not numeric.
2. Read a list of file paths, skipping (and reporting) any that do not exist, using `tryCatch()`.
3. Create an `http_error` condition class carrying a `status` field and handle 404 differently from 500.
