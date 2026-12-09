"""02 Vectors and data types: Python companion to 02_vectors.R.

Plain Python lists are not vectorised, so most R vector code maps to NumPy arrays.
"""
from collections import Counter

import numpy as np

# ---- 1. Creating vectors ----
nums = np.array([1, 2, 3, 4, 5], dtype=float)    # R: c(1, 2, 3, 4, 5)
chars = ["a", "b", "c"]
print(nums, nums.dtype, len(nums))
print(list(range(1, 11)))                 # R: 1:10   (range end is exclusive!)
print(np.arange(1, 11, 2))                # R: seq(1, 10, by = 2)
print(np.linspace(0, 1, 5))               # R: seq(0, 1, length.out = 5)
print(list(range(1, len(chars) + 1)))     # R: seq_along(chars)
print([5] * 3)                            # R: rep(5, times = 3)
print(["x", "y"] * 2)                     # R: rep(c("x","y"), times = 2)
print(np.repeat(["x", "y"], 2))           # R: rep(c("x","y"), each = 2)
print(np.zeros(3))                        # R: numeric(3)

# ---- 2. Coercion ----
print(np.array([1, "a", True]))           # all become strings, like R
print(np.array([1, True, False]))         # True -> 1
print(sum([True, True, False]))           # 2
# lists can mix types freely; R vectors cannot (use list() in R for that)
print([1, "a", True])

# ---- 3. Indexing (0-based!) ----
v = np.array([10, 20, 30, 40, 50])
print(v[0])            # R: v[1]
print(v[-1])           # R: v[length(v)]   (negative means "from the end" in Python)
print(v[[0, 2]])       # R: v[c(1, 3)]
print(v[1:4])          # R: v[2:4]   (end exclusive)
print(np.delete(v, 0)) # R: v[-1]    (negative means "drop" in R)
print(v[v > 25])       # same idea in both
print(np.where(v > 25)[0])           # R: which(v > 25) - 1
print(v.argmax(), v.argmin())        # R: which.max(v) - 1
try:
    v[10]
except IndexError as e:              # R returns NA instead
    print("IndexError:", e)

# ---- 4. Named vectors -> dict or pandas Series ----
ages = {"alice": 30, "bob": 25, "carol": 35}
print(ages["bob"], list(ages))

# ---- 5. Modifying ----
v = v.astype(float)
v[1] = 99
v = np.append(v, 60)
v = np.insert(v, 0, 5)
print(v)

# ---- 6. Vectorised arithmetic ----
a, b = np.array([1, 2, 3]), np.array([10, 20, 30])
print(a + b, a * 2, a ** 2)
# NumPy broadcasting is stricter than R recycling: shapes must be compatible
try:
    np.array([1, 2, 3, 4]) + np.array([10, 20])
except ValueError as e:
    print("ValueError:", e)
print([1, 2] + [3, 4])    # plain lists concatenate, they do not add!

# ---- 7. Summary functions ----
x = np.array([4, 8, 15, 16, 23, 42])
print(x.sum(), x.mean(), np.median(x))
print(x.var(ddof=1), x.std(ddof=1))   # ddof=1 matches R's var()/sd()
print(x.min(), x.max(), np.prod(np.arange(1, 6)))
print(np.cumsum(x), np.diff(x))
print(np.quantile(x, [0, 0.25, 0.5, 0.75, 1]))
y = np.array([1, np.nan, 3])
print(y.mean(), np.nanmean(y))        # R: mean(y, na.rm = TRUE)

# ---- 8. Sorting, ordering, sets ----
s = np.array([3, 1, 2, 3, 5])
print(np.sort(s), np.sort(s)[::-1])
print(np.argsort(s, kind="stable"))   # R: order(s) - 1
print(np.unique(s), Counter(s.tolist()))
print(set(range(1, 4)) | set(range(2, 6)), set(range(1, 4)) & set(range(2, 6)))
print(3 in s)

# ---- 9. Handy tests ----
print((s > 4).any(), (s > 0).all())
print(np.where(s > 2, "big", "small"))   # R: ifelse()
