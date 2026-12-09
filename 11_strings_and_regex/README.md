# 11 Strings and Regular Expressions

Text cleaning is a large part of real data work. This topic covers base R string functions, regular expressions, and the **stringr** package, which wraps them in a consistent interface.

## Files

| File | What it is |
|------|------------|
| `11_strings.R` | Base string functions, `grepl`/`sub`/`gsub`/`regmatches`, raw strings, stringr, practical cleaning examples |
| `11_strings.py` | `str` methods and the `re` module |

## Theory

### Character vectors

A string in R is an element of a character vector, so every string function is vectorised: `toupper(c("a", "b"))` works on both. Strings are immutable; functions return new strings.

### Base R toolkit

| Task | Base R |
|------|--------|
| Length | `nchar()` |
| Case | `toupper()`, `tolower()` |
| Substring | `substr(x, start, stop)` |
| Split | `strsplit(x, split)` returns a **list** |
| Join | `paste(..., sep, collapse)`, `paste0()` |
| Format | `sprintf()`, `format()`, `formatC()` |
| Trim | `trimws()` |
| Detect | `grepl(pattern, x)` |
| Find | `grep(pattern, x, value = TRUE)`, `regexpr()`, `gregexpr()` |
| Replace | `sub()` (first), `gsub()` (all) |
| Extract | `regmatches(x, gregexpr(pattern, x))` |

### Regular expressions

R uses two engines: the default POSIX extended (TRE) and PCRE with `perl = TRUE` (needed for lookarounds such as `(?=...)`). stringr uses ICU, which is close to PCRE. Add `fixed = TRUE` (base) or `fixed()` (stringr) to search for a literal string.

| Pattern | Meaning |
|---------|---------|
| `.` | any character |
| `\\d`, `\\w`, `\\s` | digit, word character, whitespace |
| `^`, `$` | start, end of string |
| `[abc]`, `[^abc]` | one of, none of |
| `*`, `+`, `?`, `{n,m}` | repetition |
| `( )`, `\\1` | capture group, backreference |
| `(?=...)`, `(?<=...)` | lookahead, lookbehind |

In a normal R string the backslash is an escape character, so the regex `\d` is written `"\\d"`. R 4.0 added raw strings, `r"(\d)"`, which are the same as Python's `r"\d"`.

### stringr

All stringr functions start with `str_`, take the string as the first argument (pipe-friendly), and return consistent types. `str_detect`, `str_subset`, `str_count`, `str_extract(_all)`, `str_match`, `str_replace(_all)`, `str_split`, `str_pad`, `str_squish`, `str_trunc`, `str_glue`, `str_sort` cover almost everything.

## R vs Python side by side

| Task | R (stringr / base) | Python |
|------|--------------------|--------|
| Length | `str_length(x)` / `nchar(x)` | `len(x)` |
| Upper | `str_to_upper(x)` / `toupper(x)` | `x.upper()` |
| Title case | `str_to_title(x)` | `x.title()` |
| Substring | `str_sub(x, 1, 3)` | `x[:3]` |
| Split | `str_split(x, " ")` | `x.split(" ")` |
| Join | `paste(v, collapse = ",")` | `",".join(v)` |
| Interpolate | `str_glue("{a} is {b}")` / `sprintf` | `f"{a} is {b}"` |
| Detect | `str_detect(x, p)` / `grepl(p, x)` | `re.search(p, x) is not None` |
| Replace first / all | `str_replace` / `str_replace_all` | `re.sub(p, r, x, count=1)` / `re.sub(p, r, x)` |
| Extract all | `str_extract_all(x, p)` | `re.findall(p, x)` |
| Groups | `str_match(x, p)` | `re.match(p, x).groups()` |
| Trim | `str_trim(x)` / `trimws(x)` | `x.strip()` |
| Collapse spaces | `str_squish(x)` | `" ".join(x.split())` |
| Pad | `str_pad(x, 4, pad = "0")` | `x.zfill(4)` |
| Raw string | `r"(\d+)"` | `r"\d+"` |

## Exercises

1. Extract all hashtags from `"Learning #rstats and #python with #datascience"`.
2. Convert `"2026-12-09"` to `"09/12/2026"` with one `sub()` and backreferences.
3. Count the words in a paragraph and return the five longest unique words.
