# 13 File Input and Output

Getting data in and out of R: text files, CSV, R's native formats, JSON, and working with paths and folders.

## Files

| File | What it is |
|------|------------|
| `13_file_io.R` | `readLines`, connections, `read.csv`, readr, `data.table::fread`, RDS/RData, JSON, file system functions, combining many files |
| `13_file_io.py` | `open`, pandas, pickle, json and pathlib versions |

Both scripts write only to a temporary folder and delete it at the end.

## Theory

### Choosing a reader

| Format | Base R | Faster / modern | Python |
|--------|--------|-----------------|--------|
| CSV | `read.csv()`, `write.csv()` | `readr::read_csv()`, `data.table::fread()` | `pd.read_csv()` |
| TSV / other delimiters | `read.delim()`, `read.table(sep = )` | `read_tsv()`, `read_delim()` | `pd.read_csv(sep="\t")` |
| Excel | none | `readxl::read_excel()` | `pd.read_excel()` |
| JSON | none | `jsonlite::fromJSON()` | `json`, `pd.read_json()` |
| Parquet | none | `arrow::read_parquet()` | `pd.read_parquet()` |
| R objects | `saveRDS()`, `readRDS()`, `save()`, `load()` | `qs` package | `pickle` |
| SQL | none | `DBI` + driver | `sqlite3`, SQLAlchemy |

### base vs readr vs data.table

- `read.csv()` is always available, returns a `data.frame` and keeps row names.
- `readr::read_csv()` is faster, returns a tibble, reports guessed column types, never creates row names, and lets you declare types with `col_types`. Parsing problems are collected and shown with `problems()` instead of silently becoming `NA`.
- `data.table::fread()` is the fastest option for very large files and auto-detects the separator.

### RDS vs RData

- `saveRDS(obj, "file.rds")` stores **one** object. `x <- readRDS("file.rds")` lets you choose the name. Prefer this.
- `save(a, b, file = "f.RData")` stores several objects, and `load()` puts them back under their **original names**, which can silently overwrite variables.

Both are binary and R-specific, like Python's pickle. Use CSV, JSON or Parquet to share data with other languages.

### Connections

A connection (`file()`, `url()`, `gzfile()`, `textConnection()`) is R's file handle. Open it, read in chunks with `readLines(con, n = 1000)`, and always `close()` it, ideally with `on.exit(close(con))` inside a function. Python's `with open(...)` does the closing for you.

### Paths

Use `file.path()` to build paths (it picks the right separator), `list.files(pattern = )` to find files, and `basename()`, `dirname()`, `tools::file_ext()` to take paths apart. Avoid `setwd()` in scripts; RStudio projects and the `here` package give reliable relative paths.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Read all lines | `readLines("f.txt")` | `Path("f.txt").read_text().splitlines()` |
| Write lines | `writeLines(x, "f.txt")` | `Path("f.txt").write_text("\n".join(x))` |
| Append | `cat(..., file = f, append = TRUE)` | `open(f, "a")` |
| Read CSV | `read.csv(f)` / `read_csv(f)` | `pd.read_csv(f)` |
| Write CSV | `write.csv(df, f, row.names = FALSE)` | `df.to_csv(f, index=False)` |
| CSV from string | `read.csv(text = s)` | `pd.read_csv(StringIO(s))` |
| Save object | `saveRDS(x, f)` | `pickle.dump(x, open(f, "wb"))` |
| JSON to object | `fromJSON(s)` | `json.loads(s)` |
| Object to JSON | `toJSON(x, auto_unbox = TRUE)` | `json.dumps(x)` |
| List files | `list.files(d, pattern = "\\.csv$")` | `Path(d).glob("*.csv")` |
| Exists | `file.exists(f)` | `Path(f).exists()` |
| Build path | `file.path("a", "b.csv")` | `Path("a") / "b.csv"` |
| Temp folder | `tempdir()` | `tempfile.mkdtemp()` |

## Exercises

1. Write `mtcars` to CSV with readr, read it back with `col_types` that make `cyl` an integer and `am` a logical.
2. Save three data frames into separate CSV files, then read them all back and combine them in one line.
3. Read a JSON array of orders (write a small one yourself) and compute total value per customer.
