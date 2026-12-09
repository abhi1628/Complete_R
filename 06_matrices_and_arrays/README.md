# 06 Matrices and Arrays

A matrix is a vector with two dimensions; an array is a vector with any number of dimensions. Both hold a single type.

## Files

| File | What it is |
|------|------------|
| `06_matrices.R` | Creating, naming, indexing, linear algebra, `apply()`, 3-D arrays |
| `06_matrices.py` | NumPy and pandas versions |

## Theory

### A matrix is a vector with a `dim` attribute

`matrix(1:6, nrow = 2)` is the vector `1:6` plus `dim = c(2, 3)`. R stores matrices in **column-major** order, so it fills column by column unless you pass `byrow = TRUE`. NumPy uses row-major order by default; pass `order="F"` (Fortran) to get R's layout.

### Indexing

`m[i, j]` selects rows `i` and columns `j`; leave one blank to take everything. Selecting a single row or column **drops** the result to a vector; add `drop = FALSE` to keep a matrix. Rows and columns can have names (`dimnames`), and you can index by name.

### Element-wise vs matrix operations

`*` multiplies element by element; `%*%` is the matrix product. Other linear-algebra functions: `t()` transpose, `solve()` inverse or linear system, `det()`, `eigen()`, `svd()`, `qr()`, `chol()`, `crossprod()`.

### apply() and margins

`apply(X, MARGIN, FUN)` runs `FUN` over rows (`MARGIN = 1`) or columns (`MARGIN = 2`). For sums and means use the faster `rowSums()`, `colSums()`, `rowMeans()`, `colMeans()`. `sweep()` subtracts (or applies any operator to) a summary statistic from each row or column; `scale()` standardises columns.

In NumPy the same idea is the `axis` argument, but the numbering is reversed in meaning: `axis=0` collapses rows (gives one value per column, R's margin 2) and `axis=1` gives one value per row (R's margin 1).

### Arrays

`array(data, dim = c(2, 3, 4))` makes a 2 x 3 x 4 block. Index with `arr[i, j, k]`. Data that does not fill the array is recycled, as in the Day 1 colours example.

## R vs Python side by side

| Task | R | NumPy |
|------|---|-------|
| Create | `matrix(1:6, nrow = 2)` | `np.arange(1, 7).reshape(2, 3, order="F")` |
| Shape | `dim(m)` | `m.shape` |
| Stack rows / cols | `rbind`, `cbind` | `np.vstack`, `np.column_stack` |
| Identity | `diag(3)` | `np.eye(3)` |
| Element | `m[1, 2]` | `m[0, 1]` |
| Row / column | `m[1, ]`, `m[, 2]` | `m[0, :]`, `m[:, 1]` |
| Matrix product | `A %*% B` | `A @ B` |
| Transpose | `t(A)` | `A.T` |
| Inverse | `solve(A)` | `np.linalg.inv(A)` |
| Solve Ax = b | `solve(A, b)` | `np.linalg.solve(A, b)` |
| Row sums | `rowSums(m)` | `m.sum(axis=1)` |
| Column means | `colMeans(m)` | `m.mean(axis=0)` |
| Apply over rows | `apply(m, 1, f)` | `np.apply_along_axis(f, 1, m)` |
| Standardise | `scale(m)` | `(m - m.mean(0)) / m.std(0, ddof=1)` |

## Exercises

1. Build a 5 x 5 matrix of random integers 1 to 9 and find the row with the largest sum.
2. Solve the system `2x + y = 5`, `x + 3y = 10` with `solve()`.
3. Create a 3-D array of monthly sales (3 stores x 4 products x 12 months) and compute total sales per store.
