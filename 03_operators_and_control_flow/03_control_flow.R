# 03 Operators and control flow
# Run: Rscript 03_operators_and_control_flow/03_control_flow.R

# ---- 1. Arithmetic, relational and logical operators ----
print(c(5 + 3, 5 - 3, 5 * 3, 5 / 3, 5^3, 5 %% 3, 5 %/% 3))
print(c(5 > 3, 5 < 3, 5 >= 3, 5 <= 3, 5 != 3, 5 == 3))

# Element-wise logical operators work on whole vectors
x <- c(TRUE, TRUE, FALSE)
y <- c(TRUE, FALSE, FALSE)
print(x & y); print(x | y); print(!x); print(xor(x, y))

# Short-circuit operators take ONE value each; use them in if()
a <- 5
if (a > 0 && sqrt(a) > 2) print("both conditions TRUE")
if (is.null(NULL) || stop("never evaluated")) print("|| stops early")

# ---- 2. Special operators ----
print(5:10)
print(5 %in% c(1, 2, 3, 4, 5, 6))
print(1:10 %in% 5:8)
m <- matrix(1:4, 2)
print(m %*% m)         # matrix multiplication
print(c(1, 2) %o% c(1, 2))   # outer product

# Your own infix operator
`%+%` <- function(a, b) paste(a, b)
print("Hello" %+% "World")

# The native pipe (R >= 4.1) passes the left side as the first argument
c(1, 4, 9) |> sqrt() |> sum() |> print()

# ---- 3. if / else if / else ----
check_sign <- function(num) {
  if (num > 0) {
    "positive"
  } else if (num < 0) {
    "negative"
  } else {
    "zero"
  }
}
for (n in c(-10, 0, 7)) cat(n, "is", check_sign(n), "\n")

# if is an expression and returns a value
grade <- if (82 >= 50) "pass" else "fail"
print(grade)

# ---- 4. Vectorised if: ifelse() and dplyr::case_when() style ----
scores <- c(35, 67, 89, 50)
print(ifelse(scores >= 50, "pass", "fail"))
# Nested categories with cut()
print(cut(scores, breaks = c(0, 49, 69, 100), labels = c("C", "B", "A")))

# ---- 5. switch() ----
calc <- function(op, a, b) {
  switch(op,
    "add" = a + b,
    "sub" = a - b,
    "mul" = ,              # fall through to the next value
    "times" = a * b,
    stop("unknown operator: ", op)
  )
}
print(calc("add", 2, 3)); print(calc("mul", 2, 3)); print(calc("times", 4, 3))

# ---- 6. for, while, repeat ----
for (i in 1:3) cat("for iteration", i, "\n")
for (fruit in c("apple", "mango")) cat("fruit:", fruit, "\n")

i <- 1
while (i <= 3) {
  cat("while iteration", i, "\n")
  i <- i + 1
}

count <- 0
repeat {
  count <- count + 1
  if (count == 2) next      # skip the rest of this iteration
  if (count > 4) break      # leave the loop
  cat("repeat iteration", count, "\n")
}

# ---- 7. Programs from Day 2 ----
is_even <- function(num) num %% 2 == 0
num <- 10
if (is_even(num)) print(paste(num, "is even")) else print(paste(num, "is odd"))

factorial_loop <- function(n) {
  fact <- 1
  for (i in seq_len(n)) fact <- fact * i   # seq_len(0) is empty, so 0! = 1
  fact
}
print(paste("Factorial of 10 is", factorial_loop(10)))
print(paste("Factorial of 0 is", factorial_loop(0)))

# Reading input safely: readline() only works in an interactive session
read_number <- function(prompt, default) {
  if (interactive()) {
    value <- suppressWarnings(as.integer(readline(prompt)))
    if (!is.na(value)) return(value)
  }
  default
}
n <- read_number("Enter a number: ", default = 6)
print(paste("Factorial of", n, "is", factorial_loop(n)))
