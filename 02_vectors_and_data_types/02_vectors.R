# 02 Vectors and data types
# Run: Rscript 02_vectors_and_data_types/02_vectors.R

# ---- 1. Creating vectors ----
nums  <- c(1, 2, 3, 4, 5)          # c() = combine
chars <- c("a", "b", "c")
flags <- c(TRUE, FALSE, TRUE)
print(nums); print(class(nums)); print(length(nums))

seq1 <- 1:10                        # integer sequence
seq2 <- seq(1, 10, by = 2)          # step size
seq3 <- seq(0, 1, length.out = 5)   # fixed number of points
seq4 <- seq_len(5)                  # 1..5, safe when n could be 0
seq5 <- seq_along(chars)            # 1..length(chars)
rep1 <- rep(5, times = 3)
rep2 <- rep(c("x", "y"), times = 2)  # x y x y
rep3 <- rep(c("x", "y"), each = 2)   # x x y y
print(list(seq1, seq2, seq3, seq4, seq5, rep1, rep2, rep3))

empty <- numeric(0)                 # also character(0), logical(0)
zeros <- numeric(3)                 # 0 0 0, preallocation
print(length(empty)); print(zeros)

# ---- 2. Coercion: vectors hold one type ----
# logical < integer < double < character
print(c(1, "a", TRUE))     # all become character
print(c(1, TRUE, FALSE))   # TRUE -> 1, FALSE -> 0
print(sum(c(TRUE, TRUE, FALSE)))   # counting TRUEs is a common idiom
print(suppressWarnings(as.numeric(c("1", "2", "three"))))  # "three" -> NA (warns without suppressWarnings)

# ---- 3. Indexing (1-based) ----
v <- c(10, 20, 30, 40, 50)
v[1]               # first element
v[length(v)]       # last element
v[c(1, 3)]         # several positions
v[2:4]             # a slice
v[-1]              # everything except the first (negative = drop)
v[-(1:2)]
v[v > 25]          # logical indexing (filtering)
v[c(TRUE, FALSE)]  # logical index is recycled: 10 30 50
v[10]              # out of range gives NA, not an error
which(v > 25)      # positions where condition is TRUE
which.max(v); which.min(v)

# ---- 4. Named vectors ----
ages <- c(alice = 30, bob = 25, carol = 35)
ages["bob"]
names(ages)
ages[c("alice", "carol")]
names(ages)[2] <- "robert"
print(ages)

# ---- 5. Modifying ----
v[2] <- 99
v <- c(v, 60)          # append (creates a copy)
v <- append(v, 5, after = 0)
v[9] <- 1              # assigning past the end pads with NA
print(v)
v <- v[!is.na(v)]
print(v)

# ---- 6. Vectorised arithmetic and recycling ----
a <- c(1, 2, 3)
b <- c(10, 20, 30)
a + b          # 11 22 33
a * 2          # 2 4 6, the scalar is recycled
a^2
c(1, 2, 3, 4) + c(10, 20)   # shorter vector recycled: 11 22 13 24

# ---- 7. Summary functions ----
x <- c(4, 8, 15, 16, 23, 42)
sum(x); mean(x); median(x); var(x); sd(x)
min(x); max(x); range(x); prod(1:5)
cumsum(x); cumprod(1:5); diff(x)
quantile(x)
y <- c(1, NA, 3)
mean(y)                 # NA
mean(y, na.rm = TRUE)   # 2

# ---- 8. Sorting, ordering, sets ----
s <- c(3, 1, 2, 3, 5)
sort(s); sort(s, decreasing = TRUE)
order(s)          # positions that would sort s
rev(s)
unique(s); duplicated(s); table(s)
union(1:3, 2:5); intersect(1:3, 2:5); setdiff(1:5, 2:3)
3 %in% s

# ---- 9. Handy tests ----
any(s > 4); all(s > 0)
ifelse(s > 2, "big", "small")
head(letters, 3); tail(LETTERS, 3)   # built-in constants
month.name[1:2]; pi
