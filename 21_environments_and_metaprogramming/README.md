# 21 Environments and Metaprogramming

The machinery underneath R: environments explain how scoping, closures and packages work, and metaprogramming explains how `dplyr::filter(mpg > 30)` or `lm(y ~ x)` can use column names without quotes.

## Files

| File | What it is |
|------|------------|
| `21_metaprogramming.R` | Environments, search path, reference semantics, caching, `quote`/`eval`/`parse`/`deparse`, `substitute`, non-standard evaluation, building functions, rlang `enquo`/`!!`/`sym` |
| `21_metaprogramming.py` | Namespaces, `inspect`, the `ast` module, `eval`/`compile`, pandas `query` |

## Theory

### Environments

An environment is a set of name-value bindings plus a pointer to a **parent** environment. Name lookup walks up the chain of parents. Important environments:

- `globalenv()`: your workspace.
- `baseenv()`: base R functions.
- package environments on the `search()` path, attached by `library()`.
- `emptyenv()`: the end of the chain.
- one new **execution environment** each time a function runs; its parent is the function's **enclosing** environment (where it was defined). That is lexical scoping (topic 05).

Unlike almost every other R object, environments are **not copied on modify**. Passing one to a function and changing it changes the original. This is how Reference Classes, R6 objects and caches work, and is the closest R gets to Python's ordinary mutable objects.

### Code is data

R can capture code before it runs:

| Function | Does |
|----------|------|
| `quote(expr)` | capture an expression as a call object |
| `substitute(arg)` | capture the expression a caller passed for `arg` |
| `eval(expr, envir)` | run a captured expression in a chosen environment or data frame |
| `parse(text = )` | turn a string into expressions |
| `deparse(expr)` | turn an expression back into a string |
| `call()`, `as.call()`, `as.name()` | build code from parts |
| `body()`, `formals()` | read or change a function's code and arguments |

A call is a tree: `x * 2 + y` is `` `+`(`*`(x, 2), y) ``, and you can index and replace its parts like a list.

### Non-standard evaluation (NSE)

Functions such as `subset()`, `with()`, `transform()`, `library()`, `lm()` and every dplyr verb capture their arguments and evaluate them **inside a data frame** first, falling back to the caller's variables. This is what lets you write `mpg > 30` instead of `df$mpg > 30`, and what makes `plot(x)` label the axis "x".

The tidyverse formalises NSE as **tidy evaluation** (the rlang package):

- `enquo(arg)` captures an argument together with its environment (a *quosure*).
- `!!` (bang-bang) injects a value or expression; `!!!` splices a list.
- `{{ arg }}` is the shortcut for `!!enquo(arg)` (topic 16).
- `.data[["col"]]` and `sym("col")` turn strings into column references.

### Cautions

Metaprogramming is powerful for building small languages (formulas, ggplot's `aes()`, dplyr verbs) but makes everyday code harder to read and debug. Never run `eval(parse(text = user_input))` on untrusted input; it is the R version of Python's `eval()` on user input.

### Python comparison

Python evaluates every argument before a function runs, so it has no `substitute()` and no NSE. It offers metaprogramming at other levels: the `ast` module (parse, transform, unparse code), `inspect` (signatures, call stack), decorators and metaclasses. pandas uses strings (`df.query("mpg > 30")`, `df.eval()`) where R uses unevaluated code.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| New namespace | `new.env()` | `types.SimpleNamespace()`, `dict` |
| Get / set by name | `get("x", envir = e)`, `assign()` | `getattr()`, `setattr()`, `globals()[name]` |
| List names | `ls(e)` | `vars(ns)`, `dir()` |
| Current frame | `environment()` | `locals()` |
| Call stack | `sys.call()`, `sys.function()` | `inspect.stack()` |
| Capture code | `quote(x + 1)` | `ast.parse("x + 1")` |
| Run code | `eval(expr, list(x = 1))` | `eval(code, {"x": 1})` |
| Code to text | `deparse(expr)` | `ast.unparse(tree)` |
| Text to code | `parse(text = s)` | `ast.parse(s)`, `compile()` |
| Argument expression | `substitute(arg)` | not possible; use `f"{x=}"` for labels |
| Evaluate in data | `with(df, expr)`, `eval(e, df)` | `df.eval("expr")`, `df.query("expr")` |
| Inject a value | `!!x` | `@x` in `df.query()` |

## Exercises

1. Write `my_with(df, expr)` that evaluates `expr` inside `df`, using `substitute()` and `eval()`.
2. Write a function that takes an expression like `quote(a + b * c)` and returns all the variable names in it (`all.vars()` does this; try writing it recursively).
3. Write `count_by(df, col)` using `{{ }}` that returns the counts of each value of `col`.
