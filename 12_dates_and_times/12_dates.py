"""12 Dates and times: Python companion (datetime, zoneinfo, pandas)."""
from datetime import date, datetime, timedelta, timezone
from zoneinfo import ZoneInfo

import numpy as np
import pandas as pd
from dateutil.relativedelta import relativedelta

# ---- 1. Dates ----
print(type(date.today()))
d = date(2026, 12, 9)
print(d, (d - date(1970, 1, 1)).days)                 # R: as.numeric(d)
print(datetime.strptime("09/12/2026", "%d/%m/%Y").date())
print(d.strftime("%A, %d %B %Y"), d.isocalendar().week)

# ---- 2. Arithmetic ----
print(d + timedelta(days=30), d - date(2026, 1, 1))
print(pd.date_range(d, periods=4, freq="MS"))         # R: seq(d, by = "month")
print(pd.date_range("2026-01-01", "2026-01-31", freq="7D"))
print(pd.Series(pd.to_datetime(["2026-01-15", "2026-02-20", "2026-02-03"])).dt.to_period("M"))

# ---- 3. Date-times and time zones ----
t1 = datetime(2026, 12, 9, 14, 30, tzinfo=timezone.utc)
print(t1, t1.timestamp(), t1.strftime("%H:%M"), t1 + timedelta(hours=1))
print(t1.year, t1.month, t1.day, t1.hour)
print(t1.astimezone(ZoneInfo("Asia/Kolkata")))       # R: format(t1, tz = ...), with_tz
print(datetime.strptime("09-12-2026 08:05", "%d-%m-%Y %H:%M"))
print((datetime(2026, 12, 9, 18, tzinfo=timezone.utc) - t1).total_seconds() / 60, "mins")

# ---- 5. lubridate equivalents ----
x = pd.Timestamp("2026-12-09")
print(x.year, x.month, x.day, x.isoweekday() % 7 + 1, x.dayofyear, x.quarter)  # R wday: Sunday = 1
print(x.day_name(), x.month_name())
print(x.to_period("M").start_time.date(), (x + pd.offsets.MonthEnd(0)).date())
print(date(2026, 1, 31) + relativedelta(months=1))      # R: %m+% months(1) -> 2026-02-28
london = ZoneInfo("Europe/London")
t = datetime(2026, 3, 28, 12, tzinfo=london)
print(t + timedelta(days=1))                             # wall clock: like days(1)
print((t.astimezone(timezone.utc) + timedelta(days=1)).astimezone(london))   # like ddays(1)


def age(dob, on):
    return relativedelta(on, dob).years


print(age(date(1998, 8, 15), date(2026, 12, 9)))
print(t1.astimezone(ZoneInfo("America/New_York")))                       # with_tz
print(t1.replace(tzinfo=ZoneInfo("America/New_York")))                   # force_tz

# ---- 6. Practical ----
rng = np.random.default_rng(1)
sales = pd.DataFrame({"date": pd.date_range("2026-01-01", "2026-03-31"),
                      "amount": rng.uniform(100, 500, 90).round()})
print(sales.groupby(sales["date"].dt.month_name(), sort=False)["amount"].sum())
print(sales.groupby(sales["date"].dt.day_name())["amount"].mean().round(1))
