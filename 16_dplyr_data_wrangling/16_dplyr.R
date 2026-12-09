# 16 Data wrangling with dplyr
# Run: Rscript 16_dplyr_data_wrangling/16_dplyr.R
suppressPackageStartupMessages(library(dplyr))
options(dplyr.summarise.inform = FALSE, pillar.width = 100)

cars <- as_tibble(mtcars, rownames = "model")
print(cars, n = 5)
glimpse(cars)

# ---- 1. filter(): choose rows ----
cars |> filter(mpg > 25) |> print()
cars |> filter(cyl == 6, am == 1) |> print()          # comma = AND
cars |> filter(cyl %in% c(4, 6) | hp > 250) |> select(model, cyl, hp) |> print()
cars |> filter(between(wt, 3, 3.5)) |> select(model, wt) |> print()
cars |> filter(grepl("^Merc", model)) |> select(model) |> print()

# ---- 2. select(): choose columns ----
cars |> select(model, mpg, hp) |> head(3) |> print()
cars |> select(model, starts_with("d")) |> head(3) |> print()
cars |> select(-(qsec:carb)) |> head(3) |> print()
cars |> select(where(is.character)) |> head(3) |> print()
cars |> select(car = model, miles_per_gallon = mpg) |> head(3) |> print()   # rename while selecting

# ---- 3. mutate(): add or change columns ----
cars2 <- cars |>
  mutate(
    kpl = round(mpg * 0.4251, 2),            # km per litre
    wt_kg = wt * 453.6,
    power_to_weight = hp / wt_kg,
    efficiency = case_when(
      mpg >= 25 ~ "high",
      mpg >= 18 ~ "medium",
      .default = "low"
    ),
    transmission = if_else(am == 1, "manual", "automatic")
  )
cars2 |> select(model, kpl, efficiency, transmission) |> head() |> print()
cars |> mutate(across(c(mpg, disp, hp), \(x) round(x / max(x), 2))) |> head(3) |> print()

# ---- 4. arrange(): sort ----
cars |> arrange(desc(mpg)) |> select(model, mpg) |> head(5) |> print()
cars |> arrange(cyl, desc(hp)) |> select(model, cyl, hp) |> head(5) |> print()

# ---- 5. summarise() and group_by() ----
cars |> summarise(n = n(), avg_mpg = mean(mpg), max_hp = max(hp)) |> print()
cars |>
  group_by(cyl) |>
  summarise(n = n(), avg_mpg = round(mean(mpg), 1), sd_mpg = round(sd(mpg), 1), max_hp = max(hp)) |>
  print()
cars |>
  group_by(cyl, am) |>
  summarise(avg_mpg = mean(mpg), .groups = "drop") |>
  print()
# .by is a one-off grouping without group_by()/ungroup() (dplyr >= 1.1)
cars |> summarise(avg_hp = mean(hp), .by = gear) |> print()
cars |> summarise(across(c(mpg, hp, wt), list(mean = mean, sd = sd)), .by = cyl) |> print()

# ---- 6. count(), distinct(), slice() ----
cars |> count(cyl, gear) |> print()
cars |> count(cyl, sort = TRUE, name = "cars") |> print()
cars |> distinct(cyl, gear) |> print()
cars |> slice_max(hp, n = 3) |> select(model, hp) |> print()
cars |> slice_min(mpg, n = 1, by = cyl) |> select(model, cyl, mpg) |> print()
cars |> slice(1:3) |> select(model) |> print()
set.seed(42)
cars |> slice_sample(n = 3) |> select(model) |> print()

# ---- 7. Grouped mutate and window functions ----
cars |>
  group_by(cyl) |>
  mutate(mpg_rank = min_rank(desc(mpg)),
         mpg_vs_group = round(mpg - mean(mpg), 1)) |>
  ungroup() |>
  filter(mpg_rank <= 2) |>
  select(model, cyl, mpg, mpg_rank, mpg_vs_group) |>
  arrange(cyl, mpg_rank) |>
  print()
sales <- tibble(month = 1:6, revenue = c(100, 120, 90, 150, 170, 160))
sales |> mutate(prev = lag(revenue), change = revenue - lag(revenue),
                running = cumsum(revenue), pct = round(100 * revenue / sum(revenue), 1),
                ma3 = (revenue + lag(revenue) + lag(revenue, 2)) / 3) |> print()

# ---- 8. rename, relocate, pull ----
cars |> rename(horsepower = hp) |> relocate(horsepower, .after = model) |> head(2) |> print()
print(cars |> filter(cyl == 8) |> pull(model) |> head(3))

# ---- 9. Joins (more in topic 17) ----
makers <- tibble(brand = c("Merc", "Toyota", "Fiat", "Tesla"),
                 country = c("Germany", "Japan", "Italy", "USA"))
cars |>
  mutate(brand = sub(" .*", "", model)) |>
  left_join(makers, by = "brand") |>
  count(country) |>
  print()

# ---- 10. Programming with dplyr: pass column names into functions ----
summarise_by <- function(data, group_col, value_col) {
  data |>
    group_by({{ group_col }}) |>                 # "embrace" with {{ }}
    summarise(mean = mean({{ value_col }}), n = n(), .groups = "drop")
}
print(summarise_by(cars, gear, hp))
col <- "mpg"
cars |> summarise(avg = mean(.data[[col]])) |> print()   # column name in a string

# ---- 11. Base R equivalents for comparison ----
base_version <- aggregate(mpg ~ cyl, data = mtcars, FUN = mean)
dplyr_version <- cars |> group_by(cyl) |> summarise(mpg = mean(mpg))
print(all.equal(base_version$mpg, dplyr_version$mpg))
