# 07 Lists

A list is R's general-purpose container: an ordered collection whose elements can be of any type and length, including other lists and functions. Data frames, model objects and JSON data are all lists underneath.

## Files

| File | What it is |
|------|------------|
| `07_lists.R` | Creating, indexing (`[`, `[[`, `$`), modifying, iterating, flattening, converting to data frames |
| `07_lists.py` | Python version with `list` and `dict` |

## Theory

### Vectors vs lists

| | Atomic vector | List |
|--|---------------|------|
| Element types | one | any |
| Created with | `c()` | `list()` |
| Can nest | no | yes |
| Test | `is.atomic()` | `is.list()` |

### The three subsetting operators

- `x[i]` always returns a **list** (a sub-list), even for one element.
- `x[[i]]` returns the **element itself**. It takes one position or name.
- `x$name` is shorthand for `x[["name"]]`, with partial matching. It does not work with a variable holding the name; use `x[[var]]`.

A good mental model (from Hadley Wickham's *Advanced R*): if `x` is a train, `x[1]` is a train with one carriage and `x[[1]]` is the contents of that carriage.

### Modifying

Assign to a new name to add (`x$new <- value`), assign `NULL` to remove (`x$old <- NULL`). To store an actual `NULL` value, use `x["key"] <- list(NULL)`. Lists are copied on modify, so a function that changes a list returns a new list and the caller's copy is untouched. Python dicts and lists are mutable and shared by reference, which is a frequent source of surprises when moving between the two languages.

### Working with lists

- `lapply()` maps a function over a list and returns a list; `sapply()` simplifies the result; `vapply()` simplifies with a declared output type (safest).
- `unlist()` flattens a list to a vector (coercing types); `rapply()` applies recursively.
- `do.call(rbind, list_of_dfs)` combines many data frames; `Map()` iterates over several lists in parallel; `Filter()` keeps matching elements; `split()` breaks a vector into groups.
- `modifyList()` merges two named lists.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Unnamed list | `list(1, "a")` | `[1, "a"]` |
| Named list | `list(a = 1, b = 2)` | `{"a": 1, "b": 2}` |
| Element | `x[["a"]]`, `x$a` | `x["a"]` |
| Sub-list | `x[c("a", "b")]` | `{k: x[k] for k in ("a", "b")}` |
| Missing key | `NULL` | `KeyError`, or `x.get("a")` |
| Add | `x$c <- 3` | `x["c"] = 3` |
| Remove | `x$c <- NULL` | `del x["c"]` |
| Names / keys | `names(x)` | `list(x)` / `x.keys()` |
| Map | `lapply(x, f)` | `[f(v) for v in x]`, `map(f, x)` |
| Flatten | `unlist(x)` | write a generator, or `itertools.chain` for one level |
| Merge | `modifyList(a, b)` | `a \| b` |
| Records to table | `do.call(rbind, lapply(recs, as.data.frame))` | `pd.DataFrame(recs)` |

## Exercises

1. Create a list describing a book (title, authors as a vector, year, ratings as a vector) and print the average rating.
2. Given a list of 5 student records, use `Filter()` to keep students with score above 75 and `sapply()` to extract their names.
3. Write a recursive function that returns the depth of a nested list.
