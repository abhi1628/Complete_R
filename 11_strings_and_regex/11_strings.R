# 11 Strings and regular expressions (base R and stringr)
# Run: Rscript 11_strings_and_regex/11_strings.R

s <- "R is a Language for Statistical Computing"

# ---- 1. Basics ----
print(nchar(s))
print(toupper(s)); print(tolower(s)); print(casefold(s, upper = TRUE))
print(substr(s, 1, 6))
substr(s, 1, 1) <- "r"; print(s)
print(strsplit(s, " ")[[1]])
print(paste("a", "b", sep = "-")); print(paste(c("x", "y"), collapse = "+"))
print(trimws("   padded   ")); print(sprintf("%05.1f|%-6s|%3d", 3.14159, "left", 7L))
print(formatC(c(1, 10, 100), width = 5, flag = "0"))
print(rev(strsplit("hello", NULL)[[1]]))
print(startsWith(s, "r is")); print(endsWith(s, "Computing"))
print(sprintf("Name: %s, Score: %d", c("Asha", "Ravi"), c(91L, 78L)))   # vectorised
print(strtoi("ff", 16L)); print(chartr("abc", "xyz", "aabbcc"))
print(toupper(letters[1:5])); print(utf8ToInt("A")); print(intToUtf8(c(72, 105)))

# ---- 2. Finding and replacing (base R regex) ----
emails <- c("asha@example.com", "ravi.kumar@mail.org", "not-an-email", "meera@site.in")
pattern <- "^[[:alnum:]._-]+@[[:alnum:].-]+\\.[a-z]{2,}$"
print(grepl(pattern, emails))              # TRUE/FALSE
print(grep(pattern, emails, value = TRUE)) # matching values
print(sub("@.*", "", emails))              # replace first match
print(gsub("[aeiou]", "_", "regular expression"))  # replace all
print(regmatches(emails, regexpr("@[^.]+", emails)))
print(gsub("(\\w+)@(\\w+)", "\\2 at \\1", "user@host"))   # backreferences
print(gsub(".", "-", "a.b.c", fixed = TRUE))   # fixed = TRUE: no regex
print(gsub("(?<=\\d)(?=(\\d{3})+$)", ",", "1234567", perl = TRUE))   # lookarounds need perl = TRUE

# Extract all numbers from text
text <- "Order 66 shipped 3 items costing 1250.50 rupees"
print(as.numeric(regmatches(text, gregexpr("[0-9]+(\\.[0-9]+)?", text))[[1]]))

# ---- 3. Regex quick reference ----
# .  any char       \\d digit       \\w word char     \\s whitespace
# ^  start          $  end          [abc] one of      [^abc] none of
# *  0+   +  1+   ?  0 or 1   {n,m} between n and m   ( ) group   |  or
# POSIX classes: [[:alpha:]] [[:digit:]] [[:space:]] [[:punct:]] [[:upper:]]
# In R strings the backslash must itself be escaped: "\\d" is the regex \d.
# R 4.0+ raw strings avoid that: r"(\d+)" is the same as "\\d+"
print(grepl(r"(\d{4}-\d{2}-\d{2})", c("2026-12-09", "09/12/2026")))

# ---- 4. stringr: consistent tidyverse string functions ----
library(stringr)
fruits <- c("apple pie", "banana split", "cherry tart", "date loaf")
print(str_length(fruits))
print(str_to_title(fruits))
print(str_sub(fruits, 1, 3))
print(str_detect(fruits, "an"))
print(str_subset(fruits, "^[ab]"))
print(str_count(fruits, "a"))
print(str_replace(fruits, "a", "A")); print(str_replace_all(fruits, "a", "A"))
print(str_extract(text, "\\d+")); print(str_extract_all(text, "\\d+")[[1]])
print(str_split(fruits, " ", simplify = TRUE))
print(str_pad(c("7", "42"), width = 4, pad = "0"))
print(str_squish("  too    many   spaces  "))
print(str_trunc("A very long sentence indeed", 12))
print(str_glue("{fruits[1]} has {str_length(fruits[1])} characters"))
print(str_sort(c("b10", "b2", "a1"), numeric = TRUE))
print(str_match("Phone: +91-98765-43210", "\\+(\\d+)-(\\d+)-(\\d+)"))
cat(str_wrap("R makes text wrapping easy when printing long paragraphs to the console.", 30), "\n")

# ---- 5. Practical examples ----
# Word frequency
para <- "the cat sat on the mat and the dog sat on the log"
words <- str_split(para, "\\s+")[[1]]
print(sort(table(words), decreasing = TRUE)[1:3])

# Clean messy names
messy <- c("  john SMITH ", "MARY-jane o'neil", "ravi   kumar")
print(str_to_title(str_squish(messy)))

# Validate Indian PIN codes (6 digits, not starting with 0)
print(str_detect(c("411001", "011001", "41100"), "^[1-9][0-9]{5}$"))

# Mask all but the last 4 digits of a card number
card <- "4111 1111 1111 1234"
print(str_replace_all(card, "\\d(?=(?:\\D*\\d){4})", "*"))

# Caesar cipher
caesar <- function(x, k) chartr(paste(letters, collapse = ""),
                                paste(c(letters[-(1:k)], letters[1:k]), collapse = ""), x)
print(caesar("hello world", 3))
