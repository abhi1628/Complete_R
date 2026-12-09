"""03 Operators and control flow: Python companion to 03_control_flow.R."""
import math

import numpy as np

# ---- 1. Operators ----
print([5 + 3, 5 - 3, 5 * 3, 5 / 3, 5 ** 3, 5 % 3, 5 // 3])
print([5 > 3, 5 < 3, 5 >= 3, 5 <= 3, 5 != 3, 5 == 3])

x = np.array([True, True, False])
y = np.array([True, False, False])
print(x & y, x | y, ~x, x ^ y)      # element-wise, like R's & | ! xor

a = 5
if a > 0 and math.sqrt(a) > 2:      # R: &&
    print("both conditions TRUE")
if True or 1 / 0:                   # R: ||, short-circuits
    print("or stops early")

# ---- 2. Special operators ----
print(list(range(5, 11)))
print(5 in [1, 2, 3, 4, 5, 6])                  # R: %in%
print(np.isin(np.arange(1, 11), np.arange(5, 9)))
m = np.array([[1, 3], [2, 4]])
print(m @ m)                                     # R: %*%
print(np.outer([1, 2], [1, 2]))                  # R: %o%
# Python cannot define new operators; you overload existing ones in a class.
# There is no pipe operator; method chaining plays that role:
print(np.sqrt(np.array([1, 4, 9])).sum())

# ---- 3. if / elif / else ----
def check_sign(num):
    if num > 0:
        return "positive"
    elif num < 0:
        return "negative"
    return "zero"


for n in (-10, 0, 7):
    print(n, "is", check_sign(n))

grade = "pass" if 82 >= 50 else "fail"    # R: if (...) "pass" else "fail"
print(grade)

# ---- 4. Vectorised if ----
scores = np.array([35, 67, 89, 50])
print(np.where(scores >= 50, "pass", "fail"))
print(np.select([scores <= 49, scores <= 69], ["C", "B"], default="A"))

# ---- 5. match (Python 3.10+) is the closest thing to switch() ----
def calc(op, a, b):
    match op:
        case "add":
            return a + b
        case "sub":
            return a - b
        case "mul" | "times":
            return a * b
        case _:
            raise ValueError(f"unknown operator: {op}")


print(calc("add", 2, 3), calc("mul", 2, 3), calc("times", 4, 3))

# ---- 6. for, while, "repeat" ----
for i in range(1, 4):
    print("for iteration", i)
i = 1
while i <= 3:
    print("while iteration", i)
    i += 1
count = 0
while True:                  # R: repeat
    count += 1
    if count == 2:
        continue             # R: next
    if count > 4:
        break
    print("repeat iteration", count)

# ---- 7. Programs from Day 2 ----
def factorial_loop(n):
    fact = 1
    for i in range(1, n + 1):
        fact *= i
    return fact


num = 10
print(f"{num} is {'even' if num % 2 == 0 else 'odd'}")
print("Factorial of 10 is", factorial_loop(10), "and of 0 is", factorial_loop(0))
# input() blocks when there is no terminal; guard it like the R version
import sys  # noqa: E402

n = int(input("Enter a number: ")) if sys.stdin.isatty() else 6
print(f"Factorial of {n} is {factorial_loop(n)}")
