# 10 The apply family and functional programming
# Run: Rscript 10_apply_family_and_functional_programming/10_apply_and_purrr.R

scores <- list(maths = c(90, 85, 70), science = c(88, 95, 60), art = c(75, 80, 85))

# ---- 1. lapply: list in, list out ----
print(lapply(scores, mean))

# ---- 2. sapply: simplifies to a vector or matrix when it can ----
print(sapply(scores, mean))
print(sapply(scores, range))         # each result has length 2 -> matrix
print(sapply(1:3, function(i) letters[i]))

# ---- 3. vapply: like sapply but you declare the output type (safer) ----
print(vapply(scores, mean, numeric(1)))
print(vapply(scores, function(x) c(min = min(x), max = max(x)), numeric(2)))
# vapply(scores, function(x) "a", numeric(1)) would raise a type error

# ---- 4. apply: rows or columns of a matrix ----
m <- matrix(1:6, nrow = 2)
print(apply(m, 1, sum)); print(apply(m, 2, function(col) col / sum(col)))

# ---- 5. mapply / Map: iterate over several vectors in parallel ----
print(mapply(function(x, y) x^y, 1:4, 4:1))
print(mapply(rep, times = 1:3, x = 3:1))
print(Map(function(name, s) sprintf("%s: %.1f", name, mean(s)), names(scores), scores))

# ---- 6. tapply: apply by group ----
print(tapply(mtcars$mpg, mtcars$cyl, mean))
print(tapply(mtcars$mpg, list(mtcars$cyl, mtcars$am), median))

# ---- 7. outer, Reduce, Filter, Position, Find, do.call ----
print(outer(1:3, 1:4, FUN = "+"))
print(Reduce(`*`, 1:5))                        # 120
print(Reduce(function(a, b) paste0(b, a), strsplit("stressed", "")[[1]]))   # reverse a string
print(Reduce(`+`, 1:5, accumulate = TRUE))
print(Filter(function(x) x %% 2 == 0, 1:10))
print(Find(function(x) x > 3, c(1, 5, 2, 7)))
print(Position(function(x) x > 3, c(1, 5, 2, 7)))
dfs <- list(data.frame(a = 1), data.frame(a = 2), data.frame(a = 3))
print(do.call(rbind, dfs))
print(Reduce(function(x, y) merge(x, y, by = "id"),
             list(data.frame(id = 1:3, a = 1:3), data.frame(id = 1:3, b = 4:6), data.frame(id = 2:3, c = 7:8))))

# ---- 8. purrr: consistent, type-stable mapping (tidyverse) ----
library(purrr)
print(map(scores, mean))                  # like lapply
print(map_dbl(scores, mean))              # like vapply(..., numeric(1))
print(map_chr(1:3, \(i) letters[i]))
print(map_int(scores, length))
print(map_lgl(scores, \(x) all(x > 65)))
print(map2_dbl(1:4, 4:1, \(x, y) x^y))
print(pmap_chr(list(a = c("x", "y"), b = 1:2, c = c(TRUE, FALSE)), \(a, b, c) paste(a, b, c)))
print(imap_chr(scores, \(x, name) paste(name, max(x))))
print(keep(1:10, \(x) x %% 3 == 0)); print(discard(1:10, \(x) x %% 3 == 0))
print(reduce(1:5, `+`)); print(accumulate(1:5, `+`))
print(compact(list(1, NULL, 3)))
print(list_rbind(map(1:3, \(i) data.frame(i = i, sq = i^2))))

# Mapping over data-frame groups
by_cyl <- split(mtcars, mtcars$cyl)
models <- map(by_cyl, \(d) lm(mpg ~ wt, data = d))
print(map_dbl(models, \(m) summary(m)$r.squared))

# Safe iteration: capture errors instead of stopping
safe_log <- safely(log)
results <- map(list(10, "a", 100), safe_log)
print(map(results, "result"))
print(map_chr(results, \(r) if (is.null(r$error)) "ok" else conditionMessage(r$error)))
print(map_dbl(list(1, "x", 3), possibly(\(x) x * 2, otherwise = NA_real_)))

# ---- 9. Function operators and partial application ----
add <- function(x, y) x + y
add5 <- partial(add, y = 5)
print(add5(10))
square_then_sum <- compose(sum, \(x) x^2, .dir = "backward")
print(square_then_sum(1:3))
print(negate(is.na)(c(1, NA)))

# ---- 10. Choosing the right tool ----
# loop        -> side effects, or each step depends on the previous one
# vectorised  -> arithmetic on whole vectors: always first choice
# sapply      -> quick interactive use
# vapply/map_*-> inside functions and packages, where the output type must be predictable
