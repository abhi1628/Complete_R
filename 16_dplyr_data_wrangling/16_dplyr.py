"""16 Data wrangling: pandas equivalents of every dplyr verb in 16_dplyr.R.

mtcars is written out below so the script runs offline.
"""
from io import StringIO

import numpy as np
import pandas as pd

pd.set_option("display.width", 120)
MTCARS = """model,mpg,cyl,disp,hp,drat,wt,qsec,vs,am,gear,carb
Mazda RX4,21,6,160,110,3.9,2.62,16.46,0,1,4,4
Mazda RX4 Wag,21,6,160,110,3.9,2.875,17.02,0,1,4,4
Datsun 710,22.8,4,108,93,3.85,2.32,18.61,1,1,4,1
Hornet 4 Drive,21.4,6,258,110,3.08,3.215,19.44,1,0,3,1
Hornet Sportabout,18.7,8,360,175,3.15,3.44,17.02,0,0,3,2
Valiant,18.1,6,225,105,2.76,3.46,20.22,1,0,3,1
Duster 360,14.3,8,360,245,3.21,3.57,15.84,0,0,3,4
Merc 240D,24.4,4,146.7,62,3.69,3.19,20,1,0,4,2
Merc 230,22.8,4,140.8,95,3.92,3.15,22.9,1,0,4,2
Merc 280,19.2,6,167.6,123,3.92,3.44,18.3,1,0,4,4
Merc 280C,17.8,6,167.6,123,3.92,3.44,18.9,1,0,4,4
Merc 450SE,16.4,8,275.8,180,3.07,4.07,17.4,0,0,3,3
Merc 450SL,17.3,8,275.8,180,3.07,3.73,17.6,0,0,3,3
Merc 450SLC,15.2,8,275.8,180,3.07,3.78,18,0,0,3,3
Cadillac Fleetwood,10.4,8,472,205,2.93,5.25,17.98,0,0,3,4
Lincoln Continental,10.4,8,460,215,3,5.424,17.82,0,0,3,4
Chrysler Imperial,14.7,8,440,230,3.23,5.345,17.42,0,0,3,4
Fiat 128,32.4,4,78.7,66,4.08,2.2,19.47,1,1,4,1
Honda Civic,30.4,4,75.7,52,4.93,1.615,18.52,1,1,4,2
Toyota Corolla,33.9,4,71.1,65,4.22,1.835,19.9,1,1,4,1
Toyota Corona,21.5,4,120.1,97,3.7,2.465,20.01,1,0,3,1
Dodge Challenger,15.5,8,318,150,2.76,3.52,16.87,0,0,3,2
AMC Javelin,15.2,8,304,150,3.15,3.435,17.3,0,0,3,2
Camaro Z28,13.3,8,350,245,3.73,3.84,15.41,0,0,3,4
Pontiac Firebird,19.2,8,400,175,3.08,3.845,17.05,0,0,3,2
Fiat X1-9,27.3,4,79,66,4.08,1.935,18.9,1,1,4,1
Porsche 914-2,26,4,120.3,91,4.43,2.14,16.7,0,1,5,2
Lotus Europa,30.4,4,95.1,113,3.77,1.513,16.9,1,1,5,2
Ford Pantera L,15.8,8,351,264,4.22,3.17,14.5,0,1,5,4
Ferrari Dino,19.7,6,145,175,3.62,2.77,15.5,0,1,5,6
Maserati Bora,15,8,301,335,3.54,3.57,14.6,0,1,5,8
Volvo 142E,21.4,4,121,109,4.11,2.78,18.6,1,1,4,2
"""
cars = pd.read_csv(StringIO(MTCARS))
cars.info()

# ---- 1. filter ----
print(cars[cars.mpg > 25])
print(cars.query("cyl == 6 and am == 1"))
print(cars.loc[cars.cyl.isin([4, 6]) | (cars.hp > 250), ["model", "cyl", "hp"]])
print(cars.loc[cars.wt.between(3, 3.5), ["model", "wt"]])
print(cars.loc[cars.model.str.match("^Merc"), ["model"]])

# ---- 2. select ----
print(cars[["model", "mpg", "hp"]].head(3))
print(cars.filter(regex="^(model|d)").head(3))                # starts_with("d")
print(cars.loc[:, :"wt"].head(3))                             # -(qsec:carb)
print(cars.select_dtypes(exclude="number").head(3))         # where(is.character)
print(cars[["model", "mpg"]].rename(columns={"model": "car", "mpg": "miles_per_gallon"}).head(3))

# ---- 3. mutate (assign) ----
cars2 = cars.assign(
    kpl=lambda d: (d.mpg * 0.4251).round(2),
    wt_kg=lambda d: d.wt * 453.6,
    power_to_weight=lambda d: d.hp / d.wt_kg,
    efficiency=lambda d: np.select([d.mpg >= 25, d.mpg >= 18], ["high", "medium"], default="low"),  # case_when
    transmission=lambda d: np.where(d.am == 1, "manual", "automatic"),                            # if_else
)
print(cars2[["model", "kpl", "efficiency", "transmission"]].head())
cols = ["mpg", "disp", "hp"]
print(cars.assign(**{c: (cars[c] / cars[c].max()).round(2) for c in cols}).head(3))           # across()

# ---- 4. arrange ----
print(cars.sort_values("mpg", ascending=False)[["model", "mpg"]].head())
print(cars.sort_values(["cyl", "hp"], ascending=[True, False])[["model", "cyl", "hp"]].head())

# ---- 5. summarise / group_by ----
print(cars.agg(n=("mpg", "size"), avg_mpg=("mpg", "mean"), max_hp=("hp", "max")).T)
print(cars.groupby("cyl").agg(n=("mpg", "size"), avg_mpg=("mpg", "mean"), sd_mpg=("mpg", "std"),
                              max_hp=("hp", "max")).round(1).reset_index())
print(cars.groupby(["cyl", "am"], as_index=False)["mpg"].mean())
print(cars.groupby("cyl")[["mpg", "hp", "wt"]].agg(["mean", "std"]))

# ---- 6. count, distinct, slice ----
print(cars.value_counts(["cyl", "gear"], sort=False).reset_index(name="n"))
print(cars[["cyl", "gear"]].drop_duplicates())
print(cars.nlargest(3, "hp")[["model", "hp"]])
print(cars.loc[cars.groupby("cyl").mpg.idxmin(), ["model", "cyl", "mpg"]])
print(cars.sample(3, random_state=42)[["model"]])

# ---- 7. Window functions ----
g = cars.groupby("cyl").mpg
ranked = cars.assign(mpg_rank=g.rank(method="min", ascending=False),
                     mpg_vs_group=(cars.mpg - g.transform("mean")).round(1))
top2 = ranked[ranked.mpg_rank <= 2].sort_values(["cyl", "mpg_rank"])
print(top2[["model", "cyl", "mpg", "mpg_rank", "mpg_vs_group"]])
sales = pd.DataFrame({"month": range(1, 7), "revenue": [100, 120, 90, 150, 170, 160]})
print(sales.assign(prev=sales.revenue.shift(), change=sales.revenue.diff(), running=sales.revenue.cumsum(),
                   pct=(100 * sales.revenue / sales.revenue.sum()).round(1),
                   ma3=sales.revenue.rolling(3).mean()))

# ---- 8. rename / relocate / pull ----
print(cars.rename(columns={"hp": "horsepower"}).head(2))
print(cars.loc[cars.cyl == 8, "model"].head(3).tolist())     # pull()

# ---- 9. Join ----
makers = pd.DataFrame({"brand": ["Merc", "Toyota", "Fiat", "Tesla"],
                       "country": ["Germany", "Japan", "Italy", "USA"]})
print(cars.assign(brand=cars.model.str.split().str[0]).merge(makers, on="brand", how="left")
      .country.value_counts(dropna=False))


# ---- 10. Functions with column names: pandas just takes strings ----
def summarise_by(data, group_col, value_col):
    return data.groupby(group_col)[value_col].agg(["mean", "size"]).reset_index()


print(summarise_by(cars, "gear", "hp"))
