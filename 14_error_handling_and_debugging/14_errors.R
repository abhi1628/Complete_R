# 14 Error handling, conditions and debugging
# Run: Rscript 14_error_handling_and_debugging/14_errors.R

# ---- 1. Signalling conditions ----
# message() -> information, warning() -> something odd, stop() -> cannot continue
check_age <- function(age) {
  if (!is.numeric(age)) stop("age must be numeric, got ", class(age))
  if (age < 0) stop("age cannot be negative")
  if (age > 120) warning("age ", age, " looks unrealistic")
  message("checking age ", age)
  invisible(TRUE)
}

# ---- 2. try(): run and keep going ----
res <- try(check_age("ten"), silent = TRUE)
print(class(res))
print(inherits(res, "try-error"))
cat("Error text:", attr(res, "condition")$message, "\n")

# ---- 3. tryCatch(): handle each condition type ----
safe_check <- function(age) {
  tryCatch(
    {
      check_age(age)
      "valid"
    },
    warning = function(w) paste("warning:", conditionMessage(w)),
    error   = function(e) paste("error:", conditionMessage(e)),
    finally = cat("[finished checking", format(age), "]\n")
  )
}
print(safe_check(30))
print(safe_check(150))
print(safe_check(-5))
print(safe_check("x"))

# Returning a default value on error
to_number <- function(x) tryCatch(as.numeric(x), warning = function(w) NA_real_)
print(sapply(c("1", "2.5", "abc"), to_number))

# ---- 4. withCallingHandlers(): log and continue ----
log_warnings <- function(expr) {
  withCallingHandlers(expr, warning = function(w) {
    cat("LOG:", conditionMessage(w), "\n")
    invokeRestart("muffleWarning")    # keep running, suppress the default print
  })
}
out <- log_warnings({
  warning("first issue")
  warning("second issue")
  "done after warnings"
})
print(out)

# ---- 5. Suppressing ----
print(suppressWarnings(as.integer("x")))
suppressMessages(check_age(40))

# ---- 6. Custom condition classes ----
validation_error <- function(msg, field) {
  structure(class = c("validation_error", "error", "condition"),
            list(message = msg, call = sys.call(-1), field = field))
}
validate_user <- function(user) {
  if (is.null(user$email)) stop(validation_error("email is required", "email"))
  if (!grepl("@", user$email)) stop(validation_error("email is invalid", "email"))
  TRUE
}
result <- tryCatch(
  validate_user(list(name = "Asha", email = "asha.example.com")),
  validation_error = function(e) sprintf("Field '%s': %s", e$field, conditionMessage(e)),
  error = function(e) "some other error"
)
print(result)
# rlang::abort(class = ...) and cli::cli_abort() give the same with nicer messages

# ---- 7. on.exit(): clean-up that always runs ----
with_temp_file <- function() {
  f <- tempfile()
  writeLines("data", f)
  on.exit({
    unlink(f)
    cat("temp file removed\n")
  }, add = TRUE)
  stop("something failed while the file was open")
}
try(with_temp_file(), silent = TRUE)

# ---- 8. Retrying ----
retry <- function(f, attempts = 3) {
  for (i in seq_len(attempts)) {
    result <- tryCatch(f(), error = function(e) {
      cat("attempt", i, "failed:", conditionMessage(e), "\n")
      NULL
    })
    if (!is.null(result)) return(result)
  }
  stop("all ", attempts, " attempts failed")
}
calls <- 0
flaky <- function() {
  calls <<- calls + 1
  if (calls < 3) stop("temporary failure") else "success"
}
print(retry(flaky))

# ---- 9. Assertions ----
stopifnot("x must be positive" = 5 > 0, is.character("a"))
print(tryCatch(stopifnot("x must be positive" = -1 > 0), error = conditionMessage))
print(tryCatch(match.arg("mode", c("mean", "median")), error = conditionMessage))

# ---- 10. Debugging tools (interactive) ----
# traceback()       after an error, shows the call stack
# browser()         pause inside a function and inspect variables
# debug(f) / debugonce(f)   step through f line by line
# options(error = recover)  open a browser at the frame where an error happened
# print / cat / message     the simplest debugging of all
# RStudio: click in the margin to set a breakpoint
f1 <- function(x) f2(x)
f2 <- function(x) log(x)
print(tryCatch(f1("a"), error = function(e) deparse(conditionCall(e))))

# warning() vs stop() vs signalCondition(): the condition system is like
# exceptions, but handlers can choose to resume (restarts) instead of unwinding.
