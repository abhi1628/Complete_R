# 07 Lists
# Run: Rscript 07_lists/07_lists.R

# ---- 1. Creating lists ----
list1 <- list(21.3, "apple", c(1, 2, 3))          # from the Day 1 notebook
print(list1)
person <- list(name = "Asha", age = 28, skills = c("R", "SQL"),
               address = list(city = "Pune", pin = 411001))
str(person)
print(length(person)); print(names(person))

# ---- 2. [ vs [[ vs $ ----
# [  returns a smaller LIST (the train carriage)
# [[ returns the ELEMENT itself (what is inside the carriage)
print(class(person["name"]))    # "list"
print(class(person[["name"]]))  # "character"
print(person$age)
print(person$address$city)
print(person[["skills"]][2])
print(person[c("name", "age")])
key <- "age"
print(person[[key]])            # use [[ with a variable, $ does not work: person$key is NULL

# ---- 3. Modifying ----
person$age <- 29
person$email <- "asha@example.com"     # add
person[["skills"]] <- c(person$skills, "Python")
person$address <- NULL                 # remove
str(person)
# Store NULL inside a list (instead of deleting) with list(NULL)
person["nickname"] <- list(NULL)
print(names(person))

# ---- 4. Iterating over lists ----
for (nm in names(person)) cat(nm, ":", format(person[[nm]]), "\n")
nums <- list(a = 1:5, b = c(10, 20), c = 100)
print(lapply(nums, sum))           # returns a list
print(sapply(nums, sum))           # simplifies to a vector
print(vapply(nums, length, integer(1)))   # type-safe

# ---- 5. Nested lists and flattening ----
nested <- list(1, list(2, list(3, 4)), 5)
print(unlist(nested))
print(rapply(nested, function(x) x * 10, how = "unlist"))
print(unlist(person[c("name", "age")]))   # named character vector

# ---- 6. Lists of records -> data frame ----
records <- list(
  list(id = 1, name = "Asha", score = 91),
  list(id = 2, name = "Ravi", score = 78),
  list(id = 3, name = "Meera", score = 85)
)
df <- do.call(rbind, lapply(records, as.data.frame))
print(df)
print(Filter(function(r) r$score > 80, records) |> length())

# ---- 7. Useful list functions ----
print(setNames(list(1, 2), c("x", "y")))
print(modifyList(list(a = 1, b = 2), list(b = 3, c = 4)))
print(stack(list(a = 1:2, b = 3)))
print(split(1:10, rep(c("odd", "even"), 5)))
print(Map(function(x, y) x + y, 1:3, 4:6))
print(is.list(df))   # a data frame is a list of columns

# ---- 8. A list can hold functions ----
ops <- list(add = `+`, mul = `*`)
print(ops$mul(6, 7))
