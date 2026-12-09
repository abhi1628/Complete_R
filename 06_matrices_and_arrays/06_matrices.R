# 06 Matrices and arrays
# Run: Rscript 06_matrices_and_arrays/06_matrices.R

# ---- 1. Creating matrices ----
m <- matrix(1:6, nrow = 2)                 # filled column by column
print(m)
m_row <- matrix(1:6, nrow = 2, byrow = TRUE)
print(m_row)
print(dim(m)); print(nrow(m)); print(ncol(m))

a <- c(1, 2, 3); b <- c(4, 5, 6)
print(rbind(a, b))     # stack as rows
print(cbind(a, b))     # stack as columns
print(diag(3))         # identity matrix
print(matrix(0, 2, 3))

# ---- 2. Names ----
scores <- matrix(c(90, 85, 70, 88, 95, 60), nrow = 3,
                 dimnames = list(c("Asha", "Ravi", "Meera"), c("Maths", "Science")))
print(scores)
rownames(scores); colnames(scores)

# ---- 3. Indexing [row, col] ----
scores[1, 2]               # one cell
scores["Ravi", ]           # a whole row (returns a named vector)
scores[, "Maths"]          # a whole column
scores[, "Maths", drop = FALSE]   # keep it a 1-column matrix
scores[scores[, "Maths"] > 80, ]  # filter rows
scores[2, 1] <- 75
print(scores)

# ---- 4. Arithmetic and linear algebra ----
A <- matrix(c(2, 1, 1, 3), 2)
B <- matrix(c(1, 2, 3, 4), 2)
print(A + B)       # element-wise
print(A * B)       # element-wise product
print(A %*% B)     # matrix product
print(t(A))        # transpose
print(det(A))
print(solve(A))            # inverse
print(solve(A, c(1, 2)))   # solve A x = b
e <- eigen(A); print(e$values)
print(crossprod(A))        # t(A) %*% A, faster

# ---- 5. Row and column summaries ----
print(rowSums(scores)); print(colMeans(scores))
print(apply(scores, 1, max))      # 1 = rows
print(apply(scores, 2, range))    # 2 = columns
print(sweep(scores, 2, colMeans(scores)))   # centre each column
print(scale(scores))                         # z-scores per column

# ---- 6. Arrays: more than two dimensions ----
arr <- array(1:24, dim = c(2, 3, 4))
print(dim(arr))
print(arr[, , 1])       # first 2 x 3 slice
print(arr[2, 3, 4])
print(apply(arr, 3, sum))   # sum of each slice

# From the Day 1 notebook: a character array, with recycling
colours <- array(c("red", "green", "blue"), dim = c(3, 3, 2))
print(colours[, , 2])

# ---- 7. Matrix vs data frame ----
# A matrix holds ONE type. Mixing types turns everything into character:
print(cbind(name = c("a", "b"), age = c(30, 40)))
# Use a data frame (topic 09) for mixed column types.
