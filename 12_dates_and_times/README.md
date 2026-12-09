# 12 Dates and Times

Dates look simple until you meet time zones, daylight saving and months of different lengths. This topic covers R's built-in date classes and the **lubridate** package.

## Files

| File | What it is |
|------|------------|
| `12_dates.R` | `Date`, `POSIXct`, `POSIXlt`, formatting, arithmetic, sequences, time zones, lubridate, durations vs periods |
| `12_dates.py` | `datetime`, `zoneinfo`, `dateutil` and pandas versions |

## Theory

### Three classes

| Class | Stores | Use for |
|-------|--------|---------|
| `Date` | days since 1970-01-01 (a double) | calendar dates |
| `POSIXct` | seconds since 1970-01-01 UTC, plus a `tzone` attribute | date-times in data frames |
| `POSIXlt` | a list of parts (year, mon, mday, hour, ...) | extracting components |

Because dates are numbers underneath, you can add days to a `Date`, subtract two dates (giving a `difftime`) and sort them. Note the quirks of `POSIXlt`: `year` counts from 1900 and `mon` from 0.

### Parsing and formatting

`as.Date(x, format = "%d/%m/%Y")` and `strptime()` parse; `format(x, "%A %d %B")` prints. The codes (`%Y`, `%m`, `%d`, `%H`, `%M`, `%S`, `%B`, `%A`, ...) are the same C `strftime` codes Python uses, so they transfer directly.

### lubridate

lubridate makes the common tasks short:

- **Parsing by order of components:** `ymd()`, `dmy()`, `mdy()`, `ymd_hms()` guess the separators for you.
- **Getting and setting parts:** `year()`, `month()`, `day()`, `wday()`, `yday()`, `quarter()`, `hour()`; assign to change them.
- **Rounding:** `floor_date()`, `ceiling_date()`, `round_date()`.
- **Time spans:**
  - *Durations* (`ddays(1)`) are an exact number of seconds.
  - *Periods* (`days(1)`, `months(1)`) are calendar units. Across a daylight-saving change, adding `ddays(1)` gives a different clock time than `days(1)`.
  - *Intervals* (`interval(a, b)`) are spans with a fixed start and end; use them for ages and "is this date within" checks.
- **Month arithmetic:** `ymd("2026-01-31") + months(1)` is `NA` because 31 February does not exist; `%m+%` rolls back to the last valid day.
- **Time zones:** `with_tz()` shows the same instant in another zone; `force_tz()` keeps the clock time and changes the zone (a different instant).

### Good habits

- Store and compute in UTC; convert to local time only for display.
- Use ISO 8601 (`2026-12-09`, `2026-12-09T14:30:00Z`) when writing dates to files.
- Set `Sys.setenv(TZ = ...)` or pass `tz =` explicitly so scripts behave the same everywhere.

## R vs Python side by side

| Task | R | Python |
|------|---|--------|
| Today | `Sys.Date()` | `date.today()` |
| Now | `Sys.time()` | `datetime.now(timezone.utc)` |
| Parse | `as.Date(x, "%d/%m/%Y")`, `dmy(x)` | `datetime.strptime(x, "%d/%m/%Y")`, `pd.to_datetime(x, dayfirst=True)` |
| Format | `format(d, "%d %B")` | `d.strftime("%d %B")` |
| Add days | `d + 30` | `d + timedelta(days=30)` |
| Add months safely | `d %m+% months(1)` | `d + relativedelta(months=1)` |
| Difference | `difftime(a, b, units = "days")` | `(a - b).days` |
| Sequence | `seq(d, by = "month", length.out = 4)` | `pd.date_range(d, periods=4, freq="MS")` |
| Components | `year(d)`, `month(d)`, `wday(d)` | `d.year`, `d.month`, `d.isoweekday()` |
| Start of month | `floor_date(d, "month")` | `d.replace(day=1)` |
| Convert zone | `with_tz(t, "Asia/Kolkata")` | `t.astimezone(ZoneInfo("Asia/Kolkata"))` |
| Set zone | `force_tz(t, "America/New_York")` | `t.replace(tzinfo=ZoneInfo(...))` |

Watch out: lubridate's `wday()` counts Sunday as 1 by default; Python's `weekday()` counts Monday as 0 and `isoweekday()` counts Monday as 1.

## Exercises

1. How many days until your next birthday?
2. List every Friday the 13th in 2026 and 2027.
3. Given a vector of timestamps in UTC, show them in Asia/Kolkata and count how many fall on a weekend locally.
