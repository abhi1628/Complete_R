# 04 Loops and problem solving: classic exercises, each solved two ways
# (an explicit loop and an idiomatic vectorised version).
# Run: Rscript 04_loops_and_problem_solving/04_problems.R

# ---- 1. Sum of a vector ----
numbers <- c(1, 2, 3, 4, 5)
total <- 0
for (num in numbers) total <- total + num
cat("Loop sum:", total, " Vectorised sum:", sum(numbers), "\n")

# ---- 2. Factorial: while loop, recursion, built-in ----
factorial_while <- function(n) {
  result <- 1
  i <- 1
  while (i <= n) {
    result <- result * i
    i <- i + 1
  }
  result
}
factorial_rec <- function(n) if (n <= 1) 1 else n * factorial_rec(n - 1)
cat("5! =", factorial_while(5), factorial_rec(5), factorial(5), prod(1:5), "\n")

# ---- 3. Fibonacci ----
fibonacci <- function(n_terms) {
  fib <- numeric(n_terms)            # preallocate
  if (n_terms >= 1) fib[1] <- 0
  if (n_terms >= 2) fib[2] <- 1
  for (i in seq_len(n_terms)[-(1:2)]) fib[i] <- fib[i - 1] + fib[i - 2]
  fib
}
print(fibonacci(10))
print(fibonacci(1))

# ---- 4. Multiplication table ----
number <- 5
for (i in 1:10) cat(sprintf("%d x %2d = %2d\n", number, i, number * i))
# Vectorised: one call, no loop
cat(sprintf("%d x %2d = %2d", number, 1:10, number * 1:10), sep = "\n")
# Whole 1-9 table at once
print(outer(1:9, 1:9))

# ---- 5. Countdown ----
for (k in 5:1) cat(k, "")
cat("liftoff\n")

# ---- 6. Prime numbers ----
is_prime <- function(num) {
  if (num < 2) return(FALSE)
  if (num < 4) return(TRUE)            # 2 and 3
  if (num %% 2 == 0) return(FALSE)
  i <- 3
  while (i * i <= num) {               # only odd divisors up to sqrt(num)
    if (num %% i == 0) return(FALSE)
    i <- i + 2
  }
  TRUE
}
print(Filter(is_prime, 1:50))

# Sieve of Eratosthenes, vectorised
sieve <- function(n) {
  is_p <- rep(TRUE, n)
  is_p[1] <- FALSE
  for (i in 2:floor(sqrt(n))) if (is_p[i]) is_p[seq(i * i, n, by = i)] <- FALSE
  which(is_p)
}
print(identical(sieve(50), Filter(is_prime, 1:50)))

# ---- 7. Splitting a number into digits ----
digits_of <- function(num) as.numeric(strsplit(as.character(abs(num)), "")[[1]])
print(digits_of(12345))
# Arithmetic version without strings
digits_math <- function(num) {
  num <- abs(num)
  if (num == 0) return(0)
  rev(num %/% 10^(0:floor(log10(num))) %% 10)
}
print(digits_math(12345))

# ---- 8. Armstrong numbers ----
is_armstrong <- function(num) {
  d <- digits_of(num)
  sum(d^length(d)) == num
}
print(Filter(is_armstrong, 1:1000))

# ---- 9. Sum of digits ----
sum_of_digits <- function(num) sum(digits_of(num))
cat("Sum of digits of 12345:", sum_of_digits(12345), "\n")

# ---- 10. More classics ----
is_palindrome <- function(s) {
  s <- tolower(gsub("[^[:alnum:]]", "", s))
  s == paste(rev(strsplit(s, "")[[1]]), collapse = "")
}
print(is_palindrome("A man, a plan, a canal: Panama"))

gcd <- function(a, b) if (b == 0) a else gcd(b, a %% b)
lcm <- function(a, b) a * b / gcd(a, b)
cat("gcd(48, 18) =", gcd(48, 18), " lcm(4, 6) =", lcm(4, 6), "\n")

fizzbuzz <- ifelse(1:15 %% 15 == 0, "FizzBuzz",
            ifelse(1:15 %% 3 == 0, "Fizz",
            ifelse(1:15 %% 5 == 0, "Buzz", 1:15)))
print(fizzbuzz)

to_binary <- function(n) {
  if (n == 0) return("0")
  bits <- c()
  while (n > 0) {
    bits <- c(n %% 2, bits)
    n <- n %/% 2
  }
  paste(bits, collapse = "")
}
print(to_binary(10)); print(strtoi("1010", base = 2))

leap_year <- function(y) (y %% 4 == 0 & y %% 100 != 0) | y %% 400 == 0
print(leap_year(c(1900, 2000, 2024, 2026)))

bubble_sort <- function(v) {
  n <- length(v)
  for (i in seq_len(n - 1)) {
    for (j in seq_len(n - i)) {
      if (v[j] > v[j + 1]) v[c(j, j + 1)] <- v[c(j + 1, j)]
    }
  }
  v
}
print(bubble_sort(c(64, 34, 25, 12, 22, 11, 90)))

binary_search <- function(v, target) {
  lo <- 1; hi <- length(v)
  while (lo <= hi) {
    mid <- (lo + hi) %/% 2
    if (v[mid] == target) return(mid)
    if (v[mid] < target) lo <- mid + 1 else hi <- mid - 1
  }
  -1
}
print(binary_search(c(1, 3, 5, 7, 9, 11), 7))

# Count vowels
count_vowels <- function(s) sum(strsplit(tolower(s), "")[[1]] %in% c("a", "e", "i", "o", "u"))
print(count_vowels("Programming in R"))
