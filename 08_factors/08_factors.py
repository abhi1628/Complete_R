"""08 Factors: Python companion using pandas Categorical."""
import pandas as pd

# ---- 1. Creating ----
sizes = ["small", "large", "medium", "small", "large", "small"]
f = pd.Categorical(sizes)
print(f, list(f.categories), f.codes)       # codes start at 0 (R starts at 1)
print(pd.Series(f).value_counts(sort=False))

# ---- 2. Order ----
f3 = pd.Categorical(sizes, categories=["small", "medium", "large"], ordered=True)
print(f3 > "small", f3.max())

# ---- 3. Labels ----
gender = pd.Categorical.from_codes([0, 1, 1, 0, 0], categories=["Male", "Female"])
print(gender)

# ---- 4. Changing levels ----
f2 = pd.Categorical(sizes, categories=["small", "medium", "large"])
print(f2.rename_categories({"medium": "mid"}))
f4 = pd.Series(pd.Categorical(["a", "b", "c", "a"]))
f4 = f4[f4 != "c"]
print(f4.cat.categories.tolist(), f4.cat.remove_unused_categories().cat.categories.tolist())

# ---- 5. The numeric conversion pitfall does not exist: values stay values ----
years = pd.Series(["2019", "2021", "2020"], dtype="category")
print(years.astype(int).tolist(), years.cat.codes.tolist())

# ---- 6. cut ----
ages = [5, 17, 25, 42, 67, 80]
print(pd.DataFrame({"ages": ages, "groups": pd.cut(ages, [0, 12, 19, 64, float("inf")],
                                                    labels=["child", "teen", "adult", "senior"])}))

# ---- 7. Group summaries and dummy variables ----
print(pd.Series([10, 20, 30, 40, 50, 60]).groupby(pd.Categorical(sizes), observed=True).mean())
# The full mtcars data needs a download in Python; a few rows are enough here
cars = pd.DataFrame({"mpg": [21.0, 22.8, 18.7, 18.1, 14.3], "cyl": [6, 4, 8, 6, 8]})
cars["cyl_f"] = cars["cyl"].astype("category")
print(cars.groupby("cyl_f", observed=True)["mpg"].mean())
print(pd.get_dummies(cars["cyl_f"], prefix="cyl", drop_first=True, dtype=int))   # R: model.matrix
