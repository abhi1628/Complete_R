# 01 Basics: arithmetic, variables, types, printing, getting help
# Run: Rscript 01_basics/01_basics.R
# Python version: 01_basics.py

# ---- 1. R as a calculator ----
2 + 3          # 5
5 - 2          # 3
3 * 4          # 12
10 / 2         # 5  (always floating point division)
2^3            # 8  (** also works but ^ is idiomatic)
7 %% 3         # 1  remainder
7 %/% 3        # 2  integer division
sqrt(16)       # 4
abs(-4.5)      # 4.5
exp(1)         # 2.718282
log(100)       # natural log
log10(100)     # 2
log(8, base = 2)  # 3
round(3.14159, 2) # 3.14
signif(123456, 2) # 120000
ceiling(2.1); floor(2.9); trunc(-2.7)

# Top-level expressions auto-print in the console, but NOT inside functions or
# loops, and not when a script runs with Rscript unless they are at top level.
# Use print() or cat() when you want output to be explicit.
print(1 / 3)
print(1 / 3, digits = 3)

# ---- 2. Assigning variables ----
x <- 5        # preferred assignment operator
y = 10        # also works at top level
15 -> z       # right assignment, rarely used
assign("w", 20)  # assignment by name
print(c(x, y, z, w))

# Names are case sensitive and may contain letters, digits, . and _
my_value <- 1
my.value <- 2   # dots are legal, but snake_case is the modern style
print(my_value == my.value)

# ---- 3. Basic data types (atomic modes) ----
a <- "mystring"   # character
b <- 5            # numeric (double)
n <- 5L           # integer (note the L suffix)
cpx <- 2 + 3i     # complex
d <- TRUE         # logical
r <- charToRaw("A")  # raw bytes

for (v in list(a, b, n, cpx, d, r)) {
  cat(sprintf("%-10s class=%-10s typeof=%s\n", format(v), class(v), typeof(v)))
}

# is.* tests and as.* conversions
is.numeric(b); is.character(a); is.integer(b)
as.integer("42") + 1L
as.numeric("3.5")
as.character(99)
as.logical(c("TRUE", "false", "T", "yes"))  # "yes" becomes NA

# ---- 4. Special values ----
NA            # missing value
NULL          # absence of an object
NaN           # not a number: 0 / 0
Inf; -Inf     # 1 / 0
is.na(c(1, NA, 3))
is.nan(0 / 0)
is.null(NULL)
.Machine$integer.max
.Machine$double.eps

# ---- 5. Printing and formatting ----
name <- "R"
year <- 1993
cat("Language:", name, "first released in", year, "\n")
print(paste("Hello", "World"))          # separator " "
print(paste0("file_", 1:3, ".csv"))     # no separator, vectorised
print(sprintf("pi to 3 dp is %.3f", pi))
print(format(1234567.891, big.mark = ",", nsmall = 2))
message("message() writes to stderr, useful for progress notes")

# ---- 6. Workspace helpers ----
ls()                     # objects in the current environment
exists("x")
rm(w)
exists("w")
# ?mean or help("mean") opens documentation; example("mean") runs its examples
# str() is the most useful function for inspecting any object
str(list(a = 1, b = "x"))
