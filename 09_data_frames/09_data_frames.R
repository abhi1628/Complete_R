# 09 Data frames (base R)
# Run: Rscript 09_data_frames/09_data_frames.R

# ---- 1. Creating a data frame (from the Day 1 notebook, fixed) ----
BMI <- data.frame(
  name   = c("Vedant", "Raj", "Jatin", "Shubhanshika"),
  gender = c("Male", "Male", "Male", "Female"),
  height = c(1.67, 1.82, 1.7, 1.5),
  weight = c(64, 80, 70, 40),
  age    = c(20, 19, 20, 20)
)
# Compute the derived column from the existing columns, vectorised
BMI$bmi <- BMI$weight / BMI$height^2
print(BMI)

# ---- 2. Inspecting ----
str(BMI)
print(dim(BMI)); print(nrow(BMI)); print(ncol(BMI)); print(names(BMI))
print(head(BMI, 2)); print(tail(BMI, 1))
print(summary(BMI))

# ---- 3. Selecting rows and columns ----
print(BMI[1, ])                   # first row
print(BMI$name)                   # one column as a vector
print(BMI[["height"]])
print(BMI[, c("name", "bmi")])    # several columns
print(BMI[BMI$bmi > 20, ])        # filter rows
print(BMI[BMI$gender == "Male" & BMI$age == 20, c("name", "weight")])
print(subset(BMI, bmi > 20, select = c(name, bmi)))   # convenient interactive form

# ---- 4. Adding, changing, removing ----
BMI$category <- cut(BMI$bmi, c(0, 18.5, 25, 30, Inf),
                    labels = c("Under", "Normal", "Over", "Obese"), right = FALSE)
BMI <- transform(BMI, height_cm = height * 100)
BMI$age <- NULL
BMI <- rbind(BMI, data.frame(name = "Asha", gender = "Female", height = 1.6, weight = 55,
                             bmi = 55 / 1.6^2, category = "Normal", height_cm = 160))
names(BMI)[names(BMI) == "bmi"] <- "bmi_value"
print(BMI)

# ---- 5. Sorting ----
print(BMI[order(BMI$bmi_value, decreasing = TRUE), c("name", "bmi_value")])
print(BMI[order(BMI$gender, -BMI$weight), c("name", "gender", "weight")])

# ---- 6. Group summaries ----
print(aggregate(bmi_value ~ gender, data = BMI, FUN = mean))
print(tapply(BMI$weight, BMI$gender, max))
print(table(BMI$gender, BMI$category))
by_gender <- split(BMI, BMI$gender)
print(sapply(by_gender, function(d) mean(d$height)))

# ---- 7. Merging ----
cities <- data.frame(name = c("Raj", "Asha", "Zoya"), city = c("Delhi", "Pune", "Goa"))
print(merge(BMI[, c("name", "bmi_value")], cities, by = "name"))              # inner
print(merge(BMI[, c("name", "bmi_value")], cities, by = "name", all.x = TRUE)) # left

# ---- 8. Missing values ----
df <- data.frame(x = c(1, NA, 3), y = c("a", "b", NA))
print(is.na(df)); print(colSums(is.na(df)))
print(complete.cases(df)); print(na.omit(df))
df$x[is.na(df$x)] <- mean(df$x, na.rm = TRUE)
print(df)

# ---- 9. Applying functions over columns and rows ----
num <- BMI[, c("height", "weight", "bmi_value")]
print(sapply(num, mean))
print(apply(num, 1, function(r) round(sum(r), 1)))
print(with(BMI, mean(weight[gender == "Male"])))

# ---- 10. Built-in datasets ----
data(iris)
print(head(iris, 3))
print(aggregate(. ~ Species, data = iris, FUN = mean))
print(colnames(mtcars)); print(nrow(airquality))

# ---- 11. tibble: the modern data frame ----
library(tibble)
tb <- tibble(x = 1:3, y = x * 2, label = c("a", "b", "c"))   # can refer to earlier columns
print(tb)
print(as_tibble(head(iris)))
