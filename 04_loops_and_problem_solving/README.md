# 04 Loops and Problem Solving

Classic beginner programs (sum, factorial, Fibonacci, primes, Armstrong numbers and more). Each one is solved with an explicit loop first and then the idiomatic, vectorised R way, so you learn both how loops work and when you do not need them.

## Files

| File | What it is |
|------|------------|
| `R_from_scratch_day5.ipynb` | Original Day 5 notebook: sum, factorial, Fibonacci, tables, countdown, prime, digits, Armstrong (fixed, see `CHANGES.md`) |
| `04_problems.R` | All Day 5 problems plus palindrome, GCD/LCM, FizzBuzz, binary, leap year, bubble sort, binary search, sieve |
| `04_problems.py` | Python versions |

## Theory

### Choosing a loop

| Loop | Use when |
|------|----------|
| `for (x in v)` | you know what you are iterating over |
| `while (cond)` | you repeat until a condition changes |
| `repeat { if (...) break }` | the exit test is in the middle of the body |

### Loop vs vectorised

R's built-in functions (`sum`, `cumsum`, `prod`, `outer`, `ifelse`, `%in%`, ...) are written in C and loop internally. Code like `sum(x)` is shorter, clearer and usually 10 to 100 times faster than a hand-written loop. Loops are still the right tool when each step depends on the previous one (Fibonacci, simulations) or for side effects (printing, writing files).

When you must loop:

1. **Preallocate** the result (`numeric(n)`, `vector("list", n)`) rather than growing it with `c()`.
2. Iterate with `seq_len(n)` or `seq_along(x)` so empty inputs are safe.
3. Keep the body small; move work out of the loop if it does not change between iterations.

### Recursion

A function can call itself, as in `factorial_rec()` and `gcd()`. R has a default expression nesting limit of 5000 (`options("expressions")`), and deep recursion is slow, so prefer loops for large inputs. Python's default recursion limit is 1000.

### Algorithm notes

- **Primes:** only test divisors up to `sqrt(n)`. Handle 2 and 3 explicitly; `2:sqrt(n)` counts *down* when `sqrt(n) < 2`, which was the bug in the original notebook.
- **Sieve of Eratosthenes:** cross out multiples instead of testing each number. O(n log log n).
- **Binary search:** halve the search range each time; needs sorted input. O(log n).
- **Bubble sort:** for learning only; use `sort()` in practice (R uses radix sort for short vectors and shellsort otherwise).

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Sum | `sum(x)` | `sum(x)` |
| Factorial | `factorial(5)`, `prod(1:5)` | `math.factorial(5)`, `math.prod(range(1, 6))` |
| Digits | `as.numeric(strsplit(as.character(n), "")[[1]])` | `[int(c) for c in str(n)]` |
| Reverse string | `paste(rev(strsplit(s, "")[[1]]), collapse = "")` | `s[::-1]` |
| GCD | write it, or `numbers::GCD` | `math.gcd` |
| Binary | `strtoi("1010", base = 2)` | `int("1010", 2)`, `bin(10)` |
| Filter by predicate | `Filter(is_prime, 1:50)` | `[n for n in range(1, 51) if is_prime(n)]` |
| Swap two elements | `v[c(i, j)] <- v[c(j, i)]` | `v[i], v[j] = v[j], v[i]` |
| Integer square root | `floor(sqrt(n))` | `math.isqrt(n)` |

## Exercises

1. Print all perfect numbers below 10,000 (a number equal to the sum of its proper divisors).
2. Write `collatz(n)` that returns the Collatz sequence starting from `n`.
3. Rewrite `bubble_sort()` to stop early when a pass makes no swaps.
