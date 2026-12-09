# 12 Dates and times (base R and lubridate)
# Run: Rscript 12_dates_and_times/12_dates.R
Sys.setenv(TZ = "UTC")   # make the output reproducible on any machine

# ---- 1. Date: calendar dates without time ----
today <- Sys.Date()
print(class(today))
d <- as.Date("2026-12-09")
print(d); print(as.numeric(d))      # days since 1970-01-01
print(as.Date("09/12/2026", format = "%d/%m/%Y"))
print(as.Date("December 9, 2026", format = "%B %d, %Y"))
print(format(d, "%A, %d %B %Y")); print(format(d, "%Y-W%V"))
print(weekdays(d)); print(months(d)); print(julian(d))

# ---- 2. Date arithmetic ----
print(d + 30)
print(d - as.Date("2026-01-01"))
print(as.numeric(difftime(as.Date("2027-01-01"), d, units = "weeks")))
print(seq(d, by = "month", length.out = 4))
print(seq(as.Date("2026-01-01"), as.Date("2026-01-31"), by = "week"))
print(cut(as.Date(c("2026-01-15", "2026-02-20", "2026-02-03")), "month"))
print(rev(sort(as.Date(c("2026-03-01", "2025-12-25", "2026-01-10")))))

# ---- 3. Date-times: POSIXct (seconds since epoch) and POSIXlt (a list of parts) ----
t1 <- as.POSIXct("2026-12-09 14:30:00", tz = "UTC")
print(t1); print(as.numeric(t1))
print(format(t1, "%H:%M")); print(t1 + 3600)
lt <- as.POSIXlt(t1)
print(c(year = lt$year + 1900, month = lt$mon + 1, day = lt$mday, hour = lt$hour))
print(format(t1, tz = "Asia/Kolkata", usetz = TRUE))
print(strptime("09-12-2026 08:05", "%d-%m-%Y %H:%M", tz = "UTC"))
print(difftime(as.POSIXct("2026-12-09 18:00", tz = "UTC"), t1, units = "mins"))
print(round(t1, "hours")); print(trunc(t1, "days"))

# ---- 4. Format codes ----
# %Y 4-digit year   %y 2-digit year   %m month 01-12   %d day   %B month name
# %b short month    %A weekday name   %a short weekday %H hour  %M minute
# %S second         %j day of year    %U/%V week no.   %Z time zone  %p AM/PM

# ---- 5. lubridate ----
library(lubridate)
print(ymd("2026-12-09")); print(dmy("09/12/2026")); print(mdy("12-09-2026"))
print(ymd_hms("2026-12-09 14:30:00", tz = "Asia/Kolkata"))
x <- ymd("2026-12-09")
print(c(year(x), month(x), day(x), wday(x), yday(x), quarter(x)))
print(wday(x, label = TRUE)); print(month(x, label = TRUE, abbr = FALSE))
month(x) <- 2; print(x)               # setters
print(floor_date(ymd("2026-12-09"), "month")); print(ceiling_date(ymd("2026-12-09"), "month") - 1)
print(ymd("2026-01-31") + months(1))      # NA: 31 Feb does not exist
print(ymd("2026-01-31") %m+% months(1))   # rolls back to 28 Feb
# Durations (exact seconds) vs periods (calendar units)
print(ddays(1)); print(days(1))
print(ymd_hms("2026-03-28 12:00:00", tz = "Europe/London") + ddays(1))
print(ymd_hms("2026-03-28 12:00:00", tz = "Europe/London") + days(1))
# Intervals
iv <- interval(ymd("2026-01-01"), ymd("2026-12-09"))
print(iv / days(1)); print(ymd("2026-06-01") %within% iv)
print(time_length(iv, "month"))
# Age calculation
age <- function(dob, on = Sys.Date()) floor(time_length(interval(ymd(dob), on), "years"))
print(age("1998-08-15", on = ymd("2026-12-09")))
print(with_tz(ymd_hms("2026-12-09 14:30:00", tz = "UTC"), "America/New_York"))
print(force_tz(ymd_hms("2026-12-09 14:30:00", tz = "UTC"), "America/New_York"))

# ---- 6. Practical: daily sales summary ----
set.seed(1)
sales <- data.frame(
  date = seq(ymd("2026-01-01"), ymd("2026-03-31"), by = "day"),
  amount = round(runif(90, 100, 500))
)
sales$month <- month(sales$date, label = TRUE)
sales$weekday <- wday(sales$date, label = TRUE)
print(aggregate(amount ~ month, sales, sum))
print(aggregate(amount ~ weekday, sales, mean))
