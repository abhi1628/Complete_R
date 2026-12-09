# 21 Environments and metaprogramming
# Run: Rscript 21_environments_and_metaprogramming/21_metaprogramming.R

# =====================================================================
# Part A: environments
# =====================================================================
# ---- 1. What an environment is: a bag of names with a parent ----
e <- new.env()
assign("x", 10, envir = e)
e$y <- 20
print(ls(e)); print(get("x", envir = e)); print(mget(c("x", "y"), envir = e))
print(exists("x", envir = e, inherits = FALSE))
print(environmentName(globalenv())); print(environmentName(parent.env(globalenv())))

# The search path: where R looks for names typed at the console
print(head(search(), 4))

# ---- 2. Function environments ----
f <- function() {
  local_var <- 1
  print(environment())          # a fresh environment for every call
  print(parent.env(environment()))   # the environment where f was defined
}
f()
print(environmentName(environment(mean)))   # mean lives in base

# ---- 3. Environments are mutable and shared (reference semantics) ----
modify <- function(env) env$count <- env$count + 1
counter_env <- new.env(); counter_env$count <- 0
for (i in 1:3) modify(counter_env)
print(counter_env$count)        # 3: no copy was made, unlike lists

# A tiny cache built on an environment
cache <- new.env()
slow_square <- function(n) {
  key <- as.character(n)
  if (!is.null(cache[[key]])) return(cache[[key]])
  Sys.sleep(0.01)
  cache[[key]] <- n^2
}
invisible(slow_square(9)); print(ls(cache))

# ---- 4. local(), sys.function() and dynamic lookup ----
total <- local({ a <- 2; b <- 3; a * b })
print(total); print(exists("a"))   # a and b did not leak out
caller_name <- function() deparse(sys.call(-1)[[1]])
who_called_me <- function() caller_name()
print(who_called_me())

# =====================================================================
# Part B: metaprogramming (code that works on code)
# =====================================================================
# ---- 5. Quoting: capture code without running it ----
expr <- quote(x * 2 + y)
print(expr); print(class(expr))
print(eval(expr, list(x = 5, y = 1)))     # evaluate in a custom environment
print(as.list(expr))                      # a call is a tree: `+`, (x * 2), y
call2 <- call("round", 3.14159, 2)
print(call2); print(eval(call2))
parsed <- parse(text = "1 + 2 * 3")[[1]]
print(eval(parsed)); print(deparse(parsed))

# Modifying code
expr2 <- expr
expr2[[1]] <- as.name("-")
print(expr2); print(eval(expr2, list(x = 5, y = 1)))

# ---- 6. substitute(): capture the expression an argument was called with ----
show_expr <- function(arg) {
  code <- deparse(substitute(arg))
  cat(code, "=", arg, "\n")
}
show_expr(2 + 3 * 4)
my_plot_label <- function(x) paste("Values of", deparse(substitute(x)))
print(my_plot_label(mtcars$mpg))

# ---- 7. Non-standard evaluation: how subset() and dplyr find column names ----
my_subset <- function(df, condition) {
  rows <- eval(substitute(condition), df, parent.frame())
  df[rows, , drop = FALSE]
}
print(my_subset(mtcars, mpg > 30 & hp < 70))
threshold <- 30
print(nrow(my_subset(mtcars, mpg > threshold)))   # falls back to the caller's variables

with(mtcars, print(mean(mpg[cyl == 4])))          # with() uses the same idea

# ---- 8. Building functions programmatically ----
make_fn <- function(arg_name, body_expr) {
  f <- function() NULL
  formals(f) <- setNames(alist(x = ), arg_name)
  body(f) <- body_expr
  f
}
triple <- make_fn("n", quote(n * 3))
print(triple(7)); print(triple)

# ---- 9. rlang / tidy evaluation (used by dplyr, ggplot2) ----
suppressPackageStartupMessages(library(dplyr))
library(rlang)
group_mean <- function(df, group, value) {
  group <- enquo(group); value <- enquo(value)
  df |> group_by(!!group) |> summarise(mean = mean(!!value), .groups = "drop")
}
print(group_mean(mtcars, cyl, mpg))
cols <- c("mpg", "hp")
mtcars |> summarise(across(all_of(cols), mean)) |> print()
e1 <- expr(1 + !!(2 * 3))      # !! injects a value into the captured code
print(e1)
print(sym("mpg")); print(exprs(a + b, c * d))

# ---- 10. When to use metaprogramming ----
# Use it for: DSLs (dplyr verbs, formulas, ggplot aes), labels from code, code generation.
# Avoid it for everyday logic: eval(parse(text = ...)) on user input is unsafe and hard to debug.
