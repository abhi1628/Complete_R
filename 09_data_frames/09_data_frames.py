"""09 Data frames: Python companion with pandas."""
import numpy as np
import pandas as pd
from sklearn.datasets import load_iris

# ---- 1. Creating ----
bmi = pd.DataFrame({
    "name": ["Vedant", "Raj", "Jatin", "Shubhanshika"],
    "gender": ["Male", "Male", "Male", "Female"],
    "height": [1.67, 1.82, 1.7, 1.5],
    "weight": [64, 80, 70, 40],
    "age": [20, 19, 20, 20],
})
bmi["bmi"] = bmi["weight"] / bmi["height"] ** 2
print(bmi)

# ---- 2. Inspecting ----
bmi.info()
print(bmi.shape, list(bmi.columns))
print(bmi.head(2), bmi.tail(1), bmi.describe(include="all"), sep="\n")

# ---- 3. Selecting ----
print(bmi.iloc[0])                                   # R: BMI[1, ]
print(bmi["name"].tolist())                          # R: BMI$name
print(bmi[["name", "bmi"]])
print(bmi[bmi["bmi"] > 20])
print(bmi.loc[(bmi["gender"] == "Male") & (bmi["age"] == 20), ["name", "weight"]])
print(bmi.query("bmi > 20")[["name", "bmi"]])        # R: subset()

# ---- 4. Adding, changing, removing ----
bmi["category"] = pd.cut(bmi["bmi"], [0, 18.5, 25, 30, np.inf],
                         labels=["Under", "Normal", "Over", "Obese"], right=False)
bmi = bmi.assign(height_cm=bmi["height"] * 100).drop(columns="age")
new = pd.DataFrame([{"name": "Asha", "gender": "Female", "height": 1.6, "weight": 55,
                     "bmi": 55 / 1.6 ** 2, "category": "Normal", "height_cm": 160}])
bmi = pd.concat([bmi, new], ignore_index=True).rename(columns={"bmi": "bmi_value"})
print(bmi)

# ---- 5. Sorting ----
print(bmi.sort_values("bmi_value", ascending=False)[["name", "bmi_value"]])
print(bmi.sort_values(["gender", "weight"], ascending=[True, False])[["name", "gender", "weight"]])

# ---- 6. Group summaries ----
print(bmi.groupby("gender")["bmi_value"].mean())
print(pd.crosstab(bmi["gender"], bmi["category"]))      # R: table(a, b)

# ---- 7. Merging ----
cities = pd.DataFrame({"name": ["Raj", "Asha", "Zoya"], "city": ["Delhi", "Pune", "Goa"]})
print(bmi[["name", "bmi_value"]].merge(cities, on="name"))
print(bmi[["name", "bmi_value"]].merge(cities, on="name", how="left"))

# ---- 8. Missing values ----
df = pd.DataFrame({"x": [1, np.nan, 3], "y": ["a", "b", None]})
print(df.isna().sum(), df.dropna(), sep="\n")
df["x"] = df["x"].fillna(df["x"].mean())
print(df)

# ---- 9. Applying ----
num = bmi[["height", "weight", "bmi_value"]]
print(num.mean(), num.sum(axis=1).round(1), sep="\n")

# ---- 10. Built-in datasets ----
iris = load_iris(as_frame=True).frame
print(iris.groupby("target").mean())
