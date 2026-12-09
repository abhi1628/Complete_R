"""06 Matrices and arrays: Python companion using NumPy."""
import numpy as np
import pandas as pd

# ---- 1. Creating ----
m = np.arange(1, 7).reshape(2, 3, order="F")   # R fills by column (Fortran order)
m_row = np.arange(1, 7).reshape(2, 3)          # NumPy default is by row
print(m, m_row, m.shape, sep="\n")
a, b = np.array([1, 2, 3]), np.array([4, 5, 6])
print(np.vstack([a, b]))          # R: rbind
print(np.column_stack([a, b]))    # R: cbind
print(np.eye(3), np.zeros((2, 3)), sep="\n")

# ---- 2. Names: NumPy has none, use a DataFrame ----
scores = pd.DataFrame({"Maths": [90, 85, 70], "Science": [88, 95, 60]},
                      index=["Asha", "Ravi", "Meera"])
print(scores)

# ---- 3. Indexing ----
print(scores.iloc[0, 1], scores.loc["Ravi"].tolist(), scores["Maths"].tolist())
print(scores[scores["Maths"] > 80])
scores.loc["Ravi", "Maths"] = 75

# ---- 4. Linear algebra ----
A = np.array([[2, 1], [1, 3]], dtype=float)
B = np.array([[1, 3], [2, 4]], dtype=float)
print(A + B, A * B, A @ B, A.T, sep="\n")
print(np.linalg.det(A))
print(np.linalg.inv(A))
print(np.linalg.solve(A, [1, 2]))
print(np.linalg.eigvals(A))

# ---- 5. Summaries: axis=1 is rows, axis=0 is columns ----
s = scores.to_numpy()
print(s.sum(axis=1), s.mean(axis=0))   # R: rowSums, colMeans
print(s.max(axis=1))                   # R: apply(m, 1, max)
print(s - s.mean(axis=0))              # R: sweep(); broadcasting does it
print((s - s.mean(axis=0)) / s.std(axis=0, ddof=1))   # R: scale()

# ---- 6. Arrays (n-dimensional) ----
arr = np.arange(1, 25).reshape(2, 3, 4, order="F")    # same layout as R array(1:24, c(2,3,4))
print(arr[:, :, 0])
print(arr[1, 2, 3])                     # R: arr[2, 3, 4] -> 24
print(arr.sum(axis=(0, 1)))             # R: apply(arr, 3, sum)
colours = np.resize(np.array(["red", "green", "blue"]), 18).reshape(3, 3, 2, order="F")
print(colours[:, :, 1])
