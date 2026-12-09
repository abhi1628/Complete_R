# 08 Factors: categorical data
# Run: Rscript 08_factors/08_factors.R

# ---- 1. Creating factors ----
sizes <- c("small", "large", "medium", "small", "large", "small")
f <- factor(sizes)
print(f)
print(levels(f))        # alphabetical by default
print(as.integer(f))    # stored as integer codes
print(nlevels(f)); print(table(f))

# ---- 2. Setting level order and ordered factors ----
f2 <- factor(sizes, levels = c("small", "medium", "large"))
print(levels(f2)); print(table(f2))
f3 <- factor(sizes, levels = c("small", "medium", "large"), ordered = TRUE)
print(f3)
print(f3 > "small")     # comparisons only work for ordered factors
print(max(f3))

# ---- 3. Labels ----
gender_codes <- c(1, 2, 2, 1, 1)
gender <- factor(gender_codes, levels = c(1, 2), labels = c("Male", "Female"))
print(gender)

# ---- 4. Changing levels ----
levels(f2)[levels(f2) == "medium"] <- "mid"      # rename
print(f2)
f4 <- factor(c("a", "b", "c", "a"))
f4 <- f4[f4 != "c"]
print(levels(f4))       # "c" is still a level
print(droplevels(f4))   # remove unused levels
print(relevel(factor(c("ctrl", "trt", "ctrl")), ref = "trt"))   # change reference level
print(factor(sizes, levels = rev(levels(f))))   # reverse the level order

# ---- 5. Pitfall: converting numeric factors ----
years <- factor(c("2019", "2021", "2020"))
print(as.numeric(years))                    # WRONG: gives the codes 1 3 2
print(as.numeric(as.character(years)))      # right: 2019 2021 2020
print(as.numeric(levels(years))[years])     # right and faster

# ---- 6. cut(): numbers to categories ----
ages <- c(5, 17, 25, 42, 67, 80)
groups <- cut(ages, breaks = c(0, 12, 19, 64, Inf),
              labels = c("child", "teen", "adult", "senior"))
print(data.frame(ages, groups))
print(table(groups))

# ---- 7. Factors in analysis ----
print(tapply(c(10, 20, 30, 40, 50, 60), f, mean))   # mean by group
data(mtcars)
mtcars$cyl_f <- factor(mtcars$cyl)
print(aggregate(mpg ~ cyl_f, data = mtcars, FUN = mean))
print(summary(mtcars$cyl_f))
# In models, a factor becomes dummy variables automatically (topic 20)
print(head(model.matrix(~ cyl_f, data = mtcars), 3))

# ---- 8. interaction() and forcats-style helpers in base R ----
print(interaction(c("a", "b"), c("x", "y")))
print(factor(c("b", "a", "c", "a", "a"), levels = names(sort(table(c("b", "a", "c", "a", "a")), decreasing = TRUE))))
