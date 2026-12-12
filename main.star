load("render.star", "render")
load("schema.star", "schema")
load("time.star", "time")

def _days_in_month(year, month):
    days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    leap = year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
    if leap:
        days[1] = 29
    return days[month - 1]

def _ordinal(year, month, day):
    """Gregorian day number; suitable for accurate date-only countdowns."""
    year = year - 1
    days = 365 * year + year // 4 - year // 100 + year // 400
    month_days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    leap = year % 4 == 3 and (year % 100 != 99 or year % 400 == 399)
    if leap:
        month_days[1] = 29
    for i in range(month - 1):
        days += month_days[i]
    return days + day

def _day_name(year, month, day):
    # Go's time layout supplies the weekday without relying on unsupported
    # Python datetime or Starlark date libraries.
    value = time.time(year = year, month = month, day = day, hour = 12, location = "UTC")
    return value.format("Monday")

WEEKDAYS = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

def _nth_weekday(year, month, weekday, occurrence):
    first = WEEKDAYS.index(_day_name(year, month, 1))
    target = WEEKDAYS.index(weekday)
    return 1 + (target - first) % 7 + 7 * (occurrence - 1)

def _last_weekday(year, month, weekday):
    last = _days_in_month(year, month)
    last_index = WEEKDAYS.index(_day_name(year, month, last))
    target = WEEKDAYS.index(weekday)
    return last - (last_index - target) % 7

def _holiday_dates(year):
    """Return the 11 statutory holidays, applying federal observation rules."""
    fixed = [
        ("New Year's Day", 1, 1),
        ("Juneteenth", 6, 19),
        ("July 4th", 7, 4),
        ("Veterans Day", 11, 11),
        ("Christmas Day", 12, 25),
    ]
    result = []
    for name, month, day in fixed:
        weekday = _day_name(year, month, day)
        observed_month = month
        observed_day = day
        observed_year = year
        if weekday == "Saturday":
            observed_day -= 1
            if observed_day == 0:
                observed_year -= 1
                observed_month = 12
                observed_day = 31
        elif weekday == "Sunday":
            observed_day += 1
        result.append((name, observed_month, observed_day, observed_year))

    result.extend([
        ("MLK Day", 1, _nth_weekday(year, 1, "Monday", 3), year),
        ("Wash. Birthday", 2, _nth_weekday(year, 2, "Monday", 3), year),
        ("Memorial Day", 5, _last_weekday(year, 5, "Monday"), year),
        ("Labor Day", 9, _nth_weekday(year, 9, "Monday", 1), year),
        ("Columbus Day", 10, _nth_weekday(year, 10, "Monday", 2), year),
        ("Thanksgiving", 11, _nth_weekday(year, 11, "Thursday", 4), year),
    ])
    return result

def _next_holiday(now):
    today = _ordinal(now.year, now.month, now.day)
    candidates = []

    # This year and next cover every upcoming observed holiday, including
    # next year's New Year's Day observed on December 31 this year.
    for year in range(now.year, now.year + 2):
        for name, month, day, holiday_year in _holiday_dates(year):
            ordinal = _ordinal(holiday_year, month, day)
            if ordinal >= today:
                candidates.append((ordinal, name, month, day, holiday_year))
    best = candidates[0]
    for candidate in candidates[1:]:
        if candidate[0] < best[0]:
            best = candidate
    return best

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Color(
                id = "text_color",
                name = "Text color",
                desc = "Color used for the holiday name and date.",
                icon = "palette",
                default = "#FFFFFF",
                palette = ["#FFFFFF", "#35D7E8", "#FFD447", "#FF7A36", "#FF4FA3", "#B7F34A"],
            ),
            schema.Location(
                id = "location",
                name = "Date location",
                desc = "Choose the local date used to select the next holiday.",
                icon = "locationDot",
            ),
        ],
    )

def main(config):
    location = config.get("location")
    timezone = "America/Chicago"
    if location:
        timezone = location.get("timezone") or timezone
    now = time.now().in_location(timezone)
    ordinal, name, month, day, year = _next_holiday(now)
    days_left = ordinal - _ordinal(now.year, now.month, now.day)
    date = time.time(year = year, month = month, day = day, hour = 12, location = "UTC")
    weekday = date.format("Mon")
    text_color = config.get("text_color") or "#FFFFFF"

    return render.Root(
        child = render.Box(
            width = 64,
            height = 32,
            color = "#000000",
            child = render.Column(
                children = [
                    render.Text(content = name, font = "CG-pixel-3x5-mono", color = text_color),
                    render.Text(content = weekday + " " + date.format("Jan 2"), font = "CG-pixel-3x5-mono", color = "#35D7E8"),
                    render.Text(content = str(days_left) + " DAYS", font = "6x13", color = text_color),
                ],
                expanded = True,
                main_align = "space_around",
                cross_align = "center",
            ),
        ),
    )

