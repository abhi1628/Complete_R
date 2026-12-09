# 05 Functions and Scoping

Functions are the main unit of code reuse in R, and R is at heart a functional language. This topic covers writing functions, argument handling, lazy evaluation, lexical scoping and closures.

## Files

| File | What it is |
|------|------------|
| `05_functions.R` | Defining functions, arguments, `...`, lazy evaluation, scoping, closures, recursion, memoisation |
| `05_functions.py` | Python version, including the differences (eager evaluation, mutable defaults, `nonlocal`) |

## Theory

### Anatomy of a function

```r
name <- function(arg1, arg2 = default) {
  body
}
```

Every function has three parts: `formals()` (the arguments), `body()` (the code) and `environment()` (where it was defined). Functions are ordinary objects: you can store them in lists, pass them as arguments and return them from other functions.

The value of the **last evaluated expression** is returned. `return()` is only needed for an early exit. To return several values, return a list.

### Arguments

- Arguments are matched first by exact name, then by partial name, then by position. Avoid relying on partial matching.
- Defaults can refer to other arguments (`y = x * 2`) because they are evaluated inside the function.
- `missing(arg)` tells you whether the caller supplied an argument.
- `...` (dot-dot-dot) collects any number of extra arguments. Capture them with `list(...)` or pass them straight on to another function. This is how `paste()`, `sum()` and `plot()` accept anything.

### Lazy evaluation

R evaluates arguments only when they are first used ("promises"). An unused argument with an error in it never raises. Python evaluates every argument before the call. Python also evaluates default values **once** when the function is defined, which is the reason for the mutable-default bug shown in the Python file; R evaluates defaults on every call, so it has no such trap.

### Lexical scoping

When R looks up a name it searches the current function environment, then the environment where the function was **defined**, then its parent, up to the global environment and loaded packages. Assigning with `<-` inside a function always creates a local variable. `<<-` modifies a variable in an enclosing environment; use it for closures, not for changing globals.

| Concept | R | Python |
|---------|---|--------|
| Local assignment | `x <- 1` | `x = 1` |
| Modify enclosing | `x <<- x + 1` | `nonlocal x` |
| Modify global | `x <<- x + 1` or `assign("x", ..., envir = globalenv())` | `global x` |

### Closures and function factories

A function created inside another function keeps access to the outer function's variables. `make_counter()` uses this to keep private state. In a function factory, call `force()` on arguments so that they are evaluated when the factory runs, not later.

### Pure functions

R functions cannot modify their arguments in place (copy-on-modify). That makes most R functions "pure": same inputs give the same output, which makes them easy to test and parallelise.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Define | `f <- function(x) x^2` | `def f(x): return x ** 2` |
| Lambda | `\(x) x^2` or `function(x) x^2` | `lambda x: x ** 2` |
| Default argument | `function(x, n = 2)` | `def f(x, n=2):` |
| Variable arguments | `...`, `list(...)` | `*args`, `**kwargs` |
| Was argument given? | `missing(x)` | default of `None` and check |
| Call with list of args | `do.call(f, args)` | `f(*args, **kwargs)` |
| Signature | `args(f)`, `formals(f)` | `inspect.signature(f)` |
| Assert inputs | `stopifnot(is.numeric(x))` | `assert`, `isinstance`, raise |
| Reduce | `Reduce(f, x)` | `functools.reduce(f, x)` |
| Memoise | manual cache, `memoise` package | `@functools.cache` |
| Docs | roxygen `#'` comments | docstring |

## Exercises

1. Write `describe(x, ...)` that returns min, max and mean and passes `...` to `mean()`.
2. Write a function factory `make_multiplier(n)` and create `double` and `triple`.
3. Write a recursive `power_set(x)` that returns all subsets of a vector as a list.
