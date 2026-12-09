"""14 Errors and debugging: Python companion (exceptions, warnings, logging)."""
import logging
import os
import tempfile
import warnings

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")


# ---- 1. Signalling ----
def check_age(age):
    if not isinstance(age, (int, float)):
        raise TypeError(f"age must be numeric, got {type(age).__name__}")   # R: stop()
    if age < 0:
        raise ValueError("age cannot be negative")
    if age > 120:
        warnings.warn(f"age {age} looks unrealistic", stacklevel=2)       # R: warning()
    logging.info("checking age %s", age)                                  # R: message()
    return True


# ---- 2-3. try / except / else / finally (R: try, tryCatch) ----
def safe_check(age):
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error")          # turn warnings into exceptions
            check_age(age)
    except UserWarning as w:
        return f"warning: {w}"
    except (TypeError, ValueError) as e:
        return f"error: {e}"
    else:
        return "valid"
    finally:
        print(f"[finished checking {age}]")


for a in (30, 150, -5, "x"):
    print(safe_check(a))


def to_number(x):
    try:
        return float(x)
    except ValueError:
        return float("nan")


print([to_number(v) for v in ("1", "2.5", "abc")])

# ---- 4. Capture warnings and continue (R: withCallingHandlers) ----
with warnings.catch_warnings(record=True) as caught:
    warnings.simplefilter("always")
    warnings.warn("first issue")
    warnings.warn("second issue")
for w in caught:
    print("LOG:", w.message)

# ---- 5. Suppressing (R: suppressWarnings) ----
with warnings.catch_warnings():
    warnings.simplefilter("ignore")
    check_age(200)


# ---- 6. Custom exceptions (R: condition classes) ----
class ValidationError(Exception):
    def __init__(self, msg, field):
        super().__init__(msg)
        self.field = field


def validate_user(user):
    if "email" not in user:
        raise ValidationError("email is required", "email")
    if "@" not in user["email"]:
        raise ValidationError("email is invalid", "email")
    return True


try:
    validate_user({"name": "Asha", "email": "asha.example.com"})
except ValidationError as e:
    print(f"Field '{e.field}': {e}")


# ---- 7. Clean-up: context managers and finally (R: on.exit) ----
def with_temp_file():
    fd, f = tempfile.mkstemp()
    os.close(fd)
    try:
        raise RuntimeError("something failed while the file was open")
    finally:
        os.remove(f)
        print("temp file removed")


try:
    with_temp_file()
except RuntimeError:
    pass


# ---- 8. Retrying ----
def retry(f, attempts=3):
    for i in range(1, attempts + 1):
        try:
            return f()
        except RuntimeError as e:
            print("attempt", i, "failed:", e)
    raise RuntimeError(f"all {attempts} attempts failed")


calls = 0


def flaky():
    global calls
    calls += 1
    if calls < 3:
        raise RuntimeError("temporary failure")
    return "success"


print(retry(flaky))

# ---- 9. Assertions (R: stopifnot) ----
try:
    assert -1 > 0, "x must be positive"
except AssertionError as e:
    print(e)

# ---- 10. Debugging: traceback module, breakpoint() (R: browser()), pdb (R: debug())
import traceback  # noqa: E402

try:
    import math
    math.log("a")
except TypeError:
    print(traceback.format_exc().splitlines()[-1])
