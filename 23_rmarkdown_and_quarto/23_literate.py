# %% [markdown]
# # Fuel Efficiency Report (Python, percent format)
#
# This file is the Python counterpart of report.Rmd. The `# %%` markers split it into cells:
# VS Code, PyCharm and Jupytext treat it as a notebook, `quarto render 23_literate.py` turns it
# into an HTML report, and `python 23_literate.py` simply runs it as a script.

# %%
import pandas as pd

cars = pd.DataFrame({
    "model": ["Mazda RX4", "Datsun 710", "Hornet 4 Drive", "Valiant", "Duster 360", "Fiat 128"],
    "mpg": [21.0, 22.8, 21.4, 18.1, 14.3, 32.4],
    "cyl": [6, 4, 6, 6, 8, 4],
    "wt": [2.62, 2.32, 3.215, 3.46, 3.57, 2.2],
})
min_cyl = 4                      # Quarto parameters: a cell tagged "parameters" (papermill style)
cars = cars[cars.cyl >= min_cyl]
print(f"The data has {len(cars)} cars with an average of {cars.mpg.mean():.1f} mpg.")   # inline value

# %% [markdown]
# ## Summary by cylinders

# %%
print(cars.groupby("cyl").agg(cars=("mpg", "size"), mean_mpg=("mpg", "mean")).round(1).to_markdown())

# %%
import numpy as np  # noqa: E402

slope, intercept = np.polyfit(cars.wt, cars.mpg, 1)
print(f"Each additional 1000 lbs changes mpg by {slope:.2f}.")
