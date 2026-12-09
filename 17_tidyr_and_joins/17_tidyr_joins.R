# 17 Reshaping with tidyr and combining tables with joins
# Run: Rscript 17_tidyr_and_joins/17_tidyr_joins.R
suppressPackageStartupMessages({library(dplyr); library(tidyr)})

# ---- 1. Wide to long: pivot_longer() ----
scores_wide <- tibble(
  student = c("Asha", "Ravi", "Meera"),
  maths = c(90, 85, 70), science = c(88, 95, 60), art = c(75, NA, 85)
)
print(scores_wide)
scores_long <- scores_wide |>
  pivot_longer(cols = maths:art, names_to = "subject", values_to = "score")
print(scores_long)
scores_long |> group_by(subject) |> summarise(avg = mean(score, na.rm = TRUE)) |> print()

# Column names that hold two variables
quarterly <- tibble(store = c("A", "B"),
                    sales_2025_q1 = c(10, 20), sales_2025_q2 = c(12, 22),
                    sales_2026_q1 = c(15, 25))
quarterly |>
  pivot_longer(-store, names_to = c(".value", "year", "quarter"),
               names_pattern = "(sales)_(\\d{4})_(q\\d)") |>
  print()

# ---- 2. Long to wide: pivot_wider() ----
scores_long |> pivot_wider(names_from = subject, values_from = score) |> print()
scores_long |> pivot_wider(names_from = student, values_from = score, values_fill = 0) |> print()
# Aggregate while widening
mtcars |> count(cyl, gear) |> pivot_wider(names_from = gear, values_from = n,
                                          names_prefix = "gear_", values_fill = 0) |> print()

# ---- 3. Splitting and combining columns ----
people <- tibble(name = c("Asha Rao", "Ravi Kumar"), dob = c("1998-08-15", "1992-01-30"))
people |> separate_wider_delim(name, delim = " ", names = c("first", "last")) |> print()
people |> separate_wider_delim(dob, delim = "-", names = c("y", "m", "d")) |>
  unite("dob_compact", y, m, d, sep = "") |> print()
tags <- tibble(id = 1:2, tags = c("r,python,sql", "excel"))
tags |> separate_longer_delim(tags, delim = ",") |> print()

# ---- 4. Missing values ----
messy <- tibble(group = c("a", NA, NA, "b", NA), value = c(1, NA, 3, NA, 5))
messy |> fill(group) |> print()                         # carry last value forward
messy |> replace_na(list(value = 0, group = "unknown")) |> print()
messy |> drop_na(value) |> print()
grid <- tibble(year = c(2025, 2025, 2026), quarter = c(1, 3, 2), sales = c(5, 7, 9))
grid |> complete(year, quarter = 1:4, fill = list(sales = 0)) |> print()
print(expand_grid(size = c("S", "M"), colour = c("red", "blue")))

# ---- 5. Nesting: a data frame inside a data frame ----
nested <- mtcars |> as_tibble() |> nest(data = -cyl)
print(nested)
nested |>
  mutate(n = purrr::map_int(data, nrow),
         slope = purrr::map_dbl(data, \(d) coef(lm(mpg ~ wt, data = d))[["wt"]])) |>
  select(-data) |> print()
nested |> unnest(data) |> head(3) |> print()
# Unnest JSON-like lists
orders <- tibble(id = 1:2, items = list(list(sku = "A1", qty = 2), list(sku = "B7", qty = 1)))
orders |> unnest_wider(items) |> print()

# ---- 6. Joins ----
customers <- tibble(cust_id = c(1, 2, 3, 4), name = c("Asha", "Ravi", "Meera", "Dev"))
orders <- tibble(order_id = 101:105, cust_id = c(1, 1, 2, 5, 3), amount = c(250, 100, 75, 60, 300))
inner_join(customers, orders, by = "cust_id") |> print()    # only matches
left_join(customers, orders, by = "cust_id") |> print()     # all customers
right_join(customers, orders, by = "cust_id") |> print()    # all orders
full_join(customers, orders, by = "cust_id") |> print()     # everything
semi_join(customers, orders, by = "cust_id") |> print()     # customers WITH orders
anti_join(customers, orders, by = "cust_id") |> print()     # customers WITHOUT orders
anti_join(orders, customers, by = "cust_id") |> print()     # orphan orders

# Different key names and several keys
payments <- tibble(customer = c(1, 2), paid = c(TRUE, FALSE))
left_join(customers, payments, by = join_by(cust_id == customer)) |> print()
# Inequality / rolling joins (dplyr >= 1.1)
prices <- tibble(date = as.Date(c("2026-01-01", "2026-02-01", "2026-03-01")), price = c(10, 12, 11))
sales <- tibble(sale_date = as.Date(c("2026-01-15", "2026-02-20", "2026-03-05")), qty = c(3, 1, 4))
left_join(sales, prices, by = join_by(closest(sale_date >= date))) |>
  mutate(revenue = qty * price) |> print()
# Check for duplicate keys before joining
customers |> count(cust_id) |> filter(n > 1) |> print()

# ---- 7. Binding ----
bind_rows(tibble(a = 1, b = "x"), tibble(a = 2, c = TRUE), .id = "source") |> print()
bind_cols(tibble(a = 1:2), tibble(b = c("x", "y"))) |> print()
print(union(tibble(x = 1:3), tibble(x = 2:4))); print(intersect(tibble(x = 1:3), tibble(x = 2:4)))

# ---- 8. A full tidy pipeline ----
customers |>
  left_join(orders, by = "cust_id") |>
  group_by(name) |>
  summarise(orders = sum(!is.na(order_id)), total = sum(amount, na.rm = TRUE)) |>
  arrange(desc(total)) |>
  print()
