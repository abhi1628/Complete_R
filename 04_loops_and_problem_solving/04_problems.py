"""04 Loops and problem solving: Python companion to 04_problems.R."""
import math
import re

import numpy as np

# ---- 1. Sum ----
numbers = [1, 2, 3, 4, 5]
total = 0
for num in numbers:
    total += num
print("Loop sum:", total, "Built-in sum:", sum(numbers))

# ---- 2. Factorial ----
def factorial_while(n):
    result, i = 1, 1
    while i <= n:
        result *= i
        i += 1
    return result


def factorial_rec(n):
    return 1 if n <= 1 else n * factorial_rec(n - 1)


print("5! =", factorial_while(5), factorial_rec(5), math.factorial(5), math.prod(range(1, 6)))

# ---- 3. Fibonacci ----
def fibonacci(n_terms):
    fib = [0, 1][:n_terms]
    while len(fib) < n_terms:
        fib.append(fib[-1] + fib[-2])
    return fib


print(fibonacci(10), fibonacci(1))

# ---- 4. Multiplication table ----
number = 5
for i in range(1, 11):
    print(f"{number} x {i:2d} = {number * i:2d}")
print(np.outer(range(1, 10), range(1, 10)))

# ---- 5. Countdown ----
print(*range(5, 0, -1), "liftoff")

# ---- 6. Primes ----
def is_prime(num):
    if num < 2:
        return False
    return all(num % i for i in range(2, math.isqrt(num) + 1))


def sieve(n):
    is_p = np.ones(n + 1, dtype=bool)
    is_p[:2] = False
    for i in range(2, math.isqrt(n) + 1):
        if is_p[i]:
            is_p[i * i :: i] = False
    return np.flatnonzero(is_p).tolist()


print([n for n in range(1, 51) if is_prime(n)])
print(sieve(50) == [n for n in range(1, 51) if is_prime(n)])

# ---- 7. Digits ----
def digits_of(num):
    return [int(ch) for ch in str(abs(num))]


print(digits_of(12345), list(map(int, "12345")))

# ---- 8-9. Armstrong numbers, sum of digits ----
def is_armstrong(num):
    d = digits_of(num)
    return sum(x ** len(d) for x in d) == num


print([n for n in range(1, 1001) if is_armstrong(n)])
print("Sum of digits of 12345:", sum(digits_of(12345)))

# ---- 10. More classics ----
def is_palindrome(s):
    s = re.sub(r"[^0-9a-z]", "", s.lower())
    return s == s[::-1]


print(is_palindrome("A man, a plan, a canal: Panama"))
print("gcd(48, 18) =", math.gcd(48, 18), " lcm(4, 6) =", math.lcm(4, 6))
print(["FizzBuzz" if i % 15 == 0 else "Fizz" if i % 3 == 0 else "Buzz" if i % 5 == 0 else str(i)
       for i in range(1, 16)])
print(bin(10)[2:], int("1010", 2))
years = np.array([1900, 2000, 2024, 2026])
print(((years % 4 == 0) & (years % 100 != 0)) | (years % 400 == 0))


def bubble_sort(v):
    v = list(v)
    for i in range(len(v) - 1):
        for j in range(len(v) - 1 - i):
            if v[j] > v[j + 1]:
                v[j], v[j + 1] = v[j + 1], v[j]
    return v


print(bubble_sort([64, 34, 25, 12, 22, 11, 90]))


def binary_search(v, target):
    lo, hi = 0, len(v) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if v[mid] == target:
            return mid
        if v[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1


print(binary_search([1, 3, 5, 7, 9, 11], 7), "(0-based; R prints 4)")
print(sum(ch in "aeiou" for ch in "Programming in R".lower()))
