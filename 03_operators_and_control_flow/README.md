# 03 Operators and Control Flow

How R makes decisions and repeats work: operators, `if`/`else`, `switch()`, and the three loop types.

## Files

| File | What it is |
|------|------------|
| `R_from_scratch_day2.ipynb` | Original Day 2 notebook: operators, even/odd, sign check, factorial (fixed, see `CHANGES.md`) |
| `03_control_flow.R` | Operators, pipes, `if`, `ifelse`, `switch`, loops |
| `03_control_flow.py` | Python version |

## Theory

### Operators

| Group | R | Notes |
|-------|---|-------|
| Arithmetic | `+ - * / ^ %% %/%` | `%%` is modulo, `%/%` integer division |
| Relational | `> < >= <= == !=` | return logical vectors |
| Logical (vectorised) | `& \| ! xor()` | compare whole vectors element by element |
| Logical (scalar) | `&& \|\|` | look at a single value, short-circuit; use inside `if` |
| Special | `: %in% %*% %o%` | sequence, membership, matrix product, outer product |
| Pipe | `\|>` (base R 4.1+), `%>%` (magrittr) | `x \|> f(y)` is `f(x, y)` |

Since R 4.3, `&&` and `||` give an **error** if either side has length greater than one, which catches a common bug.

Any function named `%something%` becomes an infix operator, so you can write your own (`%+%` in the script).

### if / else

`if (condition) { ... } else { ... }`. The condition must be a single `TRUE` or `FALSE`; `NA` gives an error. `else` must be on the same line as the closing brace of the `if` block when you are at the top level, otherwise R thinks the statement has ended. `if` is an expression, so `y <- if (x > 0) "pos" else "neg"` works.

For vectors use `ifelse(test, yes, no)` (or `dplyr::if_else()` which is type-strict, and `dplyr::case_when()` for many branches). `cut()` turns a number into categories by breakpoints.

### switch()

`switch(EXPR, name1 = value1, name2 = value2, default)` picks a branch by string. An empty value falls through to the next one. If `EXPR` is a number, it picks by position.

### Loops

- `for (item in vector)` iterates over the **values** of a vector or list.
- `while (condition)` repeats while the condition is `TRUE`.
- `repeat { ... }` loops forever until `break`.
- `next` skips to the next iteration (Python's `continue`), `break` leaves the loop.

R loops are not slow by themselves; what is slow is growing a vector inside a loop (`v <- c(v, x)`). Preallocate with `vector("numeric", n)` or prefer a vectorised function. Topic 22 measures this.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| And / or (scalar) | `&&`, `\|\|` | `and`, `or` |
| Not | `!x` | `not x` |
| Element-wise and | `x & y` | `x & y` (NumPy) |
| Membership | `x %in% y` | `x in y`, `np.isin(x, y)` |
| Matrix product | `A %*% B` | `A @ B` |
| Else if | `else if` | `elif` |
| Ternary | `if (c) a else b` | `a if c else b` |
| Vector if | `ifelse(c, a, b)` | `np.where(c, a, b)` |
| Multi-branch | `switch(op, add = ...)` | `match op: case "add": ...` |
| Skip iteration | `next` | `continue` |
| Infinite loop | `repeat { }` | `while True:` |
| Loop over indexes | `for (i in seq_along(x))` | `for i, v in enumerate(x):` |
| Read input | `readline("prompt")` | `input("prompt")` |
| Pipe | `x \|> sqrt() \|> sum()` | `np.sqrt(x).sum()` |

## Common pitfalls

- `readline()` returns a **string**, and returns `""` immediately in a non-interactive session (`Rscript`). Convert with `as.integer()` and check `interactive()`.
- `for (i in 1:n)` runs twice (1, 0) when `n` is 0. Use `seq_len(n)`.
- `if (c(TRUE, FALSE))` is an error in R 4.2 and later.

## Exercises

1. Write a function that returns `"Fizz"`, `"Buzz"`, `"FizzBuzz"` or the number for 1 to 30.
2. Rewrite it vectorised with `ifelse()` and no loop.
3. Use `switch()` to convert a day name to "weekday" or "weekend".
