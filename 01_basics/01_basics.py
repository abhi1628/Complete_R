"""01 Basics: arithmetic, variables, types, printing.

Python companion to 01_basics.R. Sections use the same numbers.
Run: python 01_basics/01_basics.py
"""
import math
import sys

# ---- 1. Python as a calculator ----
print(2 + 3)
print(5 - 2)
print(3 * 4)
print(10 / 2)      # 5.0, true division like R's /
print(2 ** 3)      # R: 2^3   (in Python ^ is bitwise XOR!)
print(7 % 3)       # R: 7 %% 3
print(7 // 3)      # R: 7 %/% 3
print(math.sqrt(16))
print(abs(-4.5))
print(math.exp(1))
print(math.log(100), math.log10(100), math.log(8, 2))
print(round(3.14159, 2))
print(math.ceil(2.1), math.floor(2.9), math.trunc(-2.7))
# Note: round() in both languages uses "round half to even": round(2.5) == 2
print(round(2.5), round(0.5))

# ---- 2. Assigning variables ----
x = 5
y = 10
globals()["w"] = 20   # like assign("w", 20); avoid in real code
print([x, y, w])  # noqa: F821

# ---- 3. Basic data types ----
a = "mystring"      # str        R: character
b = 5.0             # float      R: numeric (double)
n = 5               # int        R: integer (5L)
cpx = 2 + 3j        # complex    R: 2+3i
d = True            # bool       R: TRUE
r = b"A"            # bytes      R: raw
for v in (a, b, n, cpx, d, r):
    print(f"{v!r:12} type={type(v).__name__}")

print(int("42") + 1, float("3.5"), str(99))
# Python has no automatic NA for failed conversion; it raises instead
try:
    int("yes")
except ValueError as e:
    print("ValueError:", e)

# ---- 4. Special values ----
print(None)                       # R: NULL (and often used where R uses NA)
print(float("nan"), math.inf)     # R: NaN, Inf
print(math.isnan(float("nan")))
print(sys.maxsize, sys.float_info.epsilon)
# pandas/numpy add a proper missing-value concept: np.nan, pd.NA

# ---- 5. Printing and formatting ----
name, year = "R", 1993
print("Language:", name, "first released in", year)
print(" ".join(["Hello", "World"]))              # R: paste()
print([f"file_{i}.csv" for i in range(1, 4)])    # R: paste0("file_", 1:3, ".csv")
print(f"pi to 3 dp is {math.pi:.3f}")            # R: sprintf("%.3f", pi)
print(f"{1234567.891:,.2f}")                     # R: format(big.mark = ",")
print("stderr note", file=sys.stderr)            # R: message()

# ---- 6. Workspace helpers ----
print([k for k in dir() if not k.startswith("_")][:10])   # R: ls()
print("x" in globals())                                  # R: exists("x")
del globals()["w"]                                       # R: rm(w)
print("w" in globals())
# help(len) is R's ?length
