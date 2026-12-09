# 02 Vectors and Data Types

The atomic vector is R's fundamental data structure. Almost everything else (matrices, factors, data frame columns) is built on top of it.

## Files

| File | What it is |
|------|------------|
| `02_vectors.R` | Creating, indexing, modifying and summarising vectors |
| `02_vectors.py` | The same in Python with lists and NumPy |

## Theory

### Atomic vectors

An atomic vector is an ordered collection of elements **of one type**. Create one with `c()`, a sequence operator (`:`, `seq()`, `seq_len()`, `seq_along()`) or a constructor (`numeric(n)`, `character(n)`, `logical(n)`). There are no scalars in R: a single number is a vector of length 1.

### Coercion

When you combine different types, R silently coerces everything to the most flexible type in the order

```
logical  ->  integer  ->  double  ->  character
```

So `c(1, "a")` is a character vector, and `TRUE` becomes `1` in arithmetic. This is why `sum(x > 5)` counts matches and `mean(x > 5)` gives a proportion.

### Indexing rules

R has six ways to index a vector:

| Index | Example | Result |
|-------|---------|--------|
| positive integers | `v[c(1, 3)]` | those positions |
| negative integers | `v[-1]` | everything except those positions |
| logical | `v[v > 25]` | where `TRUE` (recycled if shorter) |
| character | `v["bob"]` | by name |
| nothing | `v[]` | the whole vector |
| zero | `v[0]` | empty vector |

Python uses 0-based indexing and negative numbers count from the end, so **`v[-1]` means opposite things** in the two languages.

### Vectorisation and recycling

Arithmetic and comparison operators work element-wise. If lengths differ, the shorter vector is *recycled* (repeated) to match the longer one; R warns only if the longer length is not a multiple of the shorter one. NumPy's broadcasting is similar for scalars but raises an error for incompatible lengths, which is safer.

### Missing values

`NA` propagates: `mean(c(1, NA))` is `NA`. Most summary functions accept `na.rm = TRUE`. Test with `is.na()`, never with `x == NA` (which is always `NA`).

## R vs Python side by side

| Task | R | Python / NumPy |
|------|---|----------------|
| Create | `c(1, 2, 3)` | `np.array([1, 2, 3])` |
| Range | `1:10` | `range(1, 11)` |
| Step | `seq(1, 10, by = 2)` | `np.arange(1, 11, 2)` |
| N points | `seq(0, 1, length.out = 5)` | `np.linspace(0, 1, 5)` |
| Repeat | `rep(x, times = 3)`, `rep(x, each = 2)` | `x * 3`, `np.repeat(x, 2)` |
| First / last | `v[1]`, `v[length(v)]` | `v[0]`, `v[-1]` |
| Drop first | `v[-1]` | `v[1:]` |
| Filter | `v[v > 25]` | `v[v > 25]` |
| Positions | `which(v > 25)` | `np.where(v > 25)[0]` |
| Length | `length(v)` | `len(v)` |
| Named vector | `c(a = 1, b = 2)` | `{"a": 1, "b": 2}` or `pd.Series` |
| Sample sd | `sd(x)` | `np.std(x, ddof=1)` |
| Ignore NA | `mean(x, na.rm = TRUE)` | `np.nanmean(x)` |
| Order | `order(x)` | `np.argsort(x)` |
| Frequency | `table(x)` | `collections.Counter(x)` |
| Membership | `3 %in% x` | `3 in x` |
| Conditional | `ifelse(x > 2, "a", "b")` | `np.where(x > 2, "a", "b")` |

## Common pitfalls

- `1:length(x)` gives `c(1, 0)` when `x` is empty. Use `seq_along(x)` or `seq_len(n)`.
- `np.std()` defaults to the population standard deviation (`ddof=0`) while R's `sd()` is the sample standard deviation.
- `x == NA` is always `NA`; use `is.na(x)`.

## Exercises

1. Create a vector of the squares of 1 to 10 and keep only those divisible by 4.
2. Given `temps <- c(mon = 22, tue = 25, wed = 19)`, print the name of the hottest day.
3. Replace every `NA` in `c(3, NA, 7, NA)` with the mean of the other values.
