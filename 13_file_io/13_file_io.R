# 13 File input and output
# Run: Rscript 13_file_io/13_file_io.R
# Everything is written to a temporary folder so the repo stays clean.

work <- file.path(tempdir(), "r_file_io")
dir.create(work, showWarnings = FALSE)
path <- function(...) file.path(work, ...)

# ---- 1. Plain text ----
writeLines(c("first line", "second line", "third line"), path("notes.txt"))
lines <- readLines(path("notes.txt"))
print(lines); print(length(lines))
cat("appended line\n", file = path("notes.txt"), append = TRUE)
print(readLines(path("notes.txt"), n = 2))
print(readChar(path("notes.txt"), nchars = 10))

# Reading line by line with a connection (useful for huge files)
con <- file(path("notes.txt"), open = "r")
while (length(line <- readLines(con, n = 1)) > 0) cat("->", line, "\n")
close(con)

# ---- 2. CSV with base R ----
write.csv(mtcars[1:5, 1:4], path("cars.csv"))            # row names become a column
cars <- read.csv(path("cars.csv"), row.names = 1)
print(cars)
write.csv(iris, path("iris.csv"), row.names = FALSE)
iris2 <- read.csv(path("iris.csv"), stringsAsFactors = TRUE)
str(iris2)
write.table(head(iris), path("iris.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
print(read.delim(path("iris.tsv"), nrows = 2))

# Reading from a string, handy for tests and examples
txt <- "id,name,score\n1,Asha,91\n2,Ravi,NA\n3,Meera,85"
print(read.csv(text = txt, na.strings = c("", "NA")))

# ---- 3. readr: faster, tibble output, reports column types ----
library(readr)
write_csv(iris, path("iris_readr.csv"))
ir <- read_csv(path("iris_readr.csv"), show_col_types = FALSE)
print(ir, n = 3)
ir2 <- read_csv(path("iris_readr.csv"),
                col_types = cols(Species = col_factor(), .default = col_double()))
print(spec(ir2))
print(read_csv(I(txt), show_col_types = FALSE))   # I() marks literal data
print(problems(read_csv(I("x\n1\n2\nthree"), col_types = "i")))

# ---- 4. data.table::fread / fwrite: the fastest CSV in R ----
library(data.table)
fwrite(iris, path("iris_dt.csv"))
dt <- fread(path("iris_dt.csv"))
print(dt[1:3])

# ---- 5. R's own formats ----
saveRDS(mtcars, path("mtcars.rds"))           # one object, restore with any name
m2 <- readRDS(path("mtcars.rds"))
print(identical(m2, mtcars))
a <- 1:3; b <- "hello"
save(a, b, file = path("objects.RData"))      # several objects, restored by name
rm(a, b)
load(path("objects.RData"))
print(c(exists("a"), exists("b")))
dput(head(cars, 2))                           # R code that recreates an object

# ---- 6. JSON ----
library(jsonlite)
people <- data.frame(name = c("Asha", "Ravi"), age = c(28, 34))
json <- toJSON(people, pretty = TRUE)
print(json)
write(json, path("people.json"))
print(fromJSON(path("people.json")))
nested <- fromJSON('{"user": {"id": 7, "tags": ["r", "python"]}, "active": true}')
str(nested)
print(toJSON(list(a = 1, b = list(c = "x")), auto_unbox = TRUE))

# ---- 7. Files and folders ----
print(list.files(work))
print(list.files(work, pattern = "\\.csv$", full.names = FALSE))
print(file.exists(path("notes.txt")))
print(file.info(path("notes.txt"))$size)
print(basename(path("cars.csv"))); print(tools::file_ext("cars.csv"))
print(tools::file_path_sans_ext("cars.csv"))
file.copy(path("notes.txt"), path("notes_copy.txt"))
file.rename(path("notes_copy.txt"), path("notes_moved.txt"))
file.remove(path("notes_moved.txt"))
print(normalizePath(work) == normalizePath(work))
# getwd() / setwd() exist but scripts should use relative paths or here::here()

# ---- 8. Reading many files at once ----
for (sp in unique(iris$Species)) {
  write.csv(iris[iris$Species == sp, ], path(paste0("part_", sp, ".csv")), row.names = FALSE)
}
parts <- list.files(work, pattern = "^part_", full.names = TRUE)
combined <- do.call(rbind, lapply(parts, read.csv))
print(table(combined$Species))

# ---- 9. Other formats (packages listed for reference) ----
# Excel: readxl::read_excel(), writexl::write_xlsx(), openxlsx
# SPSS/Stata/SAS: haven::read_sav(), read_dta(), read_sas()
# Parquet/Feather: arrow::read_parquet(), write_parquet()
# Databases: DBI::dbConnect(RSQLite::SQLite(), "file.db"), dbGetQuery()
# Web: readLines(url), httr2::request() |> req_perform()

unlink(work, recursive = TRUE)
