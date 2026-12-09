# 05 Functions and scoping
# Run: Rscript 05_functions_and_scoping/05_functions.R

# ---- 1. Defining and calling ----
square <- function(x) {
  x^2                    # the last expression is returned automatically
}
print(square(4))
print(square(1:5))       # works on vectors because ^ is vectorised

# Explicit return() is used for early exits
safe_sqrt <- function(x) {
  if (x < 0) return(NA_real_)
  sqrt(x)
}
print(c(safe_sqrt(9), safe_sqrt(-1)))

# ---- 2. Arguments: defaults, named, partial matching ----
greet <- function(name, greeting = "Hello", punct = "!") {
  paste0(greeting, ", ", name, punct)
}
print(greet("Asha"))
print(greet("Asha", greeting = "Hi"))
print(greet(punct = "?", name = "Ravi"))   # named args in any order
print(args(greet))
print(formals(greet)$greeting)

# missing() checks whether an argument was supplied
area <- function(w, h) {
  if (missing(h)) h <- w   # square by default
  w * h
}
print(c(area(3), area(3, 4)))

# ---- 3. Variable number of arguments: ... ----
my_sum <- function(...) {
  args <- list(...)
  cat("received", length(args), "arguments named", names(args), "\n")
  sum(...)
}
print(my_sum(1, 2, 3))
print(my_sum(a = 1, b = 2))

# Passing ... on to another function
plot_mean <- function(x, ...) mean(x, ...)
print(plot_mean(c(1, NA, 3), na.rm = TRUE))

# ---- 4. Returning several values ----
stats <- function(x) list(mean = mean(x), sd = sd(x), n = length(x))
res <- stats(c(2, 4, 4, 4, 5, 5, 7, 9))
print(res$mean); str(res)

# ---- 5. Lazy evaluation ----
# Arguments are only evaluated when used
lazy <- function(a, b) {
  cat("only a is used:", a, "\n")
}
lazy(1, stop("this error is never raised"))
# force() evaluates immediately, important in function factories
default_depends <- function(x, y = x * 2) x + y
print(default_depends(5))

# ---- 6. Scoping: lexical scope and environments ----
z <- 10
add_z <- function(x) x + z      # z is found in the defining (global) environment
print(add_z(5))
shadow <- function() {
  z <- 100                      # a new local z; global z is unchanged
  z
}
print(c(shadow(), z))

counter_bad <- function() z <- z + 1   # modifies a local copy only
counter_bad(); print(z)
increment_global <- function() z <<- z + 1   # <<- assigns in the parent scope
increment_global(); print(z)

# ---- 7. Closures and function factories ----
make_counter <- function() {
  count <- 0
  function() {
    count <<- count + 1
    count
  }
}
counter <- make_counter()
counter(); counter()
print(counter())

power_factory <- function(exp) {
  force(exp)
  function(x) x^exp
}
cube <- power_factory(3)
print(cube(2))

# ---- 8. Anonymous functions and higher-order functions ----
print(sapply(1:5, function(x) x * 10))
print(sapply(1:5, \(x) x * 10))        # shorthand lambda, R >= 4.1
compose <- function(f, g) function(x) f(g(x))
sqrt_then_round <- compose(round, sqrt)
print(sqrt_then_round(10))
print(do.call(paste, list("a", "b", sep = "-")))   # call with a list of args
print(Reduce(`+`, 1:5, accumulate = TRUE))

# ---- 9. Recursion and memoisation ----
fib_memo <- local({
  memo <- c(1, 1)
  function(n) {
    if (n <= length(memo) && !is.na(memo[n])) return(memo[n])
    value <- fib_memo(n - 1) + fib_memo(n - 2)
    memo[n] <<- value
    value
  }
})
print(fib_memo(50))

# ---- 10. Checking inputs ----
bmi <- function(weight, height) {
  stopifnot(is.numeric(weight), is.numeric(height), all(height > 0))
  weight / height^2
}
print(round(bmi(c(64, 80), c(1.67, 1.82)), 2))
print(tryCatch(bmi("64", 1.7), error = function(e) conditionMessage(e)))

# ---- 11. Documenting a function (roxygen style, see topic 24) ----
#' Convert Celsius to Fahrenheit
#' @param c numeric vector of temperatures in Celsius
#' @return numeric vector in Fahrenheit
c_to_f <- function(c) c * 9 / 5 + 32
print(c_to_f(c(0, 37, 100)))

# ---- 12. Functions are objects ----
print(class(mean)); print(is.function(sum))
body(square); print(deparse(body(square)))
fns <- list(min = min, max = max, mean = mean)
print(sapply(fns, function(f) f(c(3, 9, 1))))
