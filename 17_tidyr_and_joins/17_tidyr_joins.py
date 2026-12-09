"""17 Reshaping and joins: pandas companion to 17_tidyr_joins.R."""
import numpy as np
import pandas as pd

pd.set_option("display.width", 120)

# ---- 1. Wide to long (melt) ----
scores_wide = pd.DataFrame({"student": ["Asha", "Ravi", "Meera"],
                            "maths": [90, 85, 70], "science": [88, 95, 60], "art": [75, np.nan, 85]})
scores_long = scores_wide.melt(id_vars="student", var_name="subject", value_name="score")
print(scores_long)
print(scores_long.groupby("subject").score.mean())
quarterly = pd.DataFrame({"store": ["A", "B"], "sales_2025_q1": [10, 20], "sales_2025_q2": [12, 22],
                          "sales_2026_q1": [15, 25]})
q = quarterly.melt(id_vars="store", value_name="sales")
q[["year", "quarter"]] = q.pop("variable").str.extract(r"sales_(\d{4})_(q\d)")
print(q)

# ---- 2. Long to wide (pivot) ----
print(scores_long.pivot(index="student", columns="subject", values="score").reset_index())
print(scores_long.pivot(index="subject", columns="student", values="score").fillna(0))
cyl_gear = pd.DataFrame({"cyl": [4, 4, 4, 6, 6, 6, 8, 8], "gear": [3, 4, 5, 3, 4, 5, 3, 5],
                         "n": [1, 8, 2, 2, 4, 1, 12, 2]})
print(cyl_gear.pivot_table(index="cyl", columns="gear", values="n", fill_value=0).add_prefix("gear_"))

# ---- 3. Splitting and combining columns ----
people = pd.DataFrame({"name": ["Asha Rao", "Ravi Kumar"], "dob": ["1998-08-15", "1992-01-30"]})
print(people.join(people.name.str.split(" ", expand=True).set_axis(["first", "last"], axis=1)))
print(people.dob.str.replace("-", ""))                            # unite()
tags = pd.DataFrame({"id": [1, 2], "tags": ["r,python,sql", "excel"]})
print(tags.assign(tags=tags.tags.str.split(",")).explode("tags"))   # separate_longer_delim()

# ---- 4. Missing values ----
messy = pd.DataFrame({"group": ["a", None, None, "b", None], "value": [1, np.nan, 3, np.nan, 5]})
print(messy.assign(group=messy.group.ffill()))                      # fill()
print(messy.fillna({"value": 0, "group": "unknown"}))               # replace_na()
print(messy.dropna(subset=["value"]))                               # drop_na()
grid = pd.DataFrame({"year": [2025, 2025, 2026], "quarter": [1, 3, 2], "sales": [5, 7, 9]})
full = pd.MultiIndex.from_product([grid.year.unique(), range(1, 5)], names=["year", "quarter"])
print(grid.set_index(["year", "quarter"]).reindex(full, fill_value=0).reset_index())   # complete()
print(pd.MultiIndex.from_product([["S", "M"], ["red", "blue"]]).to_frame(index=False))

# ---- 5. Nesting -> groupby + apply ----
cars = pd.DataFrame({"cyl": [4, 4, 4, 6, 6, 6, 8, 8, 8],
                     "wt": [2.32, 3.19, 1.84, 2.62, 3.21, 3.46, 3.44, 3.57, 4.07],
                     "mpg": [22.8, 24.4, 33.9, 21.0, 21.4, 18.1, 18.7, 14.3, 16.4]})
print(cars.groupby("cyl").apply(lambda d: pd.Series({"n": len(d), "slope": np.polyfit(d.wt, d.mpg, 1)[0]}),
                                include_groups=False))
orders_nested = pd.DataFrame({"id": [1, 2], "items": [{"sku": "A1", "qty": 2}, {"sku": "B7", "qty": 1}]})
print(orders_nested.join(pd.json_normalize(orders_nested.pop("items"))))   # unnest_wider()

# ---- 6. Joins ----
customers = pd.DataFrame({"cust_id": [1, 2, 3, 4], "name": ["Asha", "Ravi", "Meera", "Dev"]})
orders = pd.DataFrame({"order_id": range(101, 106), "cust_id": [1, 1, 2, 5, 3],
                       "amount": [250, 100, 75, 60, 300]})
for how in ("inner", "left", "right", "outer"):
    print(how, customers.merge(orders, on="cust_id", how=how), sep="\n")
print(customers[customers.cust_id.isin(orders.cust_id)])            # semi_join
print(customers[~customers.cust_id.isin(orders.cust_id)])           # anti_join
payments = pd.DataFrame({"customer": [1, 2], "paid": [True, False]})
print(customers.merge(payments, left_on="cust_id", right_on="customer", how="left"))
prices = pd.DataFrame({"date": pd.to_datetime(["2026-01-01", "2026-02-01", "2026-03-01"]), "price": [10, 12, 11]})
sales = pd.DataFrame({"sale_date": pd.to_datetime(["2026-01-15", "2026-02-20", "2026-03-05"]), "qty": [3, 1, 4]})
rolled = pd.merge_asof(sales, prices, left_on="sale_date", right_on="date")   # closest() rolling join
print(rolled.assign(revenue=rolled.qty * rolled.price))
# validate= catches duplicate keys
print(customers.merge(orders, on="cust_id", how="left", validate="one_to_many").shape)

# ---- 7. Binding ----
print(pd.concat([pd.DataFrame({"a": [1], "b": ["x"]}), pd.DataFrame({"a": [2], "c": [True]})],
                keys=["1", "2"]).reset_index(level=0, names="source"))
print(pd.concat([pd.DataFrame({"a": [1, 2]}), pd.DataFrame({"b": ["x", "y"]})], axis=1))

# ---- 8. Pipeline ----
print(customers.merge(orders, on="cust_id", how="left")
      .groupby("name").agg(orders=("order_id", "count"), total=("amount", "sum"))
      .sort_values("total", ascending=False))
